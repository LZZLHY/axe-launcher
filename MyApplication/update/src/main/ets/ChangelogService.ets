/** 仅读取斧头启动器随包变更记录。无远端请求，不合并其他启动器或外部历史。 */
import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { AppLogger, LOG_DOMAIN_DOWNLOAD } from 'commons';
import { CHANGELOG_RAWFILE } from 'commons';
import { normalizeNoteType, noteTypeRank } from './ChangelogTypes';

const TAG = 'ChangelogService';
/** 本客户端支持的 changelog.json 结构版本。 */
const SUPPORTED_SCHEMA: number = 1;
/** 更新日志的一条变更。 */
export interface ChangelogEntry {
  type: string;   // highlight | added | improved | refactored | fixed | notice
  text: string;   // 纯文本，可直接显示
}

/** 一个版本的更新日志。 */
export interface ChangelogRelease {
  versionName: string;
  versionCode: number;
  tag: string;
  date: string;
  prerelease: boolean;
  url: string;            // 该版本的 GitHub Release 页
  title: string;          // 一句话主题，可能为空
  summary: string;        // 导语，可能为空
  entries: ChangelogEntry[];
}

/** 一次加载的结果。releases 倒序（最新在前）。 */
export interface ChangelogSnapshot {
  ok: boolean;
  schema: number;
  releases: ChangelogRelease[];
  /** 只会返回 bundled 或 none */
  source: string;
  error: string;
}

const EMPTY_SNAPSHOT: ChangelogSnapshot = { ok: false, schema: 0, releases: [], source: 'none', error: '' };

let cached_: ChangelogSnapshot | null = null;
async function readRawText_(ctx: common.UIAbilityContext, name: string): Promise<string> {
  try {
    let bytes = await ctx.resourceManager.getRawFileContent(name);
    if (bytes === undefined || bytes.byteLength === 0) return '';
    let decoder = util.TextDecoder.create('utf-8', { ignoreBOM: true });
    return decoder.decodeToString(bytes);
  } catch (e) {
    // 首个带本特性的版本之前打的包没有这个 rawfile，属正常情况，降为 info
    AppLogger.info(TAG, '无随包更新日志快照: ' + name, LOG_DOMAIN_DOWNLOAD);
    return '';
  }
}

// ---------------- 解析 ----------------

function asString_(v: Object | undefined): string {
  return typeof v === 'string' ? v as string : '';
}

function asNumber_(v: Object | undefined): number {
  return typeof v === 'number' ? v as number : 0;
}

function parseEntries_(raw: Object | undefined): ChangelogEntry[] {
  let out: ChangelogEntry[] = [];
  if (raw === undefined || !Array.isArray(raw)) return out;
  let arr = raw as Object[];
  for (let item of arr) {
    // 一个坏展示项只影响自己，null/数组不能作为记录解引用。
    if (item === null || typeof item !== 'object' || Array.isArray(item)) continue;
    let e = item as Record<string, Object>;
    let text = asString_(e['text']);
    if (text.length === 0) continue;
    out.push({ type: normalizeNoteType(asString_(e['type'])), text: text });
  }
  // 归一化展示顺序（生成器已排好，这里再兜一次，避免手工改过的镜像顺序错乱）
  out.sort((a: ChangelogEntry, b: ChangelogEntry) => noteTypeRank(a.type) - noteTypeRank(b.type));
  return out;
}

/** 取 zh 语言块；zh 缺失或为空时回退 en（离线快照被裁剪等极端情况）。 */
function pickLocale_(item: Record<string, Object>): Record<string, Object> | null {
  let zh = item['zh'];
  if (zh !== undefined && zh !== null && typeof zh === 'object' && !Array.isArray(zh)) {
    let block = zh as Record<string, Object>;
    let entries = block['entries'];
    if (entries !== undefined && Array.isArray(entries) && parseEntries_(entries).length > 0) return block;
  }
  let en = item['en'];
  if (en !== undefined && en !== null && typeof en === 'object' && !Array.isArray(en)) return en as Record<string, Object>;
  return null;
}

/**
 * 解析 changelog.json。整体不可解析 → null（调用方沿用旧数据）；
 * 单个 release 残缺 → 跳过它自己。
 */
export function parseChangelog(body: string, source: string): ChangelogSnapshot | null {
  try {
    let o = JSON.parse(body) as Record<string, Object>;
    let schema = asNumber_(o['schema']);
    if (schema > SUPPORTED_SCHEMA) {
      AppLogger.warn(TAG, `changelog schema=${schema} 超出支持范围 ${SUPPORTED_SCHEMA}，忽略该来源`, null, LOG_DOMAIN_DOWNLOAD);
      return null;
    }
    let rawReleases = o['releases'];
    if (rawReleases === undefined || !Array.isArray(rawReleases)) return null;

    let releases: ChangelogRelease[] = [];
    for (let raw of (rawReleases as Object[])) {
      if (raw === null || typeof raw !== 'object' || Array.isArray(raw)) continue;
      let item = raw as Record<string, Object>;
      let versionName = asString_(item['versionName']);
      if (versionName.length === 0) continue;
      let block = pickLocale_(item);
      releases.push({
        versionName: versionName,
        versionCode: asNumber_(item['versionCode']),
        tag: asString_(item['tag']),
        date: asString_(item['date']),
        prerelease: item['prerelease'] === true,
        url: asString_(item['url']),
        title: asString_(item['title']),
        summary: block !== null ? asString_(block['summary']) : '',
        entries: block !== null ? parseEntries_(block['entries']) : [],
      });
    }
    if (releases.length === 0) return null;
    return { ok: true, schema: schema, releases: releases, source: source, error: '' };
  } catch (e) {
    AppLogger.warn(TAG, 'parseChangelog failed (' + source + ')', e as Object, LOG_DOMAIN_DOWNLOAD);
    return null;
  }
}

export class ChangelogService {
  static async load(): Promise<ChangelogSnapshot> {
    if (cached_ !== null) return cached_;
    const ctx = AppStorage.get<common.UIAbilityContext>('uiAbilityContext');
    if (ctx === undefined) return EMPTY_SNAPSHOT;
    const bundled = await readRawText_(ctx, CHANGELOG_RAWFILE);
    const snapshot = parseChangelog(bundled, 'bundled');
    if (snapshot === null) return EMPTY_SNAPSHOT;
    cached_ = snapshot;
    return snapshot;
  }
}
