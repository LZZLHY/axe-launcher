# 星渡变更记录

## 0.1.0-pre1 · 2026-12-23

首个源码预览，尚未发布安装包。

- 启用独立包名、数据目录、星帆图标和开屏。与 AMCL 并存时不自动搬迁账号和世界。
- 只支持微软设备授权。每次新游戏都验证 Java 版资格和匹配的档案。服务未放行、授权失败或玩家变化时终止启动。
- 原版游戏和资源使用 Mojang 下载地址，玩家头像仅使用官方纹理。禁止自定义身份服务和外部启动代理。
- 去掉上游应用内重签安装器、网关、云端日志、消息推送、整包导出及系统技能注册。保留必要的原生运行库与独立实例管理。
- 恢复上游社区刷新率与鼠标输入改动之前的实现。保留系统调度帧率上限，移除固定刷新率选项。

## English

Source preview with a separate bundle and original artwork. Game launches require online Microsoft authentication, Java Edition entitlement and profile checks. Removed the parent project's application installer, download relay, log upload, remote announcements, game archive export and system action registration. Retained library attribution and the independent input and scheduling paths. Minecraft Services access has not been granted for the configured registration.
