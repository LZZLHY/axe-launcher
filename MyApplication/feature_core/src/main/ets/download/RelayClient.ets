/** 斧头启动器仅用直连。旧模块可以观察固定状态，但没有设备标识、网关凭据或握手实现。 */
import { RelayStatsNative } from './RelayNativeBridge';
export const RELAY_BASE: string = '';
export interface RelayDeviceInfo {
  deviceId: string;
  appVersionCode: number;
  appVersionName: string;
  model: string;
  osVersion: string;
  abi: string;
}
export interface RelayStatus {
  /** 用户开关 */
  enabled: boolean;
  /** 兼容既有来源消费者：只在Native当前真正可路由时为true，不能仅凭旧握手成功。 */
  active: boolean;
  /** 会话在客户端仍有效且保留Native相同的30秒余量，与熔断状态分开表达。 */
  sessionReady: boolean;
  /** 当前会话和Native usable/tripped共同确认的实际可用态；查询异常时保守false。 */
  usable: boolean;
  /** Native当前熔断事实，只投影状态，不暴露票据或会话密钥。 */
  tripped: boolean;
  /** 本代次确有握手/续签在途；只表示等待，不虚称HTTP已完成或已被取消。 */
  connecting: boolean;
  /** 最近一次失败原因（用于设置页提示） */
  lastError: string;
  /** 票据到期时刻（ms），0 = 无 */
  expiresAt: number;
  /** native 侧统计 */
  native: RelayStatsNative | null;
}

export function relayStatusText(_status: RelayStatus): string { return '直接连接资源提供方'; }
export class RelayClient {
  isEnabled(): boolean { return false; }
  status(): RelayStatus {
    return { enabled: false, active: false, sessionReady: false, usable: false, tripped: false,
      connecting: false, lastError: '', expiresAt: 0, native: null };
  }
  subscribeStatus(listener: (value: RelayStatus) => void): () => void {
    listener(this.status());
    return (): void => {};
  }
  refreshStatus(): void {}
  async setEnabled(on: boolean): Promise<boolean> { return !on; }
  async ensureSession(): Promise<boolean> { return false; }
}
const directDownloads: RelayClient = new RelayClient();
export function getRelayClient(): RelayClient { return directDownloads; }
