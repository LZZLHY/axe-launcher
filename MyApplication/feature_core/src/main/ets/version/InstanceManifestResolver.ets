/** 只读校验模组包继承关系、JAR 引用、加载器坐标和版本目录。 */
export type InstanceLoaderKind = 'vanilla' | 'fabric' | 'forge' | 'neoforge' | 'quilt' | 'unknown';
export interface InstanceManifestIssue {
  code: string;
  severity: 'error' | 'warning';
  message: string;
  path: string;
}

/** 由只读适配器提供各版本原始 JSON，解析层不调用有副作用的启动、合并或修复入口。 */
export interface InstanceManifestSource { id: string; jsonText: string; }
export interface InstanceLoaderInfo {
  kind: InstanceLoaderKind;
  version: string;
  /** 原始清单能确认时保留 group:artifact:精确发布版本，不能把 FML 自身版本当作加载器发布版本。 */
  coordinate?: string;
}
export interface ResolvedInstanceManifest {
  versionId: string;
  jarVersionId: string;
  vanillaVersion: string;
  loader: InstanceLoaderInfo;
  json: Record<string, Object>;
  sourceIds: string[];
  issues: InstanceManifestIssue[];
}


class InstancePath {
  static segment(part: string): boolean {
    return part.length > 0 && part.length <= 255 && part !== '.' && part !== '..'
      && !/[\\/:*?"<>|\u0000-\u001f\u007f]/.test(part) && !/[. ]$/.test(part)
      && !/^(con|prn|aux|nul|com[1-9]|lpt[1-9])(?:\.|$)/i.test(part);
  }
}

export class InstanceManifestResolver {
  /** 递归父版本最多 64 层，重复身份、缺父、非法 JSON 和环都阻止实例解析。 */
  static resolve(versionId: string, sources: InstanceManifestSource[]): ResolvedInstanceManifest {
    const result: ResolvedInstanceManifest = { versionId: versionId, jarVersionId: versionId, vanillaVersion: '',
      loader: { kind: 'vanilla', version: '' }, json: {}, sourceIds: [], issues: [] };
    if (!InstancePath.segment(versionId)) {
      InstanceManifestResolver.issue(result, 'VERSION_PATH', '版本目录名称不能安全用于解析');
      return result;
    }
    const byId = new Map<string, InstanceManifestSource>();
    for (const source of sources) {
      if (byId.has(source.id)) InstanceManifestResolver.issue(result, 'DUPLICATE_VERSION', '版本源身份重复');
      byId.set(source.id, source);
    }
    result.json = InstanceManifestResolver.visit(versionId, byId, [], result);
    result.jarVersionId = InstanceManifestResolver.jarOwner(versionId, byId, []);
    const jar = InstanceManifestResolver.string(result.json, 'jar');
    if (jar.length > 0) {
      if (!InstancePath.segment(jar) || result.sourceIds.indexOf(jar) < 0) {
        InstanceManifestResolver.issue(result, 'JAR_REFERENCE', '主 JAR 指向未核验的外部版本');
      } else result.jarVersionId = jar;
    }
    result.vanillaVersion = InstanceManifestResolver.vanilla(result.json);
    result.loader = InstanceManifestResolver.loader(result.json, result.vanillaVersion);
    if (result.vanillaVersion.length === 0) InstanceManifestResolver.issue(result, 'VANILLA_IDENTITY', '不能从版本内容确认真实 Minecraft 版本');
    if (InstanceManifestResolver.string(result.json, 'mainClass').length === 0) InstanceManifestResolver.issue(result, 'MAIN_CLASS', '版本没有可用的 mainClass');
    if (!Array.isArray(result.json['libraries'])) InstanceManifestResolver.issue(result, 'LIBRARIES_METADATA', '版本缺少完整 libraries 元数据');
    if (result.loader.kind === 'unknown') InstanceManifestResolver.issue(result, 'LOADER_IDENTITY', '无法确认此版本的加载器类型与精确版本');
    return result;
  }

  /** 只接收普通 JSON 对象，null、数组及标量均不拥有版本字段语义。 */
  static object(value: Object | undefined): Record<string, Object> {
    return value !== null && value !== undefined && typeof value === 'object' && !Array.isArray(value)
      ? value as Record<string, Object> : {};
  }

  /** 动态 JSON 的字符串读取统一严格校验，避免隐式强转产生路径或虚假身份。 */
  static string(value: Record<string, Object>, key: string): string {
    return typeof value[key] === 'string' ? value[key] as string : '';
  }

  /**
   * 从清单声明的游戏参数读取精确值，兼容 --key value 与 --key=value；不读取 AMCL 实际启动命令。
   * 同一身份选项出现不同值时返回空值，让上层拒绝模糊身份，不能按第一个或最后一个猜版本。
   */
  static argumentValue(json: Record<string, Object>, flag: string): string {
    const args: string[] = [];
    const game = InstanceManifestResolver.object(json['arguments'])['game'];
    if (Array.isArray(game)) for (const item of game as Object[]) if (typeof item === 'string') args.push(item as string);
    const legacy = InstanceManifestResolver.string(json, 'minecraftArguments');
    if (legacy.length > 0) args.push(...legacy.split(/\s+/));
    let result = '';
    for (let i = 0; i < args.length; i++) {
      let value = '';
      if (args[i] === flag && i + 1 < args.length && !args[i + 1].startsWith('--')) value = args[i + 1];
      else if (args[i].startsWith(flag + '=')) value = args[i].substring(flag.length + 1);
      if (value.length === 0) continue;
      if (result.length > 0 && result !== value) return '';
      result = value;
    }
    return result;
  }

  /** 后代覆盖父字段，libraries 按坐标身份替换，arguments 按父→子追加；原输入始终不改。 */
  private static visit(id: string, sources: Map<string, InstanceManifestSource>, visiting: string[], result: ResolvedInstanceManifest): Record<string, Object> {
    if (visiting.indexOf(id) >= 0 || visiting.length >= 64) {
      InstanceManifestResolver.issue(result, 'INHERITANCE_CYCLE', '版本继承存在环或超过安全深度');
      return {};
    }
    const source = sources.get(id);
    if (source === undefined) {
      InstanceManifestResolver.issue(result, 'PARENT_MISSING', '所选版本或父版本描述缺失', id);
      return {};
    }
    let child: Record<string, Object> = {};
    try {
      const parsed = JSON.parse(source.jsonText) as Object;
      if (parsed === null || typeof parsed !== 'object' || Array.isArray(parsed)) throw new Error('invalid object');
      child = parsed as Record<string, Object>;
    } catch (_) {
      InstanceManifestResolver.issue(result, 'VERSION_JSON', '版本 JSON 损坏或不是对象', id);
      return {};
    }
    const parentId = InstanceManifestResolver.string(child, 'inheritsFrom');
    let parent: Record<string, Object> = {};
    if (child['inheritsFrom'] !== undefined && (parentId.length === 0 || !InstancePath.segment(parentId))) {
      InstanceManifestResolver.issue(result, 'PARENT_PATH', '父版本名称非法', id);
    } else if (parentId.length > 0) {
      const stack = visiting.slice();
      stack.push(id);
      parent = InstanceManifestResolver.visit(parentId, sources, stack, result);
    }
    const merged: Record<string, Object> = {};
    for (const key of Object.keys(parent)) merged[key] = parent[key];
    for (const key of Object.keys(child)) merged[key] = child[key];
    // 旧格式没有结构化参数身份，简单覆盖会丢父参数，直接拼接又可能改变成对选项的含义。
    // 尚未建立可靠合并规则前，对父子均声明不同非空参数的链明确阻断，避免生成貌似完整的坏包。
    const parentLegacy = InstanceManifestResolver.string(parent, 'minecraftArguments');
    const childLegacy = InstanceManifestResolver.string(child, 'minecraftArguments');
    if (parentLegacy.length > 0 && childLegacy.length > 0 && parentLegacy !== childLegacy) {
      InstanceManifestResolver.issue(result, 'LEGACY_INHERITANCE_ARGUMENTS',
        '父子版本声明了不同的旧式启动参数，当前无法可靠合并，请先将版本整理为自包含描述', id);
    }
    // downloads 是命名产物集合；子版本只新增 server 等字段时仍须继承父 client 身份。
    const downloads: Record<string, Object> = {};
    const parentDownloads = InstanceManifestResolver.object(parent['downloads']);
    const childDownloads = InstanceManifestResolver.object(child['downloads']);
    for (const key of Object.keys(parentDownloads)) downloads[key] = parentDownloads[key];
    for (const key of Object.keys(childDownloads)) downloads[key] = childDownloads[key];
    if (Object.keys(downloads).length > 0) merged['downloads'] = downloads;
    const parentLibs = Array.isArray(parent['libraries']) ? parent['libraries'] as Object[] : [];
    const childLibs = Array.isArray(child['libraries']) ? child['libraries'] as Object[] : [];
    if (parent['libraries'] !== undefined || child['libraries'] !== undefined) {
      const libraries: Object[] = [];
      const childKeys = childLibs.map((lib: Object): string => InstanceManifestResolver.libraryKey(InstanceManifestResolver.object(lib)));
      for (const lib of childLibs) libraries.push(lib);
      for (const lib of parentLibs) if (childKeys.indexOf(InstanceManifestResolver.libraryKey(InstanceManifestResolver.object(lib))) < 0) libraries.push(lib);
      merged['libraries'] = libraries;
    }
    const pa = InstanceManifestResolver.object(parent['arguments']);
    const ca = InstanceManifestResolver.object(child['arguments']);
    const args: Record<string, Object> = {};
    for (const key of ['game', 'jvm']) {
      const par = Array.isArray(pa[key]) ? pa[key] as Object[] : [];
      const cur = Array.isArray(ca[key]) ? ca[key] as Object[] : [];
      if (par.length > 0 || cur.length > 0) args[key] = par.concat(cur);
    }
    if (Object.keys(args).length > 0) merged['arguments'] = args;
    // 本体真实 ID 必须在覆盖 id 之前保存；继承根本身就是原版时可作为可靠身份。
    if (InstanceManifestResolver.string(merged, 'clientVersion').length === 0 && parentId.length > 0) {
      merged['clientVersion'] = InstanceManifestResolver.string(parent, 'clientVersion') || InstanceManifestResolver.string(parent, 'id');
    }
    result.sourceIds.push(id);
    return merged;
  }

  /**
   * 主 JAR 按所选版本向父追溯，最近的 downloads.client 优先；递归合并阶段不能提前改这个选择，
   * 否则“父有继承、子自带 client”的链会误用祖父本体。环和 JSON 错误已由 visit 结构化报告。
   */
  private static jarOwner(id: string, sources: Map<string, InstanceManifestSource>, visiting: string[]): string {
    if (visiting.indexOf(id) >= 0 || visiting.length >= 64) return id;
    const source = sources.get(id);
    if (source === undefined) return id;
    try {
    const json = InstanceManifestResolver.object(JSON.parse(source.jsonText) as Object);
      const jar = InstanceManifestResolver.string(json, 'jar');
      if (jar.length > 0) return jar;
      if (InstanceManifestResolver.object(json['downloads'])['client'] !== undefined) return id;
      const parent = InstanceManifestResolver.string(json, 'inheritsFrom');
      if (parent.length > 0) {
        const stack = visiting.slice();
        stack.push(id);
        return InstanceManifestResolver.jarOwner(parent, sources, stack);
      }
    } catch (_) { return id; }
    return id;
  }

  /** 同 group:artifact[:classifier] 的后代声明覆盖父项，保持安装器的显式选择。 */
  private static libraryKey(lib: Record<string, Object>): string {
    const name = InstanceManifestResolver.string(lib, 'name');
    const parts = name.split(':');
    return parts.length >= 3 ? parts[0] + ':' + parts[1] + (parts.length > 3 ? ':' + parts[3] : '') : name;
  }

  /** 身份优先使用明确 clientVersion，再取 FML 参数，最后只接受形似官方版本号的 id。 */
  private static vanilla(json: Record<string, Object>): string {
    const explicit = InstanceManifestResolver.string(json, 'clientVersion');
    if (explicit.length > 0 && InstancePath.segment(explicit)) return explicit;
    const fmlVersion = InstanceManifestResolver.argumentValue(json, '--fml.mcVersion');
    if (fmlVersion.length > 0 && InstancePath.segment(fmlVersion)) return fmlVersion;
    const id = InstanceManifestResolver.string(json, 'id');
    return /^(?:[0-9]+\.[0-9]+(?:\.[0-9]+)?(?:[-_ ].*)?|[0-9]{2}w[0-9]{2}[a-z]|[ab][0-9].*)$/.test(id) ? id : '';
  }

  /** 只认精确 loader 坐标，不从用户目录名、下载历史或“最新版本”猜测。 */
  static loader(json: Record<string, Object>, vanilla: string): InstanceLoaderInfo {
    // 新 Forge 的 version.json 只有 fmlloader；NeoForge 26.x 只有 fancymodloader 模块。
    // FML 参数中的产品版本才是安装器/运行产物身份，不能把 loader 模块版本当作 NeoForge 版本。
    const neoVersion = InstanceManifestResolver.argumentValue(json, '--fml.neoForgeVersion');
    if (neoVersion.length > 0 && InstancePath.segment(neoVersion)) return { kind: 'neoforge', version: neoVersion,
      coordinate: 'net.neoforged:neoforge:' + neoVersion };
    const forgeVersion = InstanceManifestResolver.argumentValue(json, '--fml.forgeVersion');
    const forgeGroup = InstanceManifestResolver.argumentValue(json, '--fml.forgeGroup');
    if (forgeVersion.length > 0 && InstancePath.segment(forgeVersion)
      && (forgeGroup.length === 0 || forgeGroup === 'net.minecraftforge' || forgeGroup === 'net.neoforged')) {
      return { kind: forgeGroup === 'net.neoforged' ? 'neoforge' : 'forge', version: forgeVersion,
        coordinate: (forgeGroup || 'net.minecraftforge') + ':forge:' + vanilla + '-' + forgeVersion };
    }
    const libs = Array.isArray(json['libraries']) ? json['libraries'] as Object[] : [];
    for (const item of libs) {
      const name = InstanceManifestResolver.string(InstanceManifestResolver.object(item), 'name');
      const p = name.split(':');
      if (p.length < 3) continue;
      if (p[0] === 'net.fabricmc' && p[1] === 'fabric-loader') return { kind: 'fabric', version: p[2] };
      if (p[0] === 'org.quiltmc' && p[1] === 'quilt-loader') return { kind: 'quilt', version: p[2] };
      if (p[0] === 'net.neoforged' && (p[1] === 'neoforge' || p[1] === 'forge')) return { kind: 'neoforge', version: p[2].startsWith(vanilla + '-') ? p[2].substring(vanilla.length + 1) : p[2], coordinate: p.slice(0, 3).join(':').split('@')[0] };
      if (p[0] === 'net.minecraftforge' && p[1] === 'forge') return { kind: 'forge', version: p[2].startsWith(vanilla + '-') ? p[2].substring(vanilla.length + 1) : p[2], coordinate: p.slice(0, 3).join(':').split('@')[0] };
    }
    const main = InstanceManifestResolver.string(json, 'mainClass');
    return main === 'net.minecraft.client.main.Main' || main === 'net.minecraft.launchwrapper.Launch'
      && InstanceManifestResolver.string(json, 'minecraftArguments').indexOf('--tweakClass') < 0
      || main === 'net.minecraft.client.Minecraft' ? { kind: 'vanilla', version: '' } : { kind: 'unknown', version: '' };
  }

  /** 所有失败保持结构化，读取层和页面可展示同一原因，避免把空结果当作完整版本。 */
  private static issue(result: ResolvedInstanceManifest, code: string, message: string, path: string = ''): void {
    const issue: InstanceManifestIssue = { code: code, severity: 'error', message: message, path: path };
    result.issues.push(issue);
  }
}
