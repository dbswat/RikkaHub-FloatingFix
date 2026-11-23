# 归档与发布状态（2026-11-23）

- **当前主分支目标**：FloatingFix **3.3.1 / 199**，基于上游 RikkaHub 3.3.1 与 FloatingX 3.0.0。
- **签名交付物**：`RikkaHub-3.3.1-FloatingFix-arm64-debug-SIGNED-v2.apk`；SHA-256 `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b`；原证书 SHA-256 `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`；文件大小 60,757,693 字节。原始未签名构建产物用于溯源，不作为最终分发 APK。
- **验收**：291 项测试通过的 Work 构建记录；原证书 APK v2 验签与 Termux MCP 实测；用户确认后续设备 A 验收通过（`USER_REPORTED_PASS`，不冒充独立 UI 工具日志）。
- **正式 Release**：`v3.3.1-floatingfix.1` 的创建、二进制附件上传及 GitHub 端 SHA-256 回读仍待执行；在完成之前保持 `PENDING_RELEASE_CREATION_AND_ASSET_UPLOAD`，不得声称发布完成。
- **旧版保留**：`v3.2.0-floatingfix.1` 已发布，标签、提交、APK 及对应源码附件均保留，不删除或覆盖。
- **回退限制**：3.3.1 数据库 schema 32→34 迁移后，低版本 APK 不能保证无损回退。应先验证备份可恢复，不卸载或清数据。
