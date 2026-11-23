# RikkaHub FloatingFix 3.3.1 (199)

**非官方 FloatingFix 私人维护版**。面向 OnePlus 8T / HydrogenOS 11 / Android 11 / ARM64；基于 RikkaHub 3.3.1 和 FloatingX 3.0.0。

## 主要变化

- 合并上游 RikkaHub 3.3.1 功能与修复，保持 GitHub Debug 身份 `me.rerere.rikkahub.debug`。
- 保留 FloatingX 首次显示时的定位和布局修复，最小改动其窗口容器。
- 保留 Phone Use、悬浮气泡、后台生成、聊天数据迁移等上游实现。
- 通过 291 项自动化测试；设备 A 原证书签名、v2 验签和 Termux MCP 工具调用通过；用户确认真实设备升级验收全部通过。

## 正式附件（务必上传并回读校验）

| 附件 | 字节 | SHA-256 |
|---|---:|---|
| `RikkaHub-3.3.1-FloatingFix-arm64-debug-SIGNED-v2.apk` | 60,757,693 | `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b` |
| `RikkaHub-3.3.1-FloatingFix-Corresponding-Source.zip` | 54,102,341 | `73aa0d48c82cb2683066b58f48a8297eb7e8741bd7cc42f3d74d85d93d94e81f` |
| `RikkaHub-3.3.1-FloatingFix-Build-and-Test-Report.md` | 6,296 | `34a141fc7d21cd97ce63abc91ecf4de887efeed5427784118088282a056f3d63` |

还应上传根据 `deliverables/SHA256SUMS` 制作的校验清单，必要时附上签名溯源报告和验收摘要。不应把 `UNSIGNED.apk` 当作正式可安装附件。

## 覆盖安装与回退

使用原证书签名的 APK 覆盖安装旧 `me.rerere.rikkahub.debug`，不要卸载旧版或清除数据。3.3.1 包含数据库 32→34 迁移；**不能承诺直接安装 3.2.0 APK 可无损回退**。升级前保管可读取的私密备份。旧 `v3.2.0-floatingfix.1` Release 原样保留。

## 许可证与来源

RikkaHub AGPL-3.0、FloatingX MIT。对应源码、原版权与补丁由源码归档及仓库保留。非 RikkaHub 官方认证或背书，不附带任何私钥或个人凭据。

发布完成后的最终检查：Release 不是 draft/prerelease；标签正确指向 main 的 3.3.1 提交；附件实际大小和 GitHub 返回的 SHA-256 与本页一致；再将 `source/ARTIFACTS.json` 的状态更新为 `PUBLISHED_VERIFIED`。
