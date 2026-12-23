# 来源与修改说明 · Provenance

星渡由 LZZLHY 于 2026 年 12 月 23 日从 [AMCL 的公开源码 94acc36](https://github.com/LZZLHY/amcl/tree/94acc36c1ba599ae8b604de141054e2c84f374df) 派生，遵循原代码的 GPL-3.0-only 许可。[NOTICE](../NOTICE) 保留版权和修改说明。该起点是微软登录专用公开源码。星渡不导入上游 Git 历史、应用发布记录、用户数据或签名材料。

| 部分 | 星渡的处理 |
| --- | --- |
| 应用身份 | 使用 `com.lzzlhy.xingdu.launcher`，保留 `com.amcl.launcher` Java 类名和 ABI 标识以兼容既有桥接组件。两者用途不同 |
| 认证 | [现有个人目录注册](account-review.md)与原 AMCL 共用，微软端显示 AMCL Launcher。未新建应用或获得访问批准 |
| 图形与输入 | 以 [88640c3](https://github.com/LZZLHY/amcl/tree/88640c324d3070ea4f610844b50e9ea3f86d2f53) 为参考，恢复 [AMCL #43](https://github.com/LZZLHY/amcl/pull/43) 之前的调度控制器和 [#44](https://github.com/LZZLHY/amcl/pull/44) 之前的相对鼠标分发，不移植上述两份社区补丁。星渡保留自身版本解析、游戏进程和当前窗口管理 |
| 视觉 | [星帆图标](../assets/xingdu.svg)、标题图、星帆开屏和版本通道图标由本项目独立绘制。继续使用上游自有的花岸和小舟场景，未纳入旧启动器斧头标识及 PCL2 方块图标 |
| 发行与隐私 | 去除原应用的更新清单、签名、HDC 安装、网关、在线日志传输、完整游戏导出与远程控制。适配游戏启动参数和存储隔离 |
| 依赖 | [三项源码指针](../vendor-pins.json) 与 [依赖锁](../MyApplication/deps.lock) 一起核对。第三方库和上游修改各自保留许可。内置 Java 运行时目录包含发布者签名的原始来源元数据，实际传输只选择受支持的 GitHub 原件 |

## English

Xingdu Launcher is a GPL-3.0-only derivative of AMCL’s public Microsoft-only source. LZZLHY changed the application identity, artwork, account and storage boundaries, download routing and distribution features on 23 December 2026. The project restores earlier project-owned rendering and input paths instead of including the community changes in AMCL pull requests 43 and 44. Third-party dependencies retain their own licenses. Their upstream history is separate from the launcher changes.

This repository retains relevant Java class names, native interfaces and third-party build identifiers for compatibility. It does not claim that the launcher was written from scratch, that every third-party dependency is authored here or that Minecraft Services access has been approved.
