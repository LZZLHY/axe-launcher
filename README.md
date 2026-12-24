![斧头启动器 · Axe Launcher](assets/cover.svg)

# 斧头启动器 · Axe Launcher

**简体中文** · [English](README.en.md) · [构建指南](docs/build.md) · [账号与验证](docs/account-review.md) · [隐私说明](PRIVACY.md)

斧头启动器是面向 HarmonyOS NEXT 手机、平板和电脑的独立开源 Minecraft Java 版启动器，由 LZZLHY 维护。项目从星渡更名而来，源自 [AMCL 的公开微软登录版](https://github.com/LZZLHY/amcl/tree/94acc36c1ba599ae8b604de141054e2c84f374df)。当前版本使用独立的应用包名、数据目录和微软注册。

**斧头启动器不是 Minecraft 官方产品，未经 Mojang 或 Microsoft 批准，与其无关联。**

> **源码预览，暂未发布安装包。** 仅在本人发起登录后，在微软网站确认应用名为 **Axe Launcher**。请勿把设备码发给他人。本应用尚未获得 Minecraft 游戏服务访问许可，目前无法完成游戏登录或进入游戏。

## 可以做什么

| 用途 | 功能 |
| --- | --- |
| 管理实例 | 安装和管理游戏版本，为不同实例隔离存档、模组与配置，查看本地运行日志 |
| 配置运行环境 | 选择 JDK 8、17、21 或 25，调整内存、分辨率与图形后端 |
| 管理模组 | 浏览与安装模组、资源包和光影，导入兼容的整合包，管理 Fabric、Forge 和 NeoForge 实例 |
| 操作游戏 | 手机和平板支持触控布局，电脑使用键鼠和独立游戏窗口，也能接入实体手柄 |

## 登录与数据

- 斧头启动器只提供微软设备授权。密码在微软网站输入。每次新游戏都要在线核对 Java 版游戏资格与玩家档案，单人和多人使用相同的规则。
- 无法验证时不会启动游戏。斧头启动器不提供本地用户名启动、第三方认证、非官方披风或游戏本体打包分发。
- 斧头启动器使用独立应用包名 `com.lzzlhy.axe.launcher`，不自动搬迁 AMCL 的账号、设置或世界。手动导入世界前请先备份，玩家 UUID 变化可能影响背包与位置。
- 游戏版本清单、原版客户端和资源从 Mojang 服务获取。模组与 Java 运行环境有各自的供应方。请只运行可信来源的模组。

## 从源码开始

使用 Git 克隆整个仓库，保留外层 Git 索引与子模块指针。在 DevEco Studio 中打开 [MyApplication](MyApplication/)。编译需要 HarmonyOS SDK 和另外准备的第三方依赖，完整步骤见[构建指南](docs/build.md)。

```powershell
git -c core.longpaths=true -c core.autocrlf=false clone https://github.com/LZZLHY/axe-launcher.git
Set-Location axe-launcher
node tools/verify.mjs
```

[源码来源与修改记录](docs/provenance.md) · [架构](MyApplication/docs/architecture.md) · [更新记录](CHANGELOG.md) · [贡献](CONTRIBUTING.md)

## 许可与联系

斧头启动器及上游 AMCL 的自有代码按 [GPL-3.0-only](LICENSE) 分发。第三方库、适配材料和资源的许可及署名见 [NOTICE](NOTICE) 和[组件清单](MyApplication/docs/CREDITS.md)。仓库包含构建所需的部分已编译运行库，不包含游戏本体。

维护者 [LZZLHY](https://github.com/LZZLHY) · [项目问题](https://github.com/LZZLHY/axe-launcher/issues) · [联系邮箱](mailto:3185300855@qq.com)
