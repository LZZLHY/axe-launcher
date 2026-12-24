# 斧头启动器的构建入口

完整流程见[构建斧头启动器 · Building Axe](../../docs/build.md)。工程使用外层 Git 仓库和[固定子模块](../../vendor-pins.json)。从仓库根运行 `node tools/verify.mjs` 检查产品、依赖和应用入口。

当前构建只有 `default`。应用标识、版本和兼容范围分别见[应用配置](../AppScope/app.json5)和[产品配置](../config/products.json)。HAP 中的 `product-profile.json` 记录本仓库的 Git 提交。构建及验收不需要上游的发布清单、签名、安装服务或私有仓库。
