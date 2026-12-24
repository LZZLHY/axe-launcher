/** 斧头启动器只从随包资源装载模组和整合包译名，不连接上游应用服务。 */

import { common } from '@kit.AbilityKit';
import { util } from '@kit.ArkTS';
import { ModTranslationStore } from 'mods';
import { AppLogger, LOG_DOMAIN_DOWNLOAD } from 'commons';

const TAG = 'ModTranslationLoader';

interface KindSpec {
  kind: string;        // mod | modpack
  rawfile: string;     // 打包兜底 rawfile 名
  hasRanks: boolean;   // 模组库含人气排名行
}
const SPECS: KindSpec[] = [
  { kind: 'mod', rawfile: 'moddata-amcl.txt', hasRanks: true },
  { kind: 'modpack', rawfile: 'modpackdata-amcl.txt', hasRanks: false },
];

export interface ModTranslationStores {
  mod: ModTranslationStore | null;
  modpack: ModTranslationStore | null;
}

let cached_: ModTranslationStores | null = null;
let inflight_: Promise<ModTranslationStores> | null = null;
/** 读打包 rawfile 文本 */
async function readRawText(ctx: common.UIAbilityContext, name: string): Promise<string> {
  try {
    let bytes = await ctx.resourceManager.getRawFileContent(name);
    if (bytes === undefined || bytes.byteLength === 0) return '';
    let decoder = util.TextDecoder.create('utf-8', { ignoreBOM: true });
    return decoder.decodeToString(bytes);
  } catch (e) {
    AppLogger.warn(TAG, `读取 rawfile 失败: ${name}`, e as Object, LOG_DOMAIN_DOWNLOAD);
    return '';
  }
}

/** 仅用本地数据构建两份译名库（快，无网络）。 */
async function doLoadLocal(ctx: common.UIAbilityContext): Promise<ModTranslationStores> {
  let result: ModTranslationStores = { mod: null, modpack: null };
  for (let spec of SPECS) {
    const store = ModTranslationStore.fromText(await readRawText(ctx, spec.rawfile), spec.hasRanks);
    if (store.size() === 0) continue;
    if (spec.kind === 'mod') result.mod = store;
    else result.modpack = store;
    AppLogger.info(TAG, `${spec.kind} 译名库(本地)就绪，共 ${store.size()} 条`, LOG_DOMAIN_DOWNLOAD);
  }
  return result;
}

/** 同一次读取在调用方之间共享。不缓存失败，允许下次重试。 */
export async function loadModTranslationStores(): Promise<ModTranslationStores> {
  if (cached_ !== null) return cached_;
  if (inflight_ !== null) return inflight_;

  let ctx = AppStorage.get<common.UIAbilityContext>('uiAbilityContext');
  if (ctx === undefined) {
    AppLogger.warn(TAG, 'uiAbilityContext 尚未就绪，跳过译名库加载', null, LOG_DOMAIN_DOWNLOAD);
    return { mod: null, modpack: null };
  }

  inflight_ = doLoadLocal(ctx);
  try {
    const stores = await inflight_;
    if (stores.mod !== null || stores.modpack !== null) cached_ = stores;
    return stores;
  } finally {
    inflight_ = null;
  }
}
