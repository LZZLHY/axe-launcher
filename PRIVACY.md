# 星渡隐私说明 · Privacy

更新于 2026 年 12 月 23 日

星渡由 LZZLHY 独立维护。它是基于 AMCL 的开放源码项目，不代表 Mojang 或 Microsoft。

账户与身份
只有你主动请求登录时才显示设备授权码。浏览器里的微软页面仍显示同一维护者注册的 AMCL Launcher。请核对应用和网址。不要分享验证码、密码或令牌。星渡不读取微软网页的密码或 Cookie。登录和令牌刷新使用 Microsoft、Xbox Live、XSTS 和 Minecraft Services。凭据使用 HarmonyOS 密钥库在本机加密保存，玩家名称、UUID 与官方外观数据用于展示和建立游戏会话。你可以在账户列表中移除账户，并在微软账户中管理授权。注册尚未获得游戏服务访问许可。

游戏、资源与本地数据
每次新游戏都需要通过 Java 版资格及档案验证，无法确认时会停止启动。原版游戏与资源从 Mojang 服务获取。模组、模组加载器、说明及 Java 运行环境从对应提供方获取，可能涉及 GitHub、Modrinth、MCIM、CurseForge、Fabric、Forge、NeoForge、Maven、Minecraft Wiki 等。服务提供方会收到连接信息和所请求的资源标识。请只安装可信的软件和模组，第三方代码在游戏进程中运行，也可能另行联网。

应用数据默认隔离在本应用的目录中。授予外部存储访问权限后，游戏文件可保存到星渡外部目录，卸载应用后可能保留。麦克风、蓝牙、传感器等按相应功能和系统授权使用。活动日志用于本机诊断。星渡不提供远程日志上传、推送或应用自更新。导出本地日志后请在分享前自行检查隐私信息。

项目与联系
https://github.com/LZZLHY/xingdu-launcher
3185300855@qq.com

## English

The application obtains a one-time device code when you choose to sign in. Enter it only on Microsoft’s verification page. The consent screen currently says **AMCL Launcher**, the existing registration maintained by the same developer. Xingdu never asks for your Microsoft password. Microsoft, Xbox Live, XSTS and Minecraft Services process the authorization and license requests. Login credentials are encrypted locally using HarmonyOS key storage. The displayed profile includes a player name, UUID and official cosmetic information. Accounts can be removed in the launcher and authorization can be managed in your Microsoft account.

Every new game requires a live entitlement and profile check. The application requests game files, runtimes, loaders, mods, metadata and textures from their respective services. Their operators receive connection information and the requested resource identifiers. Some optional resources are supplied by community services. Third-party mods run inside the game process and may communicate independently.

Xingdu uses its own application directory. If you grant access to external storage, files stored there may survive uninstallation. Microphone, Bluetooth and motion sensors support optional features. Diagnostics stay on this device. You choose whether to export a redacted log locally. Review its contents before sharing. This version has no cloud log upload, remote notification service or automatic application installer.

Contact [the maintainer](mailto:3185300855@qq.com) about this project. Do not post account details, sign-in codes, tokens or full logs in public issues.
