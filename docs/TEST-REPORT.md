# 验证记录

2026-10-25，用户报告一加 8T / HydrogenOS 11 / Android 11 / arm64 / 未 Root，修复版成功安装运行，后台气泡可见，可展开聊天面板，面板显示 AI 持续生成内容，基本交互正常。

ONEPLUS_ANDROID11_CORE_FUNCTION_TEST=PASSED（用户报告）。本轮未独立连接设备，未新增 WMS 字段取证。

此前构建报告及保存的 test-summary.json 记载：core 142、system 63、compose 25、app 32，共262测试，0失败/错误/跳过。本轮仅检查已有报告，未重跑测试。

长期稳定性、旋转尺寸、所有 TTS/聊天并存、其他厂商、长时间冻结/省电及触摸动画边缘场景未全面验证。不得标为全平台稳定版。
