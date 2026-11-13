# 3.2.0 / 197 构建报告归档说明

以下为已交付构建的原始报告正文。本次归档仅重新核对既有 APK、哈希、签名和源码，不重新开发、编译或重跑其 289 项历史测试。原报告的“实机待验证”“未发布”是构建当时状态；本次用户确认与当前发布状态分别以 TEST-REPORT.md、ARCHIVE-STATUS.md 为准。Release 中应保留原始 Build-and-Test-Report.md 的字节和 SHA-256。

---

# RikkaHub 3.2.0 FloatingFix 构建与验证报告

日期：2026-11-13（北京时间）。本轮实际重新编译并使用原证书签名；不是旧 APK 改版本号。

## 成品与升级条件

| 项目 | 本轮实际结果 |
|---|---|
| APK | RikkaHub-3.2.0-FloatingFix-arm64-debug.apk |
| 大小 | 60,504,445 字节 |
| SHA-256 | `c9644972dac92d951c23fed04f80bb97c886c5774e817d1b5f0e1974abf90637` |
| 包名 | me.rerere.rikkahub.debug |
| 版本 | 3.2.0 / 197，旧版 3.1.1 / 194 |
| Android | minSdk 26 / targetSdk 37 / compileSdk 37.2 |
| 原生库 | 仅 arm64-v8a，13 个 .so |
| 签名 | APK v2 有效，单一原签名者 |
| 证书 SHA-256 | `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6` |
| 升级条件 | 同包名、同原证书、递增 versionCode：PASS |
| 一加 8T 覆盖升级及旧数据 | REAL_DEVICE_PENDING |

证书值来自私有维护仓库；先验证原密钥身份，再独立对最终 APK 执行 apksigner。没有生成替代密钥。Room 数据库声明在官方 3.1.1 与 3.2.0 中均为 schema 32，相关工厂与迁移未被本补丁修改；这属于源码证据，不等同于用户数据实测。

## 固定源码与变更

- RikkaHub 官方 tag 3.2.0：`e033a47d395fe57d16db2144069c3abdb7117547`。
- FloatingX 官方 tag 3.0.0：`e4abf8cb6fd5a54cbacb1926a5cf827a68a00623`。
- 隔离工作目录和本地分支；未推送远端、创建 PR 或发布 Release。
- 保留原 FloatingFix 5 行生产修复，构建集成沿用隔离 Maven、原 Debug 签名、独立应用名/快捷方式和 Firebase 离线配置。默认 versionCode 改为 197，versionName 保留官方 3.2.0。
- Phone Use、ChatFloatingWindows、后台生成、模型配置与数据业务代码保持官方 3.2.0 原样。新增两个 Phone Use 异常恢复单测与独立的无障碍运行测试（仅编译，NOT_RUN），没有加入新的运行依赖。

详细路径与兼容性评审见 Compatibility-Review.md；补丁与对应源码一并提供。

## 实际构建

JDK Temurin 21.0.13+9；FloatingX Gradle 8.14.3 / AGP 8.13.2 / Kotlin 2.2.21；RikkaHub Gradle 9.6.0 / AGP 9.4.0 / Kotlin 2.4.21；Node 24.22.1 / pnpm 11.25.0。SDK 36、37.0、37.2，Build Tools 35/37，NDK 28.2.13676358，CMake 3.22.1。未降低上游 compileSdk 或更换主要依赖。

| 构建 | 实际结果 |
|---|---|
| pnpm frozen-lockfile / 前端构建 | PASS |
| FloatingX 五模块构建并写入本地 Maven | PASS，5m32s，165 个任务全部执行 |
| assembleGithubDebug | PASS，8m8s，293 个任务，289 executed / 4 up-to-date |
| 实际 FloatingX 依赖审计 | PASS，18s，四个模块均 FLOATINGFIX_VERIFIED |

本轮处理了：预装 Java 缺编译器、临时代理地址失效、JDK 代理证书信任、并行 Gradle 缓存锁。补齐完整 JDK、沿用运行环境代理与可信 CA、改为顺序构建后通过。没有禁用 TLS 验证。构建日志存在上游弃用警告，测试编译还提示一个无效的实验 API opt-in 标记，均未导致编译或测试失败。

## 可执行验收结果

| 项目 | 状态与证据 |
|---|---|
| 固定提交、版本配置、补丁/语法检查 | PASS，source-checks.json / git diff --check / bash -n |
| 最终 APK ZIP CRC、aapt、zipalign | PASS |
| 最终包名、版本、minSdk、ARM64 库 | PASS |
| 最终 APK 签名有效且原证书一致 | PASS，signature.txt |
| 最终 APK 修复 DEX | PASS，classes37.dex 的 setContentVisible 含 positioned 条件和 applyLayout 调用 |
| 实际解析 AAR 与本地构建产物哈希一致 | PASS，app/core/system/compose 四模块 |
| 修改版 system AAR 字节码 | PASS，javap 中有首次定位条件与调用 |
| Phone Use 服务、BIND_ACCESSIBILITY_SERVICE 权限 | PASS，最终 Manifest |
| Phone Use 窗口读取/手势/截图声明 | PASS，最终 APK 中 XML 的三项能力均为 true |
| 完整 RikkaHub 全量单测 / lint | NOT_RUN；本轮执行下列定向测试 |
| 一加 8T 氢 OS 11 的实际悬浮窗/跨应用 AI 操作 | REAL_DEVICE_PENDING |

system AAR SHA-256：`07737f18db7b08c6f9e28442302a04ddca5f9232a64f320490fd4155b25f035f`。exclusiveContent 阻止回退到官方未修补 AAR；依赖审计和最终 DEX 两项独立核验均通过。

## 本轮测试

| 测试组 | 测试数 | 失败 / 错误 / 跳过 |
|---|---:|---|
| FloatingX core | 142 | 0 / 0 / 0 |
| FloatingX system | 63 | 0 / 0 / 0 |
| FloatingX compose | 25 | 0 / 0 / 0 |
| FloatingX app | 32 | 0 / 0 / 0 |
| PhoneUseToolTest | 15 | 0 / 0 / 0 |
| ChatFloatingTrackerTest | 8 | 0 / 0 / 0 |
| FloatingChatUiStateTest | 4 | 0 / 0 / 0 |
| 合计 | **289** | **0 / 0 / 0** |

FloatingX JVM/Robolectric 运行 2m53s；RikkaHub 定向测试运行 1m1s。包含 API30 首次未测量显示/最终定位/hide-show 回归；Phone Use 测试涵盖读取、点击坐标、滑动、输入、开应用、权限与自身应用限制、操作期间 acting，以及新增截图成功/失败和长按失败后的 acting 恢复。

Phone Use 单测使用 FakeController，不是真实跨应用操作；Robolectric 不是 Android 模拟器或一加真机。界面渲染、WMS 避让、触摸恢复、停止手势链及模型端工具调用仍需运行时验收。没有使用用户 API Key 或真实聊天数据库。

## Android 11 运行时

本轮尝试了无 KVM 的 API30 / Google APIs / x86_64 软件模拟器，使用独立测试 AVD，不涉及用户手机或旧版数据。

| 运行项目 | 实际结果 |
|---|---|
| Android 11 系统启动 | 一次观察到 boot completed（241222ms）和 sys.boot_completed=1；另一次重试在40次轮询后仍未就绪 |
| x86_64 测试 APK 安装 | FAIL_ENVIRONMENT：首次安装返回 `Failure calling service package: Broken pipe (32)`；未获得成功安装结果 |
| 应用启动、气泡 UI、触摸避让及恢复 | NOT_RUN，安装未成功 |
| Phone Use 真正读取/手势/文本/截图 | NOT_RUN；运行测试 APK 已编译通过（58s，309任务），未执行成功 |
| ARM64 最终 APK 的 Android 11 实际安装 | NOT_RUN；已完成最终 APK 的静态兼容性与原签名核验 |
| 旧 194 → 新 197 的实际覆盖与用户数据 | REAL_DEVICE_PENDING |

没有把模拟器启动、服务声明或 JVM FakeController 测试冒充实际手机操作通过。PhoneUseRuntimeSmokeTest 源码随包提供，用于无私人数据的 API30 测试环境，直接调用真实控制器；它不配置模型、不测试完整 AI 任务链，也不替代真实气泡遮挡与停止操作验收。模拟器及环境问题没有通过换包名、换密钥、卸载用户旧版或清除用户数据解决。

## 材料可访问性与安全

任务书与两份原签名材料已从指定文件获取；已读取私有仓库所列文档、补丁、脚本、指纹及旧 Release 元数据。旧 Release APK 直链在本地未认证下载返回 404，连接器不提供 Release 二进制下载；Library 未找到旧 APK。因此未将旧 APK 的历史结果算成本轮安装/升级测试。

原签名 ZIP、密码文件和提取的密钥仅在受限本地目录用于签名，未纳入源码、构建日志或交付附件。一次扩展文件检索意外在当前会话工具结果中返回了密码片段；这不应发生，已停止该检索路径。该片段未写入源码、构建日志、交付附件或 GitHub；没有修改原私钥或证书。当前没有公开发布或第三方获取签名材料的证据。若需进一步收紧密码访问，可另行重设同一密钥库的保护密码，不必更换私钥或证书。未访问用户手机、正式包、模型凭据或聊天数据。交付前对产物进行私钥/密码排除检查。没有修改公共仓库或私有 main，没有发布 GitHub Release。
