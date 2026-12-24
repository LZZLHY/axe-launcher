/** 版本与品牌信息来自本构建；外部跳转仅指向本项目公开仓库。 */
import { common, ConfigurationConstant } from '@kit.AbilityKit';
import { ThemeColors, ThemeMode, resolveTheme, resolveIsDark, APP_REPO_URL, APP_VERSION,
  AUTHOR_EMAIL, BRAND_DISCLAIMER, MSA_DISPLAY_NAME } from 'commons';
import { PreferenceManager } from 'feature_system';
import { applyNativeTheme } from '../components/AppTheme';
import { ImmersiveTitleScaffold } from '../components/ImmersiveTitleScaffold';

@Entry
@Component
struct AboutPage {
  @State private theme: ThemeColors = resolveTheme(ThemeMode.SYSTEM, false)
  @StorageProp('topRectHeight') private topSafeHeight: number = 0
  @StorageProp('currentColorMode') @Watch('applyTheme_') private colorMode: number = 0
  @StorageProp('appThemeRevision') @Watch('applyTheme_') private revision: number = 0
  private context: common.UIAbilityContext = AppStorage.get<common.UIAbilityContext>('uiAbilityContext')!
  private preferences: PreferenceManager = new PreferenceManager(this.context)

  aboutToAppear(): void { this.applyTheme_() }
  onPageShow(): void { this.applyTheme_() }

  private applyTheme_(): void {
    const mode = this.preferences.themeMode
    const dark = this.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK
    this.theme = resolveTheme(mode, resolveIsDark(mode, dark), this.preferences.themeAccent)
    applyNativeTheme(this.theme)
  }

  private openPolicy_(item: string): void {
    this.getUIContext().getRouter().pushUrl({ url: 'pages/LocalPolicyPage', params: { 'policy': item } })
  }

  private async openSource_(): Promise<void> {
    try { await this.context.startAbility({ action: 'ohos.want.action.viewData', uri: APP_REPO_URL }) }
    catch (_) { this.getUIContext().getPromptAction().showToast({ message: '请用浏览器打开 ' + APP_REPO_URL }) }
  }

  build() {
    Column() {
      ImmersiveTitleScaffold({
        title: '关于斧头启动器', emphasizedTitle: true, theme: this.theme, topSafeHeight: this.topSafeHeight,
        surfaceColor: this.theme.bgPrimary,
        onBack: (): void => { this.getUIContext().getRouter().back() },
        content: (): void => { this.Body_() }
      })
    }.width('100%').height('100%').backgroundColor(this.theme.bgPrimary)
  }

  @Builder
  private Body_() {
    Scroll() {
      Column({ space: 14 }) {
        Image($r('app.media.axe_mark')).width(84).height(84).draggable(false)
        Text('斧头启动器').fontSize(30).fontWeight(FontWeight.Bold).fontColor(this.theme.textPrimary)
        Text('Axe Launcher  ·  ' + APP_VERSION).fontSize(15).fontColor(this.theme.textSecondary)
        Column({ space: 12 }) {
          Text(BRAND_DISCLAIMER).fontSize(15).lineHeight(23).width('100%').fontColor(this.theme.textPrimary)
          Text('登录时微软会显示“' + MSA_DISPLAY_NAME + '”。斧头启动器尚未取得 Minecraft 服务访问许可。')
            .fontSize(14).lineHeight(22).width('100%').fontColor(this.theme.textSecondary)
        }.width('100%').padding(20).borderRadius(20).backgroundColor(this.theme.bgCard)
        Button('查看 GitHub 源码').width('100%').height(48).backgroundColor(this.theme.actionPrimary)
          .fontColor(this.theme.textOnPrimary).onClick((): void => { this.openSource_() })
        Row({ space: 12 }) {
          Button('隐私说明').layoutWeight(1).height(44).backgroundColor(this.theme.bgCard).fontColor(this.theme.actionText)
            .onClick((): void => { this.openPolicy_('privacy') })
          Button('许可与致谢').layoutWeight(1).height(44).backgroundColor(this.theme.bgCard).fontColor(this.theme.actionText)
            .onClick((): void => { this.openPolicy_('license') })
        }.width('100%')
        Text('LZZLHY  ·  ' + AUTHOR_EMAIL).fontSize(13).fontColor(this.theme.textSecondary).copyOption(CopyOptions.InApp)
      }.width('100%').constraintSize({ maxWidth: 560 }).padding({ left: 20, right: 20, top: 28, bottom: 48 })
    }.width('100%').layoutWeight(1)
  }
}
