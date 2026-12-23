![星渡 · Xingdu Launcher](assets/cover.svg)

# 星渡 · Xingdu Launcher

**简体中文** · [English](README.en.md) · [构建指南](docs/build.md) · [账号与验证](docs/account-review.md) · [隐私说明](PRIVACY.md)

星渡是一款面向 HarmonyOS NEXT 手机、平板和电脑的独立开源启动器，用于管理和启动 Minecraft Java 版。项目由 LZZLHY 维护，基于 [AMCL 的公开微软登录版](https://github.com/LZZLHY/amcl/tree/94acc36c1ba599ae8b604de141054e2c84f374df) 开发。

**星渡不是 Minecraft 官方产品，未经 Mojang 或 Microsoft 批准，与其无关联。**

> **当前为源码预览版。** 本仓库未发布安装包。微软授权页会显示同一维护者注册的 **AMCL Launcher**。该应用注册尚未获准访问 Minecraft 游戏服务，因此目前无法通过星渡进入游戏。请勿反复授权或向任何人提供登录码。

## 可以做什么

| 用途 | 功能 |
| --- | --- |
| 管理实例 | 安装和管理游戏版本，为不同实例隔离存档、模组与配置，查看本地运行日志 |
| 配置运行环境 | 选择 JDK 8、17、21 或 25，调整内存、分辨率与图形后端 |
| 管理模组 | 浏览与安装模组、资源包和光影，导入兼容的整合包，管理 Fabric、Forge 和 NeoForge 实例 |
| 操作游戏 | 手机和平板支持触控布局，电脑使用键鼠和独立游戏窗口，也能接入实体手柄 |

## 登录与数据

- 星渡只提供微软设备授权。密码在微软网站输入。每次新游戏都要在线核对 Java 版游戏资格与玩家档案，单人和多人使用相同的规则。
- 无法验证时不会启动游戏。星渡不提供本地用户名启动、第三方认证、非官方披风或游戏本体打包分发。
- 星渡使用独立应用包名 `com.lzzlhy.xingdu.launcher`，不自动搬迁 AMCL 的账号、设置或世界。手动导入世界前请先备份，玩家 UUID 变化可能影响背包与位置。
- 游戏版本清单、原版客户端和资源从 Mojang 服务获取。模组与 Java 运行环境有各自的供应方。请只运行可信来源的模组。

## 从源码开始

使用 Git 克隆整个仓库，保留外层 Git 索引与子模块指针。在 DevEco Studio 中打开 [MyApplication](MyApplication/)。编译需要 HarmonyOS SDK 和另外准备的第三方依赖，完整步骤见[构建指南](docs/build.md)。

```powershell
git -c core.longpaths=true -c core.autocrlf=false clone https://github.com/LZZLHY/xingdu-launcher.git
Set-Location xingdu-launcher
node tools/verify.mjs
```

[源码来源与修改记录](docs/provenance.md) · [架构](MyApplication/docs/architecture.md) · [更新记录](CHANGELOG.md) · [贡献](CONTRIBUTING.md)

## 许可与联系

星渡及上游 AMCL 的自有代码按 [GPL-3.0-only](LICENSE) 分发。第三方库、适配材料和资源的许可及署名见 [NOTICE](NOTICE) 和[组件清单](MyApplication/docs/CREDITS.md)。仓库包含构建所需的部分已编译运行库，不包含游戏本体。

维护者 [LZZLHY](https://github.com/LZZLHY) · [项目问题](https://github.com/LZZLHY/xingdu-launcher/issues) · [联系邮箱](mailto:3185300855@qq.com)
