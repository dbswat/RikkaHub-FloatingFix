# FloatingFix 3.3.1 / 199 — 测试设备最终验收记录

记录时间：2026-11-23。目标设备 OnePlus 8T（KB2000），HydrogenOS 11 / Android 11 / API 30 / arm64-v8a。

## 本轮本地 MCP 工具实测记录

- 经 RikkaHub 连接本地 AI 服务端点调用本地只读 MCP 工具，成功返回 Android 11 / API 30 / KB2000 / arm64-v8a / aarch64 系统信息，且模型在工具返回后正常续答。
- APK `RikkaHub-3.3.1-FloatingFix-arm64-debug-SIGNED-v2.apk` 在测试设备本地下载目录核验通过，字节数 60,757,693，SHA-256 `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b`；`apksigner` v2 验签通过，证书 SHA-256 `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`。
- `pm path`、`dumpsys package` 查询返回 exit 1 且无内容，故该轮本地工具证据**没有独立读取当前安装包的版本**。
- `ss -ltn` 因 netlink 权限失败；本地测试所需的 AI 服务与 MCP 工具链回环连接成功，部分无关本地测试端口连接被拒绝（未改写为通过，也不能直接归因于 RikkaHub）。

## 用户反馈与证据等级

- 用户已明确确认：3.3.1 已覆盖安装、悬浮窗工作正常、历史数据正常；随后于 2026-11-23 确认**验收已经全部通过**。
- 以上用户反馈记录为 `USER_REPORTED_PASS`；该轮本地工具报告里界面和 Phone Use 测项为 SKIP，未补充可独立审计的 Phone Use 实机操作工具日志。用户最终确认与该轮工具可见范围并存，不应互相冒充。
- 291 项 JVM / Robolectric 是云端构建的自动化测试，不是 291 项真机操作。
- 无关本地服务端口连接故障尚未归因，不能在没有 RikkaHub 回归证据时将其作为 FloatingFix 的发布阻碍。

## 结论与遗留发布动作

依据既有构建记录、签名与溯源校验、本地 MCP 工具实际调用，以及用户对实机验收的确认，3.3.1 已完成源码主分支更新、`v3.3.1-floatingfix.1` Release 创建、签名 APK 与对应源码上传及 SHA-256 回读核验，发布状态为 `PUBLISHED_VERIFIED`。

[完整构建记录](TEST-3.3.1.md) · [测试设备回退指南](ONEPLUS8T-3.3.1.md)
