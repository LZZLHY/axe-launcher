/** 斧头启动器既不向第三方镜像请求原版文件，也不接受旧偏好降级。 */
import { DownloadManager } from './DownloadManager';

export function setMcSourcePreference(_mode: string): void {}
export function getMcSourcePreference(): string { return 'official'; }
export function isOfficialMcSourceOnly(): boolean { return true; }
export function shouldUseBmclapiFirst(): boolean { return false; }
export function useOrderedMcDownload(): boolean { return false; }
export function canRelayPublicMcMetadata(_urls: string[]): boolean { return false; }
export function observeDirectMojangManifest(_elapsedMs: number): void {}

// 版本 ID 与 SHA-1 来自官方清单；拒绝意外的协议、凭据、端口、重定向参数或相似域名。
export function officialGameFile(url: string): string {
  if (!/^https:\/\/(?:piston-data|piston-meta|launcher|launchermeta)\.mojang\.com\/[A-Za-z0-9._~%+\/-]+$/.test(url) ||
    /(?:^|\/)\.\.?(?:\/|$)|%2e|%2f|%5c/i.test(url)) {
    throw new Error('游戏文件必须来自 Mojang 官方下载服务');
  }
  return url;
}

export function isKnownSourceMirror(url: string): boolean {
  let match = /^https?:\/\/([^/?#]+)(\/[^?#]*)?(?:[?#]|$)/i.exec(url);
  if (match === null) return false;
  let authority = match[1];
  let host = authority.substring(authority.lastIndexOf('@') + 1)
    .replace(/:[0-9]+$/, '').replace(/\.$/, '').toLowerCase();
  if (host === 'bmclapi2.bangbang93.com' || host === 'download.mcbbs.net'
    || host === 'mod.mcimirror.top') return true;
  let path = match[2] ?? '/';
  return host === 'maven.aliyun.com'
    && (path === '/repository/public' || path.startsWith('/repository/public/'));
}

// 通用 Maven 入口还需支持 Fabric、Forge 等作者仓库。不会把作者地址改写成其他来源。
export function filterKnownSourceMirrors(urls: string[], _officialOnly: boolean): string[] {
  return urls.filter((url: string): boolean => /^https:\/\/[^\s\/?#@]+\//i.test(url) && !isKnownSourceMirror(url));
}
export function selectMcSourceUrls(urls: string[]): string[] { return filterKnownSourceMirrors(urls, true); }
export function orderMcLoaderDownloadUrls(urls: string[]): string[] { return selectMcSourceUrls(urls); }
export function buildSortedUrls(_mirror: string, direct: string): string[] { return selectMcSourceUrls([direct]); }
export async function fetchPublicMcMetadata(urls: string[], timeoutSeconds: number = 30): Promise<string> {
  const allowed: string[] = selectMcSourceUrls(urls);
  if (!allowed.length) throw new Error('资源缺少可用的作者源地址');
  const response = await DownloadManager.instance().fetchTextEx(allowed[0], allowed.slice(1), timeoutSeconds, undefined, undefined, false);
  return response.body;
}
export async function fetchMcVersionListSources<T>(official: () => Promise<T>, _mirror: () => Promise<T>,
  _onMirrorPreview?: (value: T) => void): Promise<T> {
  return official();
}
