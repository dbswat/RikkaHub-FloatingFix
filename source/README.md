# 对应源码索引

SOURCES.json 固定官方 RikkaHub 3.2.0 与 FloatingX 3.0.0 提交，ARTIFACTS.json 固定上一轮交付产物的哈希。scripts/prepare-source.sh 与 patches/ 可还原修改源码。

完整源码归档 RikkaHub-3.2.0-FloatingFix-Corresponding-Source.zip（55,530,733字节，SHA-256 `522e54da5150e0235aa524382e5e57b0079583e2642111404bd383e888eee115`）包含 sources/rikkahub、sources/FloatingX、修改版 Maven 产物、构建/验收脚本与测试证据。归档未重新打包，保持已交付字节。

Phone Use 对应源码包括 app/src/github/AndroidManifest.xml、app/src/github/res/xml/phone_use_accessibility.xml、app/src/github/java/me/rerere/rikkahub/phoneuse/PhoneUseAccessibilityService.kt 和 GestureIndicator.kt、app/src/main/java/me/rerere/rikkahub/phoneuse/PhoneController.kt、data/ai/tools/local/PhoneUseTool.kt、ui/floating/ChatFloatingWindows.kt 及相关测试。未用旧版源码覆盖这些实现。

GitHub Release 附件当前尚待上传，不把文件索引或哈希视为附件已经存在的证明。详见 docs/ARCHIVE-STATUS.md。
