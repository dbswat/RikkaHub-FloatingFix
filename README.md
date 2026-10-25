# RikkaHub FloatingFix

非官方修改版，Private 维护仓库，无官方认证或背书。

基于 RikkaHub 3.1.1 / FloatingX 3.0.0，方案 B 在首次显示路径补充初始定位调用，处理后台悬浮窗已注册但不显示的问题。

- tag: v3.1.1-floatingfix.1（Pre-release）
- versionName: 3.1.1；versionCode: 194；applicationId: me.rerere.rikkahub.debug
- minSdk: 26；架构: arm64-v8a；文件大小: 59,418,158 字节
- APK SHA256: `f51d47092f56f85ed55e29e18fcacc8d40d0bdb3b75c0b65f91ded158eaa298d`
- 签名: APK v2 有效；证书 SHA256: `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`

已在一加 8T / 氢 OS 11 / Android 11 真机验证后台气泡显示、聊天面板展开及 AI 流式内容显示。此结果由用户于 2026-10-25 报告，并非本轮独立设备复验。ONEPLUS_ANDROID11_CORE_FUNCTION_TEST=PASSED。

历史记录：真实构建、依赖及 DEX 验收通过，262 项回归测试通过；本轮未重新构建、重跑测试或连接设备。长期稳定性、其他设备、旋转、TTS 并存及省电冻结场景尚未全面验证。

## 源码和重建

对应 tag 内包含 source/SOURCES.json 固定 commit、全部 patches/、构建/验收脚本及构建说明。运行 scripts/prepare-source.sh 获取固定源码、官方子模块并应用全部补丁，再按 docs/BUILD-REPORT.md 准备环境与外部签名，执行 scripts/build-debug.sh。这是源码获取配置，不是自动升级工具。

Release 同时提供重新整理的 Corresponding-Source.zip，含对应修改源码与完整脚本，不含旧 Git 历史、日志、SDK、缓存、keystore 或密码。APK 接收者应同时获得源码与许可证；私有可见性不免除相应义务。

## 安装和升级

测试版与正式包独立；不应要求卸载正式版。出现包名或签名冲突先停止检查。模型与设置需独立配置。Debug 不能保证自动更新；后续使用相同包名、原签名私钥和更高 versionCode 才具备覆盖升级条件。私钥与密码须在 GitHub 外私密备份；本仓库仅记录公开指纹与 alias rikkahub-floatingfix。

详见 docs/UPDATE-GUIDE.md、TEST-REPORT.md、SECURITY.md。源码许可证：RikkaHub AGPL-3.0；FloatingX MIT，保留上游署名。
