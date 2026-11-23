# RikkaHub FloatingFix 3.3.1

面向一加 8T（KB2000 / 氢 OS 11 / Android 11 / ARM64）的非官方私人维护版本。**main 维护 3.3.1 / versionCode 199**，GitHub Debug 包名为 `me.rerere.rikkahub.debug`，交付 ABI 为 `arm64-v8a`。旧版 **3.2.0 / 197** Release 和回退资料继续保留。

- **上游**：[RikkaHub 3.3.1](https://github.com/rikkahub/rikkahub/releases/tag/3.3.1) 与 [FloatingX 3.0.0](https://github.com/Petterpx/FloatingX/tree/3.0.0)，由 [SOURCES.json](source/SOURCES.json) 固定提交。
- **修复**：沿用 FloatingX 首次显示布局定位最小补丁；[五份补丁](patches/) 与 [准备脚本](scripts/prepare-source.sh) 可复建对应源码。
- **验证**：[291 项自动化测试](docs/TEST-3.3.1.md)、[APK 签名前后溯源](docs/APK-PROVENANCE-3.3.1.md) 与 [设备 A 验收摘要](docs/ACCEPTANCE-3.3.1.md)。
- **签名成品**：`RikkaHub-3.3.1-FloatingFix-arm64-debug-SIGNED-v2.apk`，SHA-256 `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b`，原证书 SHA-256 `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`。
- **升级及回退**：[设备 A 指南](docs/ONEPLUS8T-3.3.1.md)。由于数据库迁移，不能假定旧版 APK 可直接无损降级。
- **发布资料**：[Release 说明草案](docs/RELEASE-3.3.1.md)、[交付清单](source/ARTIFACTS.json)、[SHA256SUMS](deliverables/SHA256SUMS)。

**发布状态**：主分支源码已准备升级；正式 `v3.3.1-floatingfix.1` Release 需要创建并上传、回读核对附件后才视为已发布。请勿将源码合并等同于二进制 Release 发布。[3.2.0 已发布回退版本](https://github.com/dbswat/RikkaHub-FloatingFix/releases/tag/v3.2.0-floatingfix.1) 不删除。

RikkaHub 采用 AGPL-3.0，FloatingX 采用 MIT。向其他人分发 APK 时，应按对应许可证提供相应源码和版权信息；私人仓库不会自动免除该要求。签名私钥、OAuth、API Key 等不进入仓库或发布附件。
