# FloatingFix 3.3.1 签名 APK 溯源验收

核验日期：2026-11-23。证据源为 ChatGPT Library 保存的 Work 原始未签名 APK、签名 APK 和对应源码 ZIP；未重编译或重新签名。

| 文件 | 字节 | SHA-256 |
|---|---:|---|
| 未签名 ARM64 APK | 60,755,663 | `45e0eab29202cc753f0d1070c278fbdbc0da7967eb2cd8fcfdbdbc2c12d67b3d` |
| 签名 ARM64 APK | 60,757,693 | `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b` |
| Corresponding Source ZIP | 54,102,341 | `73aa0d48c82cb2683066b58f48a8297eb7e8741bd7cc42f3d74d85d93d94e81f` |

逐项检查：两包各含 1,342 个 ZIP 条目；解压内容 SHA-256、原始压缩字节、CRC、压缩大小均一致，差异 0。包含 39 个 DEX 和 13 个 ARM64 .so，Manifest 相同。签名包新增 2,030 字节 APK v2 签名块，ZIP 中央目录相应顺移，未改变应用文件。设备 A 的 `apksigner` 校验 v2 和原证书指纹均通过（由用户提供 Termux 原始输出）。

源码 ZIP 的 `SOURCE-FILES.sha256` 列出 1,819 个常规源码文件，逐项校验全部匹配。五份补丁及固定上游提交与 `source/SOURCES.json` 对应。

**证据边界**：APK 字节对应关系经过独立二进制比对；源码来源依赖既有 Work 构建及测试记录，不等于独立复现了一次确定性重建。设备上的应用行为与 Phone Use 的独立 UI 运行记录不由二进制检查自动证明。

[构建和回归报告](TEST-3.3.1.md) · [设备 A 验收摘要](ACCEPTANCE-3.3.1.md)
