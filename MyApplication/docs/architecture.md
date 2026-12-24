# 斧头启动器运行路径

[应用配置](../AppScope/app.json5)定义独立的 `com.lzzlhy.axe.launcher` 身份。[模块配置](../entry/src/main/module.json5)中只有启动器入口对外开放。游戏窗口由内部 GameAbility 管理。

## 从登录到游戏进程

1. [账号管理](../account/src/main/ets/AccountManager.ets)仅接受微软账号。[微软账号](../account/src/main/ets/MicrosoftAccount.ets)通过设备授权、Xbox 和 Minecraft 服务建立会话。[凭据存储](../account/src/main/ets/AccountStorage.ets)使用[系统密钥提供方](../account/src/main/ets/HuksCryptoProvider.ets)。
2. 启动时使用当前账号在线检查游戏资格与玩家档案。检查相关入口和失效条件见[审核说明](../../docs/account-review.md)。
3. [桌面窗口交接](../entry/src/main/ets/runtime/DesktopLaunchSnapshot.ets)和[游戏页](../entry/src/main/ets/pages/McGamePage.ets)检查当前身份。启动确认只能消费一次。游戏页通过 [LaunchProfileBuilder](../launch/src/main/ets/LaunchProfileBuilder.ets)准备参数，再调用唯一的 Native 游戏启动入口。
4. [Native 桥](../entry/src/main/cpp/napi/napi_mc.cpp)进入 Java 运行时。输入、图形、音频和窗口适配位于 [C++ 层](../entry/src/main/cpp/)。[Java 启动层](../JavaApp/)维持与现有运行时的接口兼容。

## 安装与内容

- [下载管理](../feature_core/src/main/ets/download/McDownloader.ets)和[源选择](../feature_core/src/main/ets/download/SourceProber.ets)处理游戏版本、资源与库。游戏本体不随源码或 HAP 分发。
- [运行时管理](../launch/src/main/ets/JdkManager.ets)与版本安装分离。[图形选择](../launch/src/main/ets/GraphicsProfileResolver.ets)按设备和游戏事实确定后端。
- [模组管理](../mods/)和[手柄与触控](../gamecontrol/)各自维护配置。第三方内容会在游戏进程中运行，安装前应核实来源。
- 上游的 Java 包名、库名、构建变量和数据格式中保留部分 `AMCL` 标识。应用的包名、账号存储和用户可见品牌采用斧头启动器自己的标识。微软同意页展示当前登记的应用名称。
