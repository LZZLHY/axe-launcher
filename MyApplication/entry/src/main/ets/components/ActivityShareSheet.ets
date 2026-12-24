import { ThemeColors } from 'commons';
import { LogShareRecord } from './LogShareClient';
/** 仅处理旧交互回调，斧头启动器不会加载、预览或上传日志到外部服务。 */
@Component
export struct ActivityShareSheet {
  @Prop activityId: number = 0;
  @Prop initialMode: string = 'advanced';
  @Prop initialDestination: string = 'logshare';
  @Prop initialAi: boolean = false;
  @Prop theme: ThemeColors = new ThemeColors();
  onClosed: () => void = () => {};
  onBusyChanged: (busy: boolean) => void = () => {};
  onShared: (record: LogShareRecord) => void = () => {};
  /** 向发起这次预览的调用方回报出站结果；只传稳定阶段和可公开的接收号。 */
  onShareOutcome: (state: string, reason: string, receipt: string) => void = () => {};
  onAuthorAccepted: (id: string, duplicate: boolean) => void = () => {};
  onAdvancedChanged: (advanced: boolean) => void = () => {};
  build() {
    Column({ space: 16 }) {
      Text('日志仅保存在本机。请从活动详情选择“保存脱敏日志”。').fontColor(this.theme.textPrimary)
      Button('关闭').onClick((): void => { this.onClosed(); })
    }.width('100%').padding(24)
  }
}
