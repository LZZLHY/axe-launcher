# 构建星渡 · Building Xingdu

[首页](../README.md) · [English overview](../README.en.md) · [账号与审核](account-review.md) · [第三方依赖](../MyApplication/docs/CREDITS.md)

使用 **Windows x64** 和独立的 Git 克隆。仓库保留三个源码子模块的精确提交，GitHub 自动生成的 ZIP 缺少这部分身份信息。这里构建的是未签名的 `default` 产品，目标 API 23，最低 API 20，面向 arm64 手机、平板和电脑。构建不需要微软账号、AppID 密钥、设备、签名证书或任何 AMCL 私有仓库。

## 1. 下载源码并检查

建议在盘符下较短的目录工作。首次克隆不加 `--recursive`，由准备脚本按锁文件还原依赖。

```powershell
git -c core.longpaths=true -c core.autocrlf=false clone https://github.com/LZZLHY/xingdu-launcher.git
Set-Location xingdu-launcher
git config core.longpaths true
git config core.autocrlf false
node tools/verify.mjs
```

来源检查只要求 Git 和 Node.js 22。账号、游戏进程和存储的宿主测试还要 TypeScript 5.9.3。以下示例把下载内容放在仓库外。把示例路径换成自己的目录。

```powershell
$cache = 'D:\build-cache\xingdu'
npm install --prefix "$cache\host" --no-save --no-audit --no-fund --ignore-scripts typescript@5.9.3
$env:AMCL_ETS_TYPESCRIPT = "$cache\host\node_modules\typescript"
node tools/test.mjs
```

这些用例模拟系统接口和网络响应，不会发起真实授权，也无法判断白名单状态。

## 2. 准备编译环境

| 工具 | 要求 |
| --- | --- |
| Windows | PowerShell 7.2 或更高版本，Git for Windows 和自带的 Bash，Python 3.11 或更高版本，Node.js 22。`git`、`python`、`node` 和 `pwsh` 均需在 PATH 中 |
| HarmonyOS | DevEco 命令行工具的 `bin` 目录需要 `ohpm.bat` 和 `hvigorw.bat`。SDK 根目录下应有 `default/openharmony/native/llvm/bin/llvm-readelf.exe` 及 HarmonyOS、ArkTS 和 Native 组件 |
| 版本 | [工具链记录](../MyApplication/toolchain.lock)使用 SDK 26.0.0.105、Hvigor 6.26.4、BiSheng clang 15.0.4 和 CMake 3.28.2 |
| Java | 完整 JDK 21 用于工程构建，完整 JDK 25 用于读取和编译兼容层输入。两者都需要 `javac.exe` |
| 网络 | 首次准备依赖需访问 GitHub、Maven、ohpm 以及兼容层清单内的下载源。保留 TLS 证书和锁文件检查 |

## 3. 构建并验收

[PowerShell 入口](../tools/build.ps1)以模板生成本地未签名配置。已有 `build-profile.json5` 或 `local.properties` 内容不匹配时脚本停止，请在新的工作副本操作。可在 DevEco Studio 里打开 [MyApplication](../MyApplication/) 阅读和调试源码。不要把个人路径或签名配置提交进 Git。

```powershell
$build = @{
  CommandLineTools = 'D:\DevEco\command-line-tools'
  SdkHome = 'D:\DevEco\command-line-tools\sdk'
  Java21 = 'D:\Java\jdk-21'
  Java25 = 'D:\Java\jdk-25'
  Cache = 'D:\build-cache\xingdu'
  Mode = 'release'
}
& .\tools\build.ps1 @build
```

依赖已经就绪后，可用 `& .\tools\build.ps1 @build -UsePreparedDependencies` 复核现有输入并重建。改 `Mode` 为 `debug` 可构建调试版，两种模式会写入同一路径。独立的 Hvigor 插件缓存仍可能需要联网。

脚本准备 [Git 和 Native 依赖](../MyApplication/scripts/prepare-public-deps.mjs)、[兼容层输入](../MyApplication/scripts/prepare-game-compat-inputs.py) 与 ohpm 模块，再运行 `hvigorw assembleHap --mode module -p product=default -p buildMode=release --no-daemon`。第一次可能耗时较长。出现缺失或内容摘要不一致时，请先检查具体的下载源、代理和本地工作树改动。

输出位于 `MyApplication/entry/build/default/outputs/default/entry-default-unsigned.hap`。脚本核对产品配置、Native 库依赖、SDL、LWJGL、账号路径和[归档内容](../tools/check-package.py)，并打印版本、模式、Git 提交和 SHA-256。单独复核可运行

```powershell
python -B tools/check-package.py MyApplication/entry/build/default/outputs/default/entry-default-unsigned.hap release
```

构建会编译 ArkTS、Java 启动与兼容层、应用 Native 代码、MobileGlues 和 OpenAL，并使用固定的 MobileGL、SDL、LWJGL Native、curl 等制品。部分自动生成的 Java 产物和锁文件可能产生本地差异，请检查后再提交。本流程不签名、不安装、不发布，也不承诺所有第三方二进制可逐字节复现。游戏客户端不在 HAP 中，构建成功不能证明真机已能进入游戏。当前服务访问状态见[账号说明](account-review.md)。

## English quick start

Use a full Git clone on Windows x64. Run the first block above for source checks and the second for tests with mocked services. The build needs PowerShell 7.2+, Git Bash, Python 3.11+, Node 22, JDKs 21 and 25, the DevEco command-line tools and a complete HarmonyOS SDK. Set the five paths and mode in the build block, then run it in PowerShell 7. The SDK path must contain `default/openharmony`. The cache must be outside the checkout.

The first build fetches dependencies. Reuse them with `-UsePreparedDependencies` after preparing the complete checkout. The script refuses to overwrite different local settings. It produces and checks an unsigned arm64 HAP for the current commit. No private repository, signing key, player credentials or device are required. Selected third-party libraries are prebuilt. Passing these checks does not enable Minecraft Services access or verify gameplay on a device.
