# FloatingFix 3.3.1 签名 APK 溯源验收

核验日期：2026-11-23。证据源为构建环境与离线构建归档保存的原始未签名 APK、签名 APK 和对应源码 ZIP；未重编译或重新签名。

| 文件 | 字节 | SHA-256 |
|---|---:|---|
| 未签名 ARM64 APK | 60,755,663 | `45e0eab29202cc753f0d1070c278fbdbc0da7967eb2cd8fcfdbdbc2c12d67b3d` |
| 签名 ARM64 APK | 60,757,693 | `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b` |
| Corresponding Source ZIP | 54,102,341 | `73aa0d48c82cb2683066b58f48a8297eb7e8741bd7cc42f3d74d85d93d94e81f` |

逐项检查：两包各含 1,342 个 ZIP 条目；解压内容 SHA-256、原始压缩字节、CRC、压缩大小均一致，差异 0。包含 39 个 DEX 和 13 个 ARM64 .so，Manifest 相同。签名包新增 2,030 字节 APK v2 签名块，ZIP 中央目录相应顺移，未改变应用文件。测试设备的本地 `apksigner` 校验 v2 和原证书指纹均通过。

源码 ZIP 的 `SOURCE-FILES.sha256` 列出 1,819 个常规源码文件，逐项校验全部匹配。五份补丁及固定上游提交与 `source/SOURCES.json` 对应。

**证据边界**：APK 字节对应关系经过独立二进制比对；源码来源依赖既有构建环境产物及测试记录，不等于独立复现了一次确定性重建。设备上的应用行为与 Phone Use 的独立 UI 运行记录不由二进制检查自动证明。

[构建和回归报告](TEST-3.3.1.md) · [测试设备验收摘要](ACCEPTANCE-3.3.1.md)

## 提交 SHA 溯源映射（元数据规范化后）

仓库公开前对提交头元数据进行了规范化（未改变任何提交的文件树、代码内容、构建产物与标签对应关系）。若历史构建报告或 Release 说明中引用了原记录 SHA，可按以下映射表核对当前仓库提交：

| 原记录提交 SHA | 当前仓库提交 SHA | 说明 |
|---|---|---|
| `e9b9148e2c8fe0e7748a273355f603091823d69f` | `f00078abb40b64f66a4a8c1e18a2560952a4fd0c` | Initial commit |
| `2e0ccaedeadfd311aa26529df73e6e96a8f292b4` | `a70470e51f4a90f11affb8f394ba6db8b87ecd6d` | 3.1.1 归档提交 |
| `5c1750111d2cd9251fc1854930779b9c3cec4b12` | `f5d07db90cbbeb7a0b07e8dec3d17d449092c677` | 3.2.0 归档提交（`v3.2.0-floatingfix.1`） |
| `18e59fbbe31690c5db82b889498b940aa02eaead` | `42facc12466eaf911bd62ba871d7f65f61fa439b` | 3.3.1 候选移植提交 |
| `a5db7f27877870a0b14593df17dc01a4e58f321a` | `b04d33901e7b91fef4921acbf6340fc00b505c59` | 3.3.1 构建与回归记录提交 |
| `858bf3a7ad7ac1fcc3ed2f7bd3ab5bc40b2076d8` | `c5495d6472222d0bf11146d2011b4bccbbd376b3` | 3.3.1 签名溯源提交（`v3.3.1-floatingfix.1`） |
| `1e9012a1d30610528c1616b62e070bad079beb2a` | `648b3c43d0c3d99077325ddbcb6742a11c0bf42d` | 3.3.1 发布记录提交 |
