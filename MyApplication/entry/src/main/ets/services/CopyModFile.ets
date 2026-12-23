import { fileIo as fs } from '@kit.CoreFileKit';
import { cryptoFramework } from '@kit.CryptoArchitectureKit';
import { BusinessError } from '@kit.BasicServicesKit';

const COPY_CHUNK: number = 256 * 1024;
// 文件尚未完整读回前不把写入成功当作验证成功。
function checkFileLength(value: number): void {
  if (!Number.isSafeInteger(value) || value < 0) throw new Error('无法确认文件长度');
}
export interface ExportFileHashes { size: number; sha1: string; sha256: string; }
export interface ExportUriReceipt { size: number; sha256: string; readbackVerified: boolean; }

/** 取消不会关闭其他异步调用持有的fd；只在当前操作返回后由相同owner收尾。 */
function assertActive(cancelled: () => boolean): void {
  if (cancelled()) throw new Error('已取消导出');
}

/** Md结果显式转换为小写十六进制，不把任意二进制按文本解码。 */
function hex(bytes: Uint8Array): string {
  let text = ''; for (const value of bytes) text += value.toString(16).padStart(2, '0'); return text;
}

/** 同时核对inode、长度及纳秒mtime/ctime，避免路径被替换或同秒内覆盖时假装稳定。 */
function stamp(stat: fs.Stat): string {
  return String(stat.ino) + ':' + stat.size + ':' + String(stat.mtimeNs ?? stat.mtime) + ':' + String(stat.ctimeNs ?? stat.ctime);
}

/** 对普通路径使用NOFOLLOW；URI按系统授权打开，不尝试把它改写成沙箱路径。
 * @throws 文件权限、路径或系统I/O错误向任务负责人传播。
 */
async function openRead(path: string): Promise<fs.File> {
  return fs.open(path, fs.OpenMode.READ_ONLY | (path.indexOf('://') < 0 ? fs.OpenMode.NOFOLLOW : 0));
}

/** 短写必须继续写剩余子片；offset若有表示文件位置，并不是buffer内部偏移。
 * @throws 写入或取消错误向任务负责人传播。
 */
async function writeAll(fd: number, bytes: Uint8Array, cancelled: () => boolean): Promise<void> {
  let written = 0;
  while (written < bytes.length) {
    assertActive(cancelled);
    const part = bytes.slice(written, Math.min(bytes.length, written + COPY_CHUNK));
    const count = await fs.write(fd, part.buffer);
    if (count <= 0 || count > part.length) throw new Error('文件文件写入不完整');
    written += count;
  }
}
async function hashOpenedFile(opened: fs.File, path: string, cancelled: () => boolean,
  needSha1: boolean = true, needSha256: boolean = true): Promise<ExportFileHashes> {
    // 用途只决定CPU摘要工作，不跳过原fd/path前后身份、读取完整性、取消或owner关闭责任。
    if (!needSha1 && !needSha256) throw new Error('文件摘要至少需要一种算法');
    const before = await fs.stat(opened.fd); if (!before.isFile()) throw new Error('摘要输入不是普通文件');
    checkFileLength(before.size);
    const sha1 = needSha1 ? cryptoFramework.createMd('SHA1') : undefined;
    const sha256 = needSha256 ? cryptoFramework.createMd('SHA256') : undefined;
    let size = 0;
    while (size < before.size) {
      assertActive(cancelled); const buffer = new ArrayBuffer(Math.min(COPY_CHUNK, before.size - size));
      const count = await fs.read(opened.fd, buffer, { length: buffer.byteLength });
      if (count <= 0 || count > buffer.byteLength) throw new Error('摘要输入被截断');
      const bytes = new Uint8Array(buffer, 0, count);
      if (sha1 !== undefined) await sha1.update({ data: bytes });
      if (sha256 !== undefined) await sha256.update({ data: bytes });
      size += count;
    }
    assertActive(cancelled);
    if (stamp(before) !== stamp(await fs.stat(opened.fd)) || stamp(before) !== stamp(await fs.stat(path))) throw new Error('摘要读取期间文件发生变化');
    return { size: size, sha1: sha1 === undefined ? '' : hex((await sha1.digest()).data),
      sha256: sha256 === undefined ? '' : hex((await sha256.digest()).data) };
}
/**
 * Picker URI只允许写入新建的空文件，不TRUNC任何非空目标。先关闭并flush，再尽力重新打开读回。
 * 文档provider不支持读回时明确返回false；成功写入的长度和摘要仍来自实际流，而非计划估算。
 * 写中失败/取消没有跨provider原子rename保证，错误明确提示可能留下半成品，不能宣称旧文件已恢复。
 * @throws 目标非空、复制/同步/读回失败或取消错误交由任务负责人展示。
 */
export async function copyModFileToUri(archivePath: string, uri: string, cancelled: () => boolean,
  onProgress: (bytes: number) => void): Promise<ExportUriReceipt> {
  assertActive(cancelled); const source = await openRead(archivePath); let target: fs.File | undefined = undefined;
  let changed = false; let result: ExportUriReceipt = { size: 0, sha256: '', readbackVerified: false };
  try {
    const before = await fs.stat(source.fd); if (!before.isFile()) throw new Error('模组文件不是普通文件'); checkFileLength(before.size);
    target = await fs.open(uri, fs.OpenMode.READ_WRITE);
    if ((await fs.stat(target.fd)).size !== 0) throw new Error('目标文件已有内容，请另选新文件；未覆盖原文件');
    const sha = cryptoFramework.createMd('SHA256'); let total = 0;
    while (total < before.size) {
      assertActive(cancelled); const buffer = new ArrayBuffer(Math.min(COPY_CHUNK, before.size - total));
      const count = await fs.read(source.fd, buffer, { length: buffer.byteLength });
      if (count <= 0 || count > buffer.byteLength) throw new Error('文件复制读取不完整');
      const bytes = new Uint8Array(buffer, 0, count); changed = true;
      await writeAll(target.fd, bytes, cancelled); await sha.update({ data: bytes }); total += count; onProgress(total);
    }
    assertActive(cancelled); await fs.fsync(target.fd);
    if ((await fs.stat(target.fd)).size !== total || stamp(before) !== stamp(await fs.stat(source.fd)) ||
      stamp(before) !== stamp(await fs.stat(archivePath))) throw new Error('复制期间文件或目标大小发生变化');
    await fs.close(target); target = undefined;
    result = { size: total, sha256: hex((await sha.digest()).data), readbackVerified: false };
  } catch (error) {
    const message = (error as Error).message;
    throw new Error(message + (changed ? '；目标可能留下未完成文件，请在文件管理器删除后重新另存' : ''));
  } finally {
    // 即使目标close报错，源fd仍必须获得一次独立close机会。
    try { if (target !== undefined) await fs.close(target); } finally { await fs.close(source); }
  }
  let readback: fs.File | undefined = undefined;
  // 只允许官方基础文件IO中明确的授权/功能限制降级：13900001=操作未授权、
  // 13900012=Permission denied、13900031=Function not implemented。13900002代表
  // 目标不存在，13900005代表I/O故障；这些故障及未知异常均不能伪装成“不支持读回”。
  // 来源：https://developer.huawei.com/consumer/cn/doc/harmonyos-references/errorcode-filemanagement
  try { readback = await openRead(uri); } catch (error) {
    assertActive(cancelled);
    const code = (error as BusinessError).code;
    if (code === 13900001 || code === 13900012 || code === 13900031) return result;
    throw error as Error;
  }
  try {
    const actual = await hashOpenedFile(readback, uri, cancelled, false);
    if (actual.size !== result.size || actual.sha256 !== result.sha256) throw new Error('目标文件读回校验失败，请删除未完成文件后重新另存');
    result.readbackVerified = true;
  } finally { await fs.close(readback); }
  assertActive(cancelled); return result;
}
