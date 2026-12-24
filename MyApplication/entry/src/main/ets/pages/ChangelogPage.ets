/** 随包变更记录。只在用户明确点按时打开斧头启动器在 GitHub 上的变更说明。 */
import { applyNativeTheme } from '../components/AppTheme';
import { LauncherSkillBus, SkillFields } from '../launcherskill/LauncherSkillBus';
import { DistributionPolicy } from 'commons';
import { common, ConfigurationConstant, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { ThemeColors, ThemeMode, resolveTheme, resolveIsDark } from 'commons';
import { APP_VERSION, CHANGELOG_PAGE_URL } from 'commons';
import { AppIconName } from 'commons';
import { AppIcon } from '../components/AppIcon';
import { ImmersiveTitleScaffold } from '../components/ImmersiveTitleScaffold';
import { changelogTone } from '../components/SemanticColors';
import { PreferenceManager } from 'feature_system';
import {
  ChangelogService, ChangelogSnapshot, ChangelogRelease, ChangelogEntry,
  UpdateChecker, noteTypeLabel, noteTypeRank,
} from 'update';

const TAG = 'ChangelogPage'

/** 筛选项：'' 表示全部。 */
interface FilterChip {
  type: string;
  label: string;
}

@Entry
@Component
struct ChangelogPage {
  @State theme: ThemeColors = resolveTheme(ThemeMode.SYSTEM, false)
  @StorageProp('topRectHeight') topSafeHeight: number = 0
  @StorageProp('bottomRectHeight') bottomSafeHeight: number = 0
  @StorageProp('currentColorMode') @Watch('onColorModeChange') currentColorMode: number = 0
  /** 同进程主题确认后重建本页快照；不触发业务重载、偏好写入或新的窗口订阅。 */
  @StorageProp('appThemeRevision') @Watch('onColorModeChange') private appThemeRevision: number = 0;

  @State private loading: boolean = true
  @State private releases: ChangelogRelease[] = []
  @State private source: string = ''
  @State private filter: string = ''
  @State private chips: FilterChip[] = []
  /** 用包内构建号和版本名称标记当前版本。 */
  @State private currentCode: number = 0

  private context: common.UIAbilityContext = AppStorage.get<common.UIAbilityContext>('uiAbilityContext')!
  private prefManager: PreferenceManager = new PreferenceManager(this.context)
  private storeTrack: boolean = DistributionPolicy.isStore()

  /** 从与页面相同的发布记录分页，类别必须属于当前渠道返回的筛选项。 */
  private async skillAction_(method: string, args: SkillFields): Promise<SkillFields> {
    if (this.loading) return { 'state': 'initializing' };
    if (method === 'openLatestRelease') {
      return { 'state': 'unavailable', 'reason': 'noReleaseLink' };
    }
    if (method !== 'readReleaseNotes') return { 'state': 'failed', 'reason': 'unknownOperation' };
    const filter = String(args['category'] ?? '');
    if (filter.length > 0 && !this.chips.some((chip: FilterChip): boolean => chip.type === filter)) {
      return { 'state': 'failed', 'reason': 'invalidCategory' };
    }
    const offset = Number(args['offset'] ?? 0);
    if (!Number.isSafeInteger(offset) || offset < 0) return { 'state': 'failed', 'reason': 'invalidOffset' };
    this.filter = filter;
    const releases = this.visibleReleases_();
    return { 'state': 'ready', 'source': this.sourceLabel_(), 'total': releases.length, 'offset': offset,
      'releases': releases.slice(offset,offset + 8).map((r: ChangelogRelease): SkillFields =>
        ({ 'version': r.versionName, 'preview': r.prerelease, 'entries': this.entriesOf_(r).map((e: ChangelogEntry): string => e.text) })) };
  }

  private bindSkill_(): void {
    LauncherSkillBus.bind('changelog', this, (method: string, args: SkillFields): Promise<SkillFields> => this.skillAction_(method,args), (): boolean => {
      const page = this.getUIContext().getRouter().getState().name;
      return page === 'ChangelogPage' || page === 'pages/ChangelogPage';
    });
  }

  aboutToAppear() {
    this.applyTheme_()
    this.currentCode = UpdateChecker.currentVersionCode()
    this.load_()
  }

  aboutToDisappear() { LauncherSkillBus.unbind('changelog', this); }

  private applyTheme_(): void {
    let systemIsDark = (this.currentColorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK)
    let mode = this.prefManager.themeMode
    this.theme = resolveTheme(mode, resolveIsDark(mode, systemIsDark), this.prefManager.themeAccent)
    applyNativeTheme(this.theme);
  }

  onColorModeChange(): void {
    this.applyTheme_()
  }

  private async load_(): Promise<void> {
    let snapshot: ChangelogSnapshot = await ChangelogService.load()
    this.apply_(snapshot)
    this.loading = false
  }

  private apply_(snapshot: ChangelogSnapshot): void {
    this.releases = snapshot.releases
    this.source = snapshot.source
    this.chips = this.buildChips_(snapshot.releases)
    // 当前筛选在新数据里不存在了 → 回到全部，避免空白页
    if (this.filter.length > 0 && !this.chips.some((c: FilterChip) => c.type === this.filter)) {
      this.filter = ''
    }
  }

  /** 只为**实际出现过**的分类生成筛选 chip（避免出现点了永远空的分类）。 */
  private buildChips_(releases: ChangelogRelease[]): FilterChip[] {
    let present: string[] = []
    for (let r of releases) {
      for (let e of r.entries) {
        if (present.indexOf(e.type) < 0) present.push(e.type)
      }
    }
    present.sort((a: string, b: string) => noteTypeRank(a) - noteTypeRank(b))
    let out: FilterChip[] = [{ type: '', label: '全部' }]
    for (let t of present) out.push({ type: t, label: noteTypeLabel(t) })
    return out
  }

  private entriesOf_(release: ChangelogRelease): ChangelogEntry[] {
    if (this.filter.length === 0) return release.entries
    return release.entries.filter((e: ChangelogEntry) => e.type === this.filter)
  }

  private visibleReleases_(): ChangelogRelease[] {
    if (this.filter.length === 0) return this.releases
    return this.releases.filter((r: ChangelogRelease) => this.entriesOf_(r).length > 0)
  }

  private safeToast_(message: string): void {
    try {
      this.getUIContext().getPromptAction().showToast({ message: message, duration: 2000 })
    } catch (e) { /* UI 实例已销毁，忽略 */ }
  }

  private async openUrl_(url: string): Promise<boolean> {
    // 更新日志在store仅本地阅读，所有二级动作/错误兜底均不得外跳网页。
    if (DistributionPolicy.isStore()) return false;
    try {
      let want: Want = {
        action: 'ohos.want.action.viewData',
        entities: ['entity.system.browsable'],
        uri: url,
      }
      await this.context.startAbility(want)
      return true
    } catch (e) {
      hilog.error(0x0000, TAG, 'openUrl failed: %{public}s', (e as Error).message)
      this.safeToast_('无法打开浏览器，请手动访问 ' + url)
      return false
    }
  }

  private sourceLabel_(): string {
    return this.source === 'bundled' ? '随包数据' : ''
  }

  /** 缓存路由再次显示时补取确认主题，只更新显示快照。 */
  onPageShow(): void { this.bindSkill_(); this.applyTheme_(); }

  build() {
    Column() {
    // 只迁移返回和获准的外跳入口；商店态继续不生成外跳菜单项，正文过滤与滚动保持原状态。
    ImmersiveTitleScaffold({ title: '更新日志', theme: this.theme, topSafeHeight: this.topSafeHeight,
      surfaceColor: this.theme.bgPrimary, showExternal: !this.storeTrack,
      onBack: (): void => { this.getUIContext().getRouter().back(); },
      onExternal: (): void => { this.openUrl_(CHANGELOG_PAGE_URL); },
      content: (): void => { this.ImmersiveTitleContent1_(); }
    })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.theme.bgPrimary)
  }

  @Builder
  EmptyState() {
    Column({ space: 14 }) {
      AppIcon({ name: AppIconName.EmptySad, iconSize: 48, color: this.theme.textHint })
      Text('暂无更新日志')
        .fontSize(16).fontWeight(600).fontColor(this.theme.textPrimary)
      Text('此构建未包含可读取的变更记录。')
        .fontSize(13).fontColor(this.theme.textSecondary)
        .textAlign(TextAlign.Center)
      if (!this.storeTrack) {
        Button('去 GitHub 查看')
          .type(ButtonType.Capsule).height(42)
          .fontSize(14).fontWeight(600)
          .backgroundColor(this.theme.primary).fontColor(this.theme.textOnPrimary)
          .onClick(() => { this.openUrl_(CHANGELOG_PAGE_URL) })
      }
    }
    .width('100%').layoutWeight(1)
    .padding({ left: 32, right: 32 })
    .justifyContent(FlexAlign.Center)
  }

  /** 这里只展示实际安装身份，没有执行联网版本比较。 */
  @Builder
  CurrentVersionCard() {
    Row({ space: 12 }) {
      Stack() {
        Image($r('app.media.axe_mark'))
          .width(30).height(30).draggable(false)
      }
      .width(46).height(46).borderRadius(12)
      .backgroundColor(this.theme.primaryLight)

      Column({ space: 3 }) {
        Text('斧头启动器')
          .fontSize(16).fontWeight(700).fontColor(this.theme.textPrimary)
        Text('当前 v' + APP_VERSION + ' · 构建 ' + this.currentCode)
          .fontSize(12).fontColor(this.theme.textHint)
          .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start).layoutWeight(1)

      Text('源码预览')
        .fontSize(11).fontWeight(600).fontColor(this.theme.actionText)
        .padding({ left: 9, right: 9, top: 4, bottom: 4 })
        .borderRadius(7)
        .backgroundColor(this.theme.primaryLight)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(this.theme.bgCard)
    .borderRadius(this.theme.cardRadius)
    .shadow({ radius: this.theme.cardShadowRadius, color: this.theme.cardShadowColor })
    .alignItems(VerticalAlign.Center)
  }

  @Builder
  FilterChips() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.chips, (c: FilterChip) => {
          Text(c.label)
            .fontSize(12)
            .fontWeight(this.filter === c.type ? 600 : 400)
            .fontColor(this.filter === c.type ? this.theme.textOnPrimary : this.theme.textSecondary)
            .padding({ left: 13, right: 13, top: 6, bottom: 6 })
            .borderRadius(9)
            .backgroundColor(this.filter === c.type ? this.theme.primary : this.theme.bgCard)
            .onClick(() => { this.filter = c.type })
        }, (c: FilterChip) => c.type)
      }
      .padding({ right: 4 })
    }
    .width('100%')
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .align(Alignment.Start)
  }

  /** 卡头高亮和“当前”徽章共用实际安装版本，避免把随包记录当作在线比较。 */
  private isCurrent_(r: ChangelogRelease): boolean {
    return r.versionCode === this.currentCode && r.versionName === (UpdateChecker.currentVersionName() || APP_VERSION)
  }

  @Builder
  ReleaseCard(r: ChangelogRelease) {
    Column() {
      // 卡头：版本号 + 徽章 + 日期
      Row() {
        Row({ space: 8 }) {
          Text(r.versionName)
            .fontSize(17).fontWeight(700).fontColor(this.theme.textPrimary)
          if (this.isCurrent_(r)) {
            Text('当前')
              .fontSize(10).fontWeight(600).fontColor(this.theme.textSecondary)
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
              .borderRadius(6)
              .backgroundColor(this.theme.bgInput)
          } else if (r.prerelease) {
            Text('预览')
              .fontSize(10).fontWeight(600).fontColor(this.theme.textHint)
              .padding({ left: 7, right: 7, top: 2, bottom: 2 })
              .borderRadius(6)
              .backgroundColor(this.theme.bgInput)
          }
        }
        .alignItems(VerticalAlign.Center).layoutWeight(1)
        Text(r.date)
          .fontSize(11).fontColor(this.theme.textHint)
      }
      .width('100%')
      .padding({ left: 14, right: 14, top: 13, bottom: 13 })
      .backgroundColor(this.isCurrent_(r) ? this.theme.primaryLight : Color.Transparent)
      .alignItems(VerticalAlign.Center)

      Divider().color(this.theme.divider).strokeWidth(0.5)

      Column({ space: 10 }) {
        if (r.title.length > 0 && this.filter.length === 0) {
          Text(r.title)
            .fontSize(13).fontWeight(600).fontColor(this.theme.textPrimary)
            .width('100%')
        }
        ForEach(this.entriesOf_(r), (e: ChangelogEntry) => {
          Row({ space: 8 }) {
            Text(noteTypeLabel(e.type))
              .fontSize(11).fontWeight(600)
              .fontColor(changelogTone(e.type, this.theme).color)
              .padding({ left: 7, right: 7, top: 3, bottom: 3 })
              .borderRadius(6)
              .backgroundColor(changelogTone(e.type, this.theme).bg)
            Text(e.text)
              .fontSize(13).lineHeight(19.5).fontColor(this.theme.textSecondary)
              .layoutWeight(1)
          }
          .width('100%').alignItems(VerticalAlign.Top)
        }, (e: ChangelogEntry, i: number) => r.tag + ':' + i + ':' + e.text)
      }
      .width('100%')
      .padding(14)
    }
    .width('100%')
    .clip(true)
    .backgroundColor(this.theme.bgCard)
    .borderRadius(this.theme.cardRadius)
    .shadow({ radius: this.theme.cardShadowRadius, color: this.theme.cardShadowColor })
  }

  /** 保留原正文的父组件状态与业务回调；具名content只转调此真正@Builder，避免this漂移。 */
  @Builder
  private ImmersiveTitleContent1_() {
      if (this.loading) {
        Column({ space: 12 }) {
          LoadingProgress().width(40).height(40).color(this.theme.actionText)
          Text('正在读取更新日志…').fontSize(13).fontColor(this.theme.textHint)
        }
        .width('100%').layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else if (this.releases.length === 0) {
        this.EmptyState()
      } else {
        Scroll() {
          Column({ space: 14 }) {
            this.CurrentVersionCard()
            this.FilterChips()
            ForEach(this.visibleReleases_(), (r: ChangelogRelease) => {
              this.ReleaseCard(r)
            }, (r: ChangelogRelease) => r.tag + ':' + this.filter)
            Text('斧头启动器 · 版本记录'
              + (this.sourceLabel_().length > 0 ? ' · ' + this.sourceLabel_() : ''))
              .fontSize(11).fontColor(this.theme.textHint)
              .textAlign(TextAlign.Center).width('100%')
          }
          .width('100%')
          .padding({ left: 16, right: 16, top: 4, bottom: Math.max(24, this.bottomSafeHeight + 16) })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
}
