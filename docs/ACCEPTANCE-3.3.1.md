# FloatingFix 3.3.1 / 199 — 设备 A 最终验收记录

记录时间：2026-11-23。目标设备 OnePlus 8T（KB2000），HydrogenOS 11 / Android 11 / API 30 / arm64-v8a。

## 本轮真实 Termux MCP 返回

- 经 RikkaHub 使用 CPA 模型调用 `mcp__Termux__termux_run`，返回 Android 11 / API 30 / KB2000 / arm64-v8a / aarch64，且模型工具返回后续答 `MCP_TOOL_RETURN_RECEIVED`。
- APK `RikkaHub-3.3.1-FloatingFix-arm64-debug-SIGNED-v2.apk` 在设备 A 的 Download 顶层查获，字节数 60,757,693，SHA-256 `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b`；`apksigner` v2 验签通过，证书 SHA-256 `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`。
- `pm path`、`dumpsys package` 查询返回 exit 1 且无内容，故这次 Termux 证据**没有独立读取当前安装包的版本**。
- `ss -ltn` 因 netlink 权限失败；127.0.0.1:8317/18765/8080 TCP 连接成功；3080/18899/8326 连接被拒绝。不能直接将故障判给 RikkaHub 或 dsh。

## 用户反馈与证据等级

- 用户已明确确认：3.3.1 已覆盖安装、悬浮窗工作正常、历史数据正常；随后于 2026-11-23 确认**验收已经全部通过**。
- 以上用户反馈记录为 `USER_REPORTED_PASS`；本次可见的 Termux 报告里界面和 Phone Use 测项是 SKIP，未补充可独立审计的 Phone Use 计算器工具日志。用户最终确认与该轮工具可见范围并存，不应互相冒充。
- 291 项 JVM / Robolectric 是云端构建的自动化测试，不是 291 项真机操作。
- OFM/Qoder 相关端口故障尚未归因，不能在没有 RikkaHub 回归证据时把它作为 FloatFix 的发布阻碍。

## 结论与遗留发布动作

依据 Work 构建记录、签名与溯源校验、Termux MCP 实际工具调用，以及用户对最终实机验收的确认，3.3.1 **具备进入源码主分支更新及 Release 发布流程的条件**。但只有新建 `v3.3.1-floatingfix.1` Release、上传签名 APK/对应源码/校验资料并回读核验之后，才能标记正式发布成功。

[完整构建记录](TEST-3.3.1.md) · [设备 A 回退指南](ONEPLUS8T-3.3.1.md)
