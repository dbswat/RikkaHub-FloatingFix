# 3.2.0 / 197 验证记录

## 已交付构建的自动验证

289 项 JVM/Robolectric 测试：FloatingX core 142、system 63、compose 25、app 32；PhoneUseTool 15、ChatFloatingTracker 8、FloatingChatUiState 4；失败/错误/跳过均为 0。历史 XML 与日志在 Corresponding Source 的 evidence/ 中，归档本轮没有冒充重跑结果。

最终 APK 包名、3.2.0/197、minSdk 26、arm64-v8a、ZIP、zipalign、APK v2 签名、原证书、实际 FloatingX 依赖及 classes37.dex 首次定位代码已验证。归档本轮对下载的相同 APK 重新执行静态验收通过，APK SHA-256 未变化。

## 用户实机反馈

2026-11-13，用户在本次归档授权中明确确认：已经开发完成的 RikkaHub 3.2.0 FloatingFix 已通过用户实机验证。测试设备：OnePlus 8T / HydrogenOS 11 / Android 11。记录为 **USER_REPORTED_PASS**，非归档过程独立设备复测。未收到逐项 Phone Use 动作的新明细，不能扩写为所有动作、其他设备或长期稳定性全部通过。

## 限制

原构建模拟器安装因环境错误未通过，后续真实操作为 NOT_RUN；新增 PhoneUseRuntimeSmokeTest 仅编译通过，不能写为运行通过。Phone Use JVM 使用 FakeController。未重新安装到用户设备，未读取用户对话、模型密钥或 MCP 凭据。实机回归清单见 ONEPLUS8T-TEST-GUIDE.md。
