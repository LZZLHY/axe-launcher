# 斧头启动器 · Axe Launcher Privacy

更新于 2026 年 12 月 24 日

斧头启动器（Axe Launcher）由 LZZLHY 独立维护，未经 Mojang 或 Microsoft 批准，与其无关联。本说明仅适用于应用包 com.lzzlhy.axe.launcher。当前提供源码预览，尚未获得 Minecraft 游戏服务访问许可。

## 登录与游戏资格

只有你主动登录时，应用才向微软请求一次性设备码。请在微软网站核对名称 Axe Launcher，不要把登录码发给其他人。启动器不读取微软网页的密码或 Cookie。微软、Xbox Live、XSTS 和 Minecraft Services 处理身份验证请求。应用使用令牌查询 Java 版游戏许可、玩家名称、UUID 和官方皮肤、披风资料。每次新游戏都要联网确认游戏资格和匹配档案，无法确认时会停止启动。

## 凭据与移除

登录凭据使用 HarmonyOS 密钥库保护的密钥在本机加密保存。微软授权中的 offline_access 用于刷新登录状态，不授予离线游玩能力。你可以在账号列表中移除账号，并在微软账号的应用授权页面撤销许可。账号移除不会删除本地世界或模组。其他应用注册的凭据不能用于本应用。

## 资源和第三方服务

原版游戏本体和资源从 Mojang 服务获取。按你使用的功能，Java 运行环境、模组、整合包、加载器、依赖和说明可能来自 GitHub、Modrinth、MCIM、CurseForge、Fabric、Forge、NeoForge、Maven 或 Minecraft Wiki。提供方会收到连接信息、资源标识和相应的请求参数。第三方模组可在游戏进程中运行并自行联网，请只安装可信内容。

## 设备与本地数据

应用使用自己的数据目录。启用外部存储后，游戏文件可保存在系统下载目录，卸载后可能保留。需要彻底清理时，请先备份世界，再检查本应用的外部目录。语音、游戏控制器、传感器及剪贴板按功能与系统授权使用。诊断记录默认保存在设备上。本应用不提供远程日志上传、推送或自动安装。手动导出脱敏日志时，请在对外分享前检查可能保留的个人信息。

## 项目与联系

[项目仓库](https://github.com/LZZLHY/axe-launcher) · [联系维护者](mailto:3185300855@qq.com) · [登录与游戏资格](docs/account-review.md)

## English

**Scope.** This notice applies to Axe Launcher, package `com.lzzlhy.axe.launcher`, maintained by LZZLHY. This independent source preview is not approved by or affiliated with Mojang or Microsoft. Minecraft Services access has not been approved.

**Sign-in.** When you choose to sign in, the launcher requests a one-time device code from Microsoft. Check for **Axe Launcher** on Microsoft’s site. Never send a code to another person. The launcher does not read your Microsoft password or browser cookies. Microsoft, Xbox Live, XSTS and Minecraft Services handle authentication. The launcher uses tokens to verify Java Edition entitlement and load the matching profile, UUID, name, official skin and cape data. Verification must succeed online before each new game.

**Storage and removal.** Credentials are encrypted locally using keys protected by HarmonyOS. The `offline_access` scope allows token renewal. It does not permit offline play. Remove an account in the launcher and revoke access through your Microsoft account to discontinue authorization. Removing an account leaves local worlds and mods intact. Credentials issued to other clients are not accepted.

**Services and files.** Game files and assets are obtained from Mojang services. Depending on the features you use, downloads or metadata may come from GitHub, Modrinth, MCIM, CurseForge, Fabric, Forge, NeoForge, Maven and Minecraft Wiki. Those providers receive connection details and the resource identifiers and parameters needed for a request. Only install trusted mods. They execute in the game process and may connect to other services.

**Device features.** Game files saved in the external Downloads directory may survive uninstallation. Back up worlds before removing them. Voice, controllers, motion sensors and clipboard features use the relevant system permissions. Logs stay on the device unless you export and share them. Review exported logs before sharing. The application has no remote log uploader, push notifications or automatic installer.

[Contact the maintainer](mailto:3185300855@qq.com) · [Project](https://github.com/LZZLHY/axe-launcher) · [Sign-in and ownership checks](docs/account-review.md)
