# 来源与修改说明 · Provenance

2026 年 12 月 23 日，LZZLHY 从 [AMCL 的公开微软登录版](https://github.com/LZZLHY/amcl/tree/94acc36c1ba599ae8b604de141054e2c84f374df) 派生了[星渡源码预览](https://github.com/LZZLHY/axe-launcher/tree/ec1a467a9657de5e5c58f8ddc80b7f1a09bffbc1)。12 月 24 日，这一项目更名为斧头启动器（Axe Launcher），保留仓库历史并启用专属微软注册与新包名。上游版权和 GPL-3.0-only 许可见 [NOTICE](../NOTICE)。项目不携带 AMCL 的用户账号、发布记录或签名。

| 部分 | 斧头启动器的处理 |
| --- | --- |
| 应用身份 | 使用 `com.lzzlhy.axe.launcher`，保留 `com.amcl.launcher` Java 类名和 ABI 标识以兼容既有桥接组件。两者用途不同 |
| 认证 | [Axe Launcher 专用注册](account-review.md)面向个人微软账号。早期星渡预览所引用的 AMCL 注册申请未获批准。本次更名和新注册不会产生白名单授权 |
| 图形与输入 | 以 [88640c3](https://github.com/LZZLHY/amcl/tree/88640c324d3070ea4f610844b50e9ea3f86d2f53) 为参考，恢复 [AMCL #43](https://github.com/LZZLHY/amcl/pull/43) 之前的调度控制器和 [#44](https://github.com/LZZLHY/amcl/pull/44) 之前的相对鼠标分发，不移植上述两份社区补丁。斧头启动器保留自身版本解析、游戏进程和当前窗口管理 |
| 视觉 | [独立斧头标志](../assets/axe.svg)、山林封面和开屏由项目自行绘制。图标没有采用游戏道具贴图或 AMCL 的旧斧头标识。首页沿用上游自有场景 |
| 发行与隐私 | 去除原应用的更新清单、签名、HDC 安装、网关、在线日志传输、完整游戏导出与远程控制。适配游戏启动参数和存储隔离 |
| 依赖 | [三项源码指针](../vendor-pins.json) 与 [依赖锁](../MyApplication/deps.lock) 一起核对。第三方库和上游修改各自保留许可。内置 Java 运行时目录包含发布者签名的原始来源元数据，实际传输只选择受支持的 GitHub 原件 |

## English

On 23 December 2026, LZZLHY published the Xingdu source preview as a GPL-3.0-only derivative of AMCL’s public Microsoft-only branch. On 24 December the project became Axe Launcher. Its new Microsoft registration, package, storage, icon and splash screen are specific to Axe Launcher. The previous preview referred to an AMCL registration whose requests were not approved. Its credentials cannot be used in this version.

The repository preserves its history, attribution and the relevant runtime interfaces. The launcher uses the project’s earlier rendering and mouse input paths, excluding the community changes in AMCL pull requests 43 and 44. Third-party libraries retain their own licenses. Compatibility identifiers inside the Java and native runtimes do not select an account provider or an application ID.
