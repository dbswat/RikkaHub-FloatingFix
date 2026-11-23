# RikkaHub FloatingFix 3.3.1 候选版

这是面向一加 8T（KB2000、氢 OS 11、Android 11）的私有候选分支。版本为 3.3.1 / 199，渠道为 GitHub Debug，包名为 `me.rerere.rikkahub.debug`，交付 ABI 为 `arm64-v8a`。3.2.0 / 197 是已发布的实机基线。

候选基于 [RikkaHub 3.3.1](https://github.com/rikkahub/rikkahub/releases/tag/3.3.1) 与 [FloatingX 3.0.0](https://github.com/Petterpx/FloatingX/tree/3.0.0)。[固定提交](source/SOURCES.json) 与 [五份补丁](patches/) 可用 `bash scripts/prepare-source.sh` 复现。FloatingX 首次显示定位修复沿用原实现，Phone Use、气泡亮屏和数据库迁移均来自上游 3.3.1。

- [构建与签名](docs/BUILD-3.3.1.md)
- [构建与回归报告](docs/TEST-3.3.1.md)
- [设备 A 验收与回退](docs/ONEPLUS8T-3.3.1.md)
- [3.2.0 Release 与回退附件](https://github.com/dbswat/RikkaHub-FloatingFix/releases)

发布需通过原签名核验、Android 11 验收和 3.2.0 数据迁移验收。RikkaHub 采用 AGPL-3.0，FloatingX 采用 MIT。复建取用两份上游仓库的许可证。
