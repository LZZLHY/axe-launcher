import { EvidenceShareFile } from 'commons';
export interface CrashLogUploadResult {
  ok: boolean;        // true=已被服务端接受（新建或判重）
  duplicate: boolean; // true=服务端已有同一份（已上传过）
  id: string;
  error: string;      // ok=false 时的失败原因（已本地化，可直接提示）
  errorStage?: string;
}

/** 作者端实际附带的身份字段，预览与 POST 共用同一个值快照。 */
export interface AuthorUploadIdentity { clientId: string; device: string; osVersion: string; appVersion: string; }

export interface CrashLogUploadInput {
  identity?: AuthorUploadIdentity;
  files: EvidenceShareFile[];
  message?: string;
  /** 附加信息（已 JSON 序列化的字符串）；服务端原样存。 */
  metaJson?: string;
  /** 作者后台分类：crash / runtime / manual。 */
  kind?: string;
}

/** 斧头启动器没有作者日志接收端。避免从设备信息构造可跟踪的身份。 */
export async function uploadCrashLog(_input: CrashLogUploadInput): Promise<CrashLogUploadResult> {
  return { ok: false, duplicate: false, id: '', error: '本构建不上传日志' };
}
export async function prepareAuthorUploadIdentity(): Promise<AuthorUploadIdentity> {
  throw new Error('本构建不向作者提交日志');
}
