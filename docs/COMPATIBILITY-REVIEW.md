# 3.2.0 / FloatingX 兼容性审查

本文件记录源码层面结论；运行结果另见构建验证报告。

- 已从官方 tag 获取 RikkaHub `e033a47d395fe57d16db2144069c3abdb7117547` 与 FloatingX `e4abf8cb6fd5a54cbacb1926a5cf827a68a00623`，不是旧版改版本号。
- 新版 common 仍直接依赖 FloatingX app/compose/system 3.0.0，core 为传递依赖。应用通过 `exclusiveContent` 将 `io.github.petterpx` 限定为本地 patched-maven，缺失修补依赖应导致解析失败，而非回退官方包。实际 AAR 与最终 DEX 必须另外验收。
- 逐读 FxWindowContainer 的初始化、setContentVisible、applyLayout、内容尺寸回调、触摸标志和 WMS 附加路径：原始窗口初始 GONE；首次显示未定位时仍 GONE，可能不能测量。保留已验证的 5 行定位引导。applyLayout 先设置 positioned，再在已附加时更新 WMS，不回调 setContentVisible，无直接递归。后续尺寸回调继续计算最终锚点。
- hide 保持内容 INVISIBLE、根窗口 GONE；已定位后的 show 不重走首次引导。补丁不改 alpha 或 FLAG_NOT_TOUCHABLE。
- 对比官方 3.1.1 与 3.2.0 的 ChatFloatingWindows：3.2.0 新增 PhoneUseManager 订阅及 yieldScreen，在手势和截图期间收起面板、窗口 alpha=0、setWindowTouchable(false)，结束恢复。源码移植未覆盖此文件，也未替换新版 Inbox/后台生成逻辑。
- PhoneUseTool 的 hidingOverlays 先 setActing(true)，等待让屏，再执行动作，finally 恢复 false。新增截图成功/异常与长按异常的定向单测，验证状态恢复；它们不等同于 WMS 或真机测试。
- GitHub flavor 声明 PhoneUseAccessibilityService，使用 BIND_ACCESSIBILITY_SERVICE；XML 声明读取窗口、手势、截图能力。主代码用 GitHub 渠道与 API>=30 判定支持。Android 11 使用 AccessibilityService.takeScreenshot；不需要重新实现手机自动化框架。
- 服务实现读取目标窗口控件、派发手势、ACTION_SET_TEXT 输入、启动第三方应用，并排除自身窗口。工具层要求后台悬浮窗可用，以便观察和停止任务；面板停止回调继续调用 ChatService.stopGeneration。
- 包名继续使用 Debug 后缀；离线 Firebase 标识与收集关闭配置仅加入 Debug；静态快捷方式 targetPackage 使用 Debug 包。业务模型、对话数据库和迁移未修改。上游自身数据库迁移仍需从旧版升级后实测。

仍需运行时确认：首帧位置/闪烁、手势期间窗口避让与恢复、快速收起/展开竞态、截图系统拒绝、后台限制以及长时间稳定性。保留上游实现不意味着这些场景自动通过。
