## 版本
基于 RikkaHub 3.1.1 / FloatingX 3.0.0；非官方 Android 11 / arm64-v8a Debug 构建。包名 me.rerere.rikkahub.debug，versionName 3.1.1，versionCode 194，minSdk 26。

## 修复
在首次 show 且尚未定位时补充 applyLayout，处理后台生成时浮窗已注册但 GONE/0×0 的首次布局循环依赖，保留气泡、聊天面板及后台生成。

## 真机核心验证
用户于2026-10-25确认：一加8T / 氢OS11 / Android11，气泡正常出现、面板正常展开、AI流式内容正常显示、基本交互正常。ONEPLUS_ANDROID11_CORE_FUNCTION_TEST=PASSED（用户报告）。历史262项测试通过，本轮未重跑、未重建。

## 限制和安装
非官方预发布；独立配置模型及设置。长期稳定性、其他设备、旋转、TTS并存、后台冻结和动画边缘未全面验证。Debug不能保证自动更新。无需卸载正式版；出现包名或签名冲突应停止。后续覆盖升级需同包名、原签名及更高versionCode。

## 文件验证及源码
APK：RikkaHub-3.1.1-FloatingFix-arm64-debug.apk；大小59,418,158字节；APK v2签名有效（历史验收），本轮重新计算SHA256一致：
`f51d47092f56f85ed55e29e18fcacc8d40d0bdb3b75c0b65f91ded158eaa298d`

证书SHA256：`7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`。

同tag提供固定源码引用、完整补丁和脚本；Corresponding-Source.zip提供修改源码、许可证和构建说明。私钥/密码未上传。RikkaHub AGPL-3.0；FloatingX MIT。
