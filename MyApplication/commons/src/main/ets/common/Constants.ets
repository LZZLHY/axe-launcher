/**
 * Constants.ets — 全局常量定义
 *
 * 统一管理颜色、字体大小、间距、运行时版本策略等常量，避免硬编码。
 */

// ===== 运行时策略与历史导出别名 =====
// 默认游戏路由仍有本地保守阈值；可安装版本全集由可信 JSON 与磁盘槽位生成。
// *_RELEASE_TAG / *_RELEASE_ASSET 是旧资产的冻结别名，不决定新的目录推荐，
// 不能为一次 JDK 更新重新修改这些值。新源数据在 mc-ohos-resources/catalog/source.json。
export const SUPPORTED_JDK_VERSION = '17'
// 兼容旧消费者的共享视图，由 JdkManager 从可信 JSON 与本地安装同步；不再硬编码全集合。
export const SUPPORTED_JDK_VERSIONS: string[] = []
/** 数字槽位与 native writer/use 锁保持同一规则；偏好读取不能因为离线目录不含它就丢失。 */
export function isJdkSlotVersion(value: string): boolean {
  return typeof value === 'string' && new RegExp('^[1-9][0-9]{0,2}$').test(value) && Number(value) >= 8;
}
export const SUPPORTED_RELEASE_TAG = 'v17.0.13-ohos-5'
export const SUPPORTED_RELEASE_ASSET = 'jdk17-ohos-full-v5.zip'

// JDK 选择的特殊哨兵值：
//   - 全局设置 / 单版本覆盖里，'auto' = 按 MC 版本纪元自动路由（JdkManager.resolveLaunchJdk）。
//   - 单版本覆盖里，'' = 跟随全局设置；具体版本号（'8'/'17'/'21'/'25'）= 硬覆盖（即便与纪元不匹配
//     也照用，供调试"错误 JDK 也能启动"）。
export const JDK_AUTO = 'auto'

// JDK 21 release（2026-05-19 v6 上线，"⚠️ 实验性"）
// v6 关键变化：放弃 Cacio AWT，改走 -Djava.awt.headless=true + sun.awt.HeadlessToolkit
//             真 headless 路径，patch 0009 + libawt_xawt.so stub 全部移除。
//             详见 docs/archive/jdk21-awt-headless-journey-202605.md §5（第一阶段方案）。
// 此为历史兼容身份；下载摘要和后续推荐由运行时目录提供。
export const JDK21_RELEASE_TAG = 'v21.0.5-ohos-7'
export const JDK21_RELEASE_ASSET = 'jdk21-ohos-full-v7.zip'

// JDK 25 release（2026-05-30 上线，MC 26.1+ YY.D.H 纪元首个要求 Java 25）
// 与 21 同构 8 个 OHOS patch（全部 __MUSL__ 门控），真 headless 模式。
// 详见 docs/adaptation/JDK25_ADAPTATION_ASSESSMENT.md。
// 此为历史兼容身份；下载摘要和后续推荐由运行时目录提供。
export const JDK25_RELEASE_TAG = 'v25.0.4-ohos-2'
export const JDK25_RELEASE_ASSET = 'jdk25-ohos-full-v2.zip'

// MC 版本 → 推荐 JDK 的路由阈值（含 1.20.5 起需要 JDK 21）
// MC ≤ 1.20.4 走 17；1.20.5 ≤ MC ≤ 1.x 走 21（与 Mojang 自身的 java-runtime 切换一致）；
// MC 26.1+（YY.D.H 新纪元）走 25。纪元判定见 McVersionUtils.detectMcEra。
export const JDK21_MIN_MC_VERSION = '1.20.5'

// MC 官方 Vulkan 渲染后端（Vibrant Visuals）起始版本。26.2 起 Options→Video→Graphics API
// 可在 OpenGL/Vulkan 间切换；Vulkan 稳定后 Mojang 计划移除 OpenGL。用户选 ≥ 此版本时，
// VulkanCapability 服务会静默跑 native 探针，按设备能力提示"Vulkan 可用 / 不可用"。
// 详见 docs/adaptation/VULKAN_ADAPTATION_PLAN.md §十。
export const VULKAN_MIN_MC_VERSION = '26.2'

// 下载前设备可行性和安装后客户端审计共用此已核实的要求身份。后续版本的下载页可按
// 它给参考报告，但启动资格仍由真实客户端摘要、窗口和运行库检查决定，不能据此外推。
export const VULKAN_264_REFERENCE_VERSION: string = '26.4-snapshot-1'
export const VULKAN_264_REQUIREMENT_ID: string = 'minecraft-26.4-snapshot1-sdl-vulkan-v1'

// 星渡使用独立的包、存档目录和项目主页。不会查询原项目的更新清单。
export const APP_NAME = '星渡'
export const APP_VERSION = '0.1.0-pre1'
export const APP_FULL_NAME = 'Xingdu Launcher'
export const BRAND_DISCLAIMER =
  '星渡由 LZZLHY 维护，是基于 AMCL 公开代码的独立开源启动器。它不是 Minecraft 官方产品，' +
  '与 Mojang 或 Microsoft 无关联，未经其批准。请使用拥有 Java 版许可的微软账户。'
export const APP_REPO_URL = 'https://github.com/LZZLHY/xingdu-launcher'
export const AUTHOR_EMAIL = '3185300855@qq.com'
export const QQ_GROUP_ID = ''
// 旧接口只作内部类型兼容。远程消息、日志、赞助、安装器和自动更新均不提供。
export const AMCL_WEB_BASE: string = ''
export const SPONSOR_PAGE_URL: string = ''
export const FEEDBACK_PAGE_URL = APP_REPO_URL + '/issues'
export const DOCS_INSTALL_URL = APP_REPO_URL + '/blob/main/docs/build.md'
export const DOCS_INSTALL_FALLBACK_URL = DOCS_INSTALL_URL
export const DOCS_NO_JIT_URL = APP_REPO_URL + '/blob/main/docs/build.md#jit'
export const DOCS_NO_JIT_FALLBACK_URL = DOCS_NO_JIT_URL
export const PRIVACY_POLICY_URL = APP_REPO_URL + '/blob/main/PRIVACY.md'
export const UPDATE_MANIFEST_URLS: string[] = []
export const CHANGELOG_JSON_URLS: string[] = []
export const CHANGELOG_RAWFILE = 'changelog.json'
export const CHANGELOG_PAGE_URL = APP_REPO_URL + '/blob/main/CHANGELOG.md'

// ===== 日志 =====
// 主 domain（向后兼容：未指定 domain 的旧调用仍走这个）
// 0xA000~0xAFFF 段是 OHOS 应用约定可用的 domain 范围
export const LOG_DOMAIN = 0xA000

// 子系统 domain — DevEco Hilog 面板可按 `--domain 0xA002` 一键过滤
// 2026-05-10（LOG-P1-2）：账户/下载/启动/modloader/UI/native 五分类
export const LOG_DOMAIN_DOWNLOAD  = 0xA001
export const LOG_DOMAIN_ACCOUNT   = 0xA002
export const LOG_DOMAIN_LAUNCH    = 0xA003
export const LOG_DOMAIN_MODLOADER = 0xA004
export const LOG_DOMAIN_UI        = 0xA005
export const LOG_DOMAIN_NATIVE    = 0xA006

// ===== 下载镜像源 =====
export const BMCLAPI_HOST = 'bmclapi2.bangbang93.com'
export const BMCLAPI_BASE = 'https://' + BMCLAPI_HOST
export const MOJANG_META = 'https://piston-meta.mojang.com'
export const MOJANG_RESOURCES = 'https://resources.download.minecraft.net'
export const MOJANG_LIBRARIES = 'https://libraries.minecraft.net'

// Tab 颜色
export const COLOR_TAB_ACTIVE_DEFAULT = '#007DFF'
export const COLOR_TAB_INACTIVE = '#E0E0E0'
export const COLOR_TEXT_DARK = '#333333'
export const COLOR_TEXT_LIGHT = '#FFFFFF'
export const COLOR_TEXT_SECONDARY = '#888888'
export const COLOR_TEXT_HINT = '#AAAAAA'

// 状态颜色
export const COLOR_SUCCESS = '#4CAF50'
export const COLOR_WARNING = '#FF9800'
export const COLOR_ERROR = '#F44336'
export const COLOR_DISABLED = '#999999'

// 测试模块颜色
export const COLOR_JIT = '#007DFF'
export const COLOR_JVM = '#FF5722'
export const COLOR_GLES = '#4CAF50'
export const COLOR_VULKAN = '#9C27B0'
export const COLOR_GLFW = '#795548'
export const COLOR_GL4 = '#E91E63'
export const COLOR_JVM_EMBED = '#00BCD4'
export const COLOR_MOBILEGLUES = '#FF6F00'
export const COLOR_LWJGL = '#3F51B5'
export const COLOR_MC_LAUNCH = '#F44336'

// 背景
export const COLOR_BG_PANEL = '#F5F5F5'
export const COLOR_BG_LOG = '#607D8B'

// 字体
export const FONT_SIZE_TITLE = 24
export const FONT_SIZE_BODY = 13
export const FONT_SIZE_SMALL = 12
export const FONT_SIZE_TINY = 11
export const FONT_SIZE_MICRO = 10

// 星渡目前指定同一维护者个人目录中的注册。它在微软授权页仍显示 AMCL Launcher。
// 未取得 Minecraft Services 白名单资格；注册或微软同意本身均不代表具有游戏服务权限。
export const MSA_CLIENT_ID: string = '51d114e8-f13f-4442-a4d0-f6b8a15dbd3b'
export const MSA_DISPLAY_NAME: string = 'AMCL Launcher'
export function hasMicrosoftClient(): boolean {
  return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(MSA_CLIENT_ID) &&
    MSA_CLIENT_ID !== '00000000-0000-0000-0000-000000000000'
}
export function requireMicrosoftClient(): void {
  if (!hasMicrosoftClient()) throw new Error('星渡尚未配置有效的微软应用 ID，无法登录或启动游戏。')
}
export const MSA_REDIRECT_URI = 'https://login.live.com/oauth20_desktop.srf'
export const MSA_SCOPE = 'XboxLive.signin offline_access'
export const MSA_AUTHORITY = 'https://login.microsoftonline.com/consumers'
export const MSA_AUTHORIZE_URL = MSA_AUTHORITY + '/oauth2/v2.0/authorize'
export const MSA_TOKEN_URL = MSA_AUTHORITY + '/oauth2/v2.0/token'
export const MSA_DEVICE_CODE_URL = MSA_AUTHORITY + '/oauth2/v2.0/devicecode'
export const MSA_LOGOUT_URL = 'https://login.live.com/oauth20_logout.srf'

// Xbox Live / Minecraft Services（M2 落地，写死）
export const XBL_AUTH_URL = 'https://user.auth.xboxlive.com/user/authenticate'
export const XSTS_AUTH_URL = 'https://xsts.auth.xboxlive.com/xsts/authorize'
export const MC_BEARER_URL = 'https://api.minecraftservices.com/authentication/login_with_xbox'
// 每次启动均以同一份 Minecraft 令牌查询游戏资格与档案。
export const MC_ENTITLEMENTS_URL = 'https://api.minecraftservices.com/entitlements/mcstore'
export const MC_PROFILE_URL = 'https://api.minecraftservices.com/minecraft/profile'
// 切换 active cape：PUT 设新 cape (body {"capeId":"<uuid>"}) / DELETE 取消 cape。
// 都返回新的 profile JSON（与 MC_PROFILE_URL 同 schema）。
export const MC_ACTIVE_CAPE_URL = 'https://api.minecraftservices.com/minecraft/profile/capes/active'
