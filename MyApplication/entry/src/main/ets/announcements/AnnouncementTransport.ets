/** 斧头启动器没有远程消息、推送或更新控制服务。所有传输入口均不发出请求。 */
import { common } from '@kit.AbilityKit';
import { PolicyFeed } from './MessageRules';
export interface DownloadedFeed { body: string; etag: string; unchanged: boolean; }
export function illustration(_hash: string): string { return ''; }
export async function downloadFeed(_policy: boolean, _test: boolean, _etag: string): Promise<DownloadedFeed> {
  throw new Error('斧头启动器没有远程消息服务');
}
export async function authenticatedPolicy(_raw: string, _test: boolean): Promise<PolicyFeed> {
  throw new Error('斧头启动器不接收外部更新策略');
}
export async function eventReport(_id: string, _event: string): Promise<void> {}
export async function subscribe(_context: common.UIAbilityContext, _secret: string,
  enabled: boolean, _interactive: boolean): Promise<void> {
  if (enabled) throw new Error('此构建不支持推送');
}
export async function marketUpgrade(_context: common.UIAbilityContext, _minimum: number,
  _show: boolean): Promise<boolean> { return false; }
