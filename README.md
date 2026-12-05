# RikkaHub FloatingFix 3.3.1

面向 OnePlus 8T（KB2000 / HydrogenOS 11 / Android 11 / ARM64）悬浮窗首次定位兼容性修复的非官方维护版本。**main 维护 3.3.1 / versionCode 199**，采用 GitHub Debug 包名 `me.rerere.rikkahub.debug`，交付 ABI 为 `arm64-v8a`。旧版 **3.2.0 / 197** Release 和回退资料继续保留。

- **上游**：[RikkaHub 3.3.1](https://github.com/rikkahub/rikkahub/releases/tag/3.3.1) 与 [FloatingX 3.0.0](https://github.com/Petterpx/FloatingX/tree/3.0.0)，由 [SOURCES.json](source/SOURCES.json) 固定提交。
- **修复**：沿用 FloatingX 首次显示布局定位最小补丁；[五份补丁](patches/) 与 [准备脚本](scripts/prepare-source.sh) 可复建对应源码。
- **验证**：[291 项自动化测试](docs/TEST-3.3.1.md)、[APK 签名前后溯源](docs/APK-PROVENANCE-3.3.1.md) 与 [测试设备验收摘要](docs/ACCEPTANCE-3.3.1.md)。
- **签名成品**：`RikkaHub-3.3.1-FloatingFix-arm64-debug-SIGNED-v2.apk`，SHA-256 `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b`，原证书 SHA-256 `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`。
- **升级及回退**：[OnePlus 8T 升级与回退指南](docs/ONEPLUS8T-3.3.1.md)。请先做好应用数据备份；由于数据库迁移（schema 32→34），不能假定旧版 APK 可直接无损降级。
- **发布资料**：[Release 说明草案](docs/RELEASE-3.3.1.md)、[交付清单](source/ARTIFACTS.json)、[SHA256SUMS](deliverables/SHA256SUMS)。

**发布状态**：3.3.1 / 199 已正式发布，APK、对应源码归档与校验文件见 [v3.3.1-floatingfix.1 Release](https://github.com/dbswat/RikkaHub-FloatingFix/releases/tag/v3.3.1-floatingfix.1)；[3.2.0 已发布回退版本](https://github.com/dbswat/RikkaHub-FloatingFix/releases/tag/v3.2.0-floatingfix.1) 继续保留。

**安全边界说明**：交付 APK 为 `github` 渠道 Debug 构建（`android:debuggable=true`、`allowBackup=true`、`usesCleartextTraffic=true` 且网络配置信任系统与用户证书），主要面向 Android 11 悬浮窗兼容性修复验证，不应视为经过全面安全加固的生产版本。

RikkaHub 采用 AGPL-3.0，FloatingX 采用 MIT。向其他人分发 APK 时，应按对应许可证提供相应源码和版权信息。签名私钥、OAuth、API Key 等敏感凭据不进入仓库或发布附件。
