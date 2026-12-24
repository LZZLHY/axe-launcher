import { SideloadDelivery } from './SideloadUpdateModels';
import { AppUpdatePolicy } from './AppUpdatePolicy';
// 仅提供当前安装身份、记录类型和本地显示辅助方法。

import { bundleManager } from '@kit.AbilityKit';
import { UPDATE_MANIFEST_URLS } from 'commons';
import { formatError } from 'commons';
import { AppLogger } from 'commons';
import { normalizeNoteType } from './ChangelogTypes';

const TAG = 'UpdateChecker';

/** 本客户端支持的 update.json 结构版本。线上 schema 更大 → 只用老字段（前向兼容）。 */
const SUPPORTED_MANIFEST_SCHEMA: number = 1;

/** 更新说明的一个结构化条目（新弹窗按分类渲染）。type 见 AMCL-web/CHANGELOG-SPEC.md。 */
export interface UpdateNoteEntry {
  type: string;   // highlight | added | improved | refactored | fixed | notice
  text: string;   // 纯文本（生成期已剥掉 Markdown，可直接显示）
}

/**
 * 线上 update.json 的结构（由 AMCL-web/scripts/gen-update-manifest.mjs 生成，不再手写）。
 *
 * 兼容硬约束（详见 AMCL-web/CHANGELOG-SPEC.md 第四节）：
 *   - 上半部分是**老字段**，语义/类型永不变更：≤1.0.1 的客户端只认这些，且把 `notes`
 *     原样塞进系统弹窗，所以 notes 必须一直是 ≤6 行中文纯文本。
 *   - 下半部分是**新字段**：老客户端静默忽略；新客户端按 `schema` 判定可用性，
 *     拿不到就降级回 `notes`（update.json 被回滚时会走到这条路）。
 */
export interface UpdateManifest {
  /** 缺失仅兼容旧稳定正式清单；preview 必须由发布者明确声明。 */
  updateChannel?: string;
  prerelease?: boolean;
  publicationId?: string;
  /** 新清单只在官网副本及主镜像就绪后发布；旧客户端可忽略此扩展字段。 */
  delivery?: SideloadDelivery;
  versionCode: number;   // 与 app.json5 同数轴；预览版沿用上一正式版编号
  versionName: string;   // 发行身份，如 "1.0.6-pre1"，也是同 code 比较依据
  tag: string;           // git tag，如 "v1.0.0-beta.1"
  url: string;           // 下载/发布页（前往下载时浏览器打开）
  notes: string;         // 更新说明（多行纯文本，老客户端唯一可读的字段）
  mandatory: boolean;    // 是否强制更新（弹窗改为单按钮）

  schema: number;                   // 线上结构版本；老清单缺省 0
  date: string;                     // 发布日期 YYYY-MM-DD，缺省 ''
  sizeBytes: number;                // HAP 体积，缺省 0（不展示）
  changelogUrl: string;             // 网页版完整更新日志，缺省 ''
  notesEntries: UpdateNoteEntry[];  // 结构化条目，缺省 []（此时 UI 应回退解析 notes）
}

/** 检查结果。ok=网络+解析成功；hasUpdate=有新版。 */
export interface UpdateCheckResult {
  ok: boolean;
  hasUpdate: boolean;
  current: number;                 // 设备已装 versionCode
  manifest: UpdateManifest | null;
  error: string;
}

export class UpdateChecker {
  /** 一次 BMS 读取同时绑定版本名及版本码；失败、缺字段与异常版本均不作为 Skill 安装身份。 */
  static installedIdentity(): InstalledUpdateIdentity | undefined {
    try {
      const info=bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT);
      if (typeof info.versionName !== 'string' || !info.versionName.trim() || !Number.isSafeInteger(info.versionCode) || info.versionCode<=0) return undefined;
      return {name:info.versionName,code:info.versionCode};
    } catch (_) { return undefined; }
  }
  /** 红点延后绑定资产身份，镜像健康变化不制造新版本提示。 */
  static targetKey(manifest: UpdateManifest, product: string): string {
    const name = product;
    const asset=Array.isArray(manifest.delivery?.assets) ? manifest.delivery?.assets.find((value): boolean => value.product===name) : undefined;
    return manifest.tag+':'+manifest.versionCode+':'+(asset?.sha256 ?? '');
  }
  /** 启动自动检查的节流间隔（ms）。同一设备 24 小时内最多自动查一次，避免每次启动都联网。 */
  static readonly AUTO_CHECK_INTERVAL_MS: number = 24 * 60 * 60 * 1000;

  /**
   * wall-clock 间隔是否已满。时间回拨或损坏值按“已满”处理，避免更新检查被永久压制。
   */
  private static autoCheckIntervalElapsed_(nowMs: number, sinceMs: number): boolean {
    if (!Number.isFinite(nowMs) || nowMs <= 0) return true;
    if (!Number.isFinite(sinceMs) || sinceMs <= 0) return true;
    if (nowMs < sinceMs) return true;
    return nowMs - sinceMs >= UpdateChecker.AUTO_CHECK_INTERVAL_MS;
  }

  /** 点击「稍后」后是否已经可以再次自动弹窗。 */
  static shouldShowAutoPrompt(nowMs: number, deferredAtMs: number): boolean {
    return UpdateChecker.autoCheckIntervalElapsed_(nowMs, deferredAtMs);
  }

  /** 红点沿用与联网候选相同的比较，升级后同 code 的旧预览缓存也会自然消失。 */
  static hasCachedUpdate(currentVersionCode: number, latestSeenVersionCode: number,
    currentName: string = '', latestName: string = '', channel: string = 'stable'): boolean {
    if (!AppUpdatePolicy.automaticAllowed(currentName)) return false;
    return AppUpdatePolicy.canInstall(currentVersionCode,currentName,latestSeenVersionCode,latestName,channel);
  }

  /** 版本名必须读取实际安装包，不能使用可能滞后的展示常量作为同 code 安装证据。 */
  static currentVersionName(): string {
    try { const name=bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT).versionName; return typeof name==='string' ? name : ''; }
    catch (_) { return ''; }
  }

  /** 实际已安装发行决定自动检查资格，不读取可能残留的偏好或页面展示常量。 */
  static automaticAllowed(): boolean { return false; }

  /** 推荐声明只用于下载前筛选；签名前会再从该HAP读取真实集合，不允许数字大小代替能力。 */
  static supportsHost(manifest: UpdateManifest, product: string, required: number): boolean {
    if(required===0) return true;
    return UpdateChecker.supportsHosts(manifest,product,[required]);
  }
  /** 同一用户选择可包含多个JDK要求；目标HAP必须明确支持整个集合，而不只支持第一个。 */
  static supportsHosts(_manifest: UpdateManifest, _product: string, _required: number[]): boolean {
    return false;
  }

  /** 页面、自动检查和手动包预检共享准入，防止 UI 仍只按数字过滤掉预览版。 */
  static canInstall(manifest: UpdateManifest, channel: string = 'stable', identity?: InstalledUpdateIdentity): boolean {
    return AppUpdatePolicy.canInstall(identity?.code ?? UpdateChecker.currentVersionCode(),identity?.name ?? UpdateChecker.currentVersionName(),
      manifest.versionCode,manifest.versionName,channel);
  }

  /** 切回稳定版是显式候选操作，仍由用户点击安装，自动检查本身不会覆盖应用。 */
  static isStableReturn(manifest: UpdateManifest): boolean {
    return manifest.versionCode === UpdateChecker.currentVersionCode() && AppUpdatePolicy.prerelease(UpdateChecker.currentVersionName()) &&
      !AppUpdatePolicy.prerelease(manifest.versionName) && AppUpdatePolicy.compare(manifest.versionName,UpdateChecker.currentVersionName()) < 0;
  }

  /**
   * 启动时是否应联网检查：
   * - 已知有新版且「稍后」未满 24h：不联网、不弹窗，缓存红点继续显示；
   * - 「稍后」已满 24h：即使上次检查较新，也刷新 manifest 后重新提示；
   * - 其它情况：按上次成功检查时间做 24h 节流。
   */
  static shouldRunAutoCheck(
    nowMs: number,
    lastCheckAtMs: number,
    deferredAtMs: number,
    hasCachedUpdate: boolean
  ): boolean {
    if (hasCachedUpdate && !UpdateChecker.shouldShowAutoPrompt(nowMs, deferredAtMs)) return false;
    if (hasCachedUpdate && deferredAtMs > 0) return true;
    return UpdateChecker.autoCheckIntervalElapsed_(nowMs, lastCheckAtMs);
  }

  /** 取设备已装 versionCode（同步）。失败返回 0（→ 任意线上版本都视为更新）。 */
  static currentVersionCode(): number {
    try {
      let info = bundleManager.getBundleInfoForSelfSync(bundleManager.BundleFlag.GET_BUNDLE_INFO_DEFAULT);
      return info.versionCode;
    } catch (e) {
      AppLogger.warn(TAG, 'getBundleInfoForSelfSync failed', e as Object);
      return 0;
    }
  }

  /**
   * 解析 update.json。缺 versionCode（核心字段）→ null。其余字段缺失给默认值。
   *
   * 新字段一律「宽进」：类型不对 / 缺失 / schema 超前，都退化为默认值而**不是**解析失败
   * ——检查更新的可用性绝不能被展示层的新字段拖累。
   */
  static parseManifest(body: string): UpdateManifest | null {
    try {
      let o = JSON.parse(body) as Record<string, Object>;
      // 版本身份使用正整数；展示字段损坏不得影响这个核心事实。
      if (typeof o['versionCode'] !== 'number' || !Number.isSafeInteger(o['versionCode']) || Number(o['versionCode']) < 1) return null;
      if ((o['updateChannel'] !== undefined && o['updateChannel'] !== 'stable' && o['updateChannel'] !== 'preview') ||
        (o['prerelease'] !== undefined && typeof o['prerelease'] !== 'boolean')) return null;
      let schema: number = typeof o['schema'] === 'number' ? o['schema'] as number : 0;
      return {
        updateChannel: typeof o['updateChannel'] === 'string' ? String(o['updateChannel']) : undefined,
        prerelease: typeof o['prerelease'] === 'boolean' ? o['prerelease'] as boolean : undefined,
        publicationId: typeof o['publicationId'] === 'string' ? String(o['publicationId']) : '',
        versionCode: o['versionCode'] as number,
        versionName: typeof o['versionName'] === 'string' ? o['versionName'] as string : '',
        tag: typeof o['tag'] === 'string' ? o['tag'] as string : '',
        url: typeof o['url'] === 'string' ? o['url'] as string : '',
        notes: typeof o['notes'] === 'string' ? o['notes'] as string : '',
        mandatory: o['mandatory'] === true,
        schema: schema,
        date: typeof o['date'] === 'string' ? o['date'] as string : '',
        sizeBytes: typeof o['sizeBytes'] === 'number' ? o['sizeBytes'] as number : 0,
        changelogUrl: typeof o['changelogUrl'] === 'string' ? o['changelogUrl'] as string : '',
        // schema 比本客户端支持的更新 → 结构可能已改口径，不冒险解析，交给 notes 兜底
        notesEntries: schema > 0 && schema <= SUPPORTED_MANIFEST_SCHEMA
          ? UpdateChecker.parseNoteEntries_(o['notesEntries'])
          : [],
        delivery: typeof o['delivery'] === 'object' && o['delivery'] !== null ? o['delivery'] as SideloadDelivery : undefined,
      };
    } catch (e) {
      AppLogger.warn(TAG, 'parseManifest failed', e as Object);
      return null;
    }
  }

  /** notesEntries 数组解析。非数组 / 元素残缺 → 跳过该元素，不抛异常。 */
  private static parseNoteEntries_(raw: Object | undefined): UpdateNoteEntry[] {
    let out: UpdateNoteEntry[] = [];
    if (raw === undefined || !Array.isArray(raw)) return out;
    let arr = raw as Object[];
    for (let item of arr) {
      // JSON 的 null 同样具有 object 类型，必须先排除再读属性；数组也不是展示条目。
      if (item === null || typeof item !== 'object' || Array.isArray(item)) continue;
      let e = item as Record<string, Object>;
      let text = typeof e['text'] === 'string' ? e['text'] as string : '';
      if (text.length === 0) continue;
      let type = typeof e['type'] === 'string' ? e['type'] as string : '';
      out.push({ type: normalizeNoteType(type), text: text });
    }
    return out;
  }

  /**
   * 取用于展示的结构化更新说明：优先 `notesEntries`，为空时**回退解析 `notes` 纯文本**。
   *
   * 回退分支不是可选项 —— update.json 一旦被回滚到老格式（或 schema 超前），新版 App
   * 只能拿到 notes，此时必须仍能渲染出条目，否则弹窗会变成空白。
   */
  static displayEntries(m: UpdateManifest): UpdateNoteEntry[] {
    if (m.notesEntries.length > 0) return m.notesEntries;
    return UpdateChecker.entriesFromNotes(m.notes, m.versionName);
  }

  /**
   * 把 notes 纯文本拆成条目：`- 修复：xxx` / `- 修复 xxx` → { type: 'fixed', text: 'xxx' }。
   * 首行若只是版本号则丢弃；识别不出分类的行归为 notice（规范要求"未知归 notice，不丢弃"）。
   */
  static entriesFromNotes(notes: string, versionName: string): UpdateNoteEntry[] {
    let out: UpdateNoteEntry[] = [];
    if (notes.length === 0) return out;
    let lines = notes.split('\n');
    for (let i = 0; i < lines.length; i++) {
      let line = lines[i].trim();
      if (line.length === 0) continue;
      // 首行通常是 "1.0.2" / "1.0.2 紧急修复"，不作为条目
      if (i === 0 && versionName.length > 0 && line.indexOf(versionName) === 0) continue;
      if (line.startsWith('- ') || line.startsWith('· ') || line.startsWith('• ')) line = line.substring(2).trim();
      if (line.length === 0) continue;
      let type = 'notice';
      let text = line;
      let sep = line.indexOf('：');
      if (sep < 0) sep = line.indexOf(':');
      if (sep > 0 && sep <= 6) {
        let head = line.substring(0, sep).trim();
        let mapped = normalizeNoteType(head);
        if (mapped.length > 0 && mapped !== 'notice') {
          type = mapped;
          text = line.substring(sep + 1).trim();
        } else if (head === '提醒' || head === '注意') {
          type = 'notice';
          text = line.substring(sep + 1).trim();
        }
      }
      if (text.length > 0) out.push({ type: type, text: text });
    }
    return out;
  }

  // 只允许本地构建。检查入口不访问网络，也不接受外部提供的更新清单。
  static async checkForUpdate(_urls: string[] = [], _product: string = 'default',
    _channel: string = 'stable', _developerExit: boolean = false): Promise<UpdateCheckResult> {
    return { ok: false, hasUpdate: false, current: UpdateChecker.currentVersionCode(),
      manifest: null, error: '斧头启动器未启用在线安装服务' };
  }
}
export interface InstalledUpdateIdentity { name:string; code:number; }
