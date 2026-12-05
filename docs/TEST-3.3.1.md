# RikkaHub FloatingFix 3.3.1 构建与回归报告

核验日期 2026-11-23（北京时间）。目标版本为 3.3.1 / 199（GitHub Debug、ARM64、Android 11）。测试设备的官方 3.3.1 悬浮窗故障复现与 3.2.0 修复有效均来自用户实测。

## 源码与基线

| 对象 | 固定版本与来源 |
|---|---|
| 3.2.0 维护基线（原记录 SHA，映射见 [APK 溯源](APK-PROVENANCE-3.3.1.md)） | `5c1750111d2cd9251fc1854930779b9c3cec4b12` |
| RikkaHub 3.2.0 | `e033a47d395fe57d16db2144069c3abdb7117547` |
| RikkaHub 3.3.1 | `2435dbdf4690fe26d424b8d1ab778bcde9c6cd75` |
| FloatingX 3.0.0 | `e4abf8cb6fd5a54cbacb1926a5cf827a68a00623` |
| 已发布 3.2.0 APK SHA-256 | `c9644972dac92d951c23fed04f80bb97c886c5774e817d1b5f0e1974abf90637` |
| 既有证书 SHA-256 | `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6` |

实时 GitHub Release 返回 3.2.0 已正式发布。十个上传附件的服务端 SHA-256 和大小全部匹配基线清单。已对仓库内对应的 `APK-Info.json` 和 `SHA256SUMS` 实际重算哈希。大型旧 APK 与源码 ZIP 采用服务端摘要核对。当前 Release 列表仅显示 3.2.0，旧 3.1.1 标签按历史名称查找返回无匹配提交，仍能读取 3.1.1 归档提交（原记录 SHA `2e0ccaedeadfd311aa26529df73e6e96a8f292b4`，当前仓库映射见 [APK 溯源](APK-PROVENANCE-3.3.1.md)）。3.2.0 的 289 项自动化回归为历史记录。

## 上游差异与补丁

官方比较返回 35 个提交、125 个变化文件。应用与库各按标签解析到上表完整 SHA。在全新目录执行五份补丁重放，通过逐份 `git apply --check`、应用到暂存区及两套源码的 `git diff --cached --check`。

| 核查范围 | 代码结论 |
|---|---|
| 首次显示、布局与定位 | `FxWindowContainer.setContentVisible()` 的原补丁原样保留。首次 `visible && !positioned` 时调用 `applyLayout`，首次测量后由 `LocationFeature` 应用锚点。FloatingX 仍是同一 3.0.0 提交。 |
| 应用侧集成与工具链 | 将旧补丁上下文更新到官方 198→候选 199，保留专属本地 Maven、调试包身份、快捷方式、前端构建兼容和历史离线 Firebase 配置。Android 默认配置仍 minSdk 26、targetSdk 37、compileSdk 37.2。AGP 9.4.0 与上游一致。 |
| Phone Use、亮屏 | 保留上游无障碍重连等待与状态提示，以及 `ChatFloatingWindows` 在生成期间对可见窗口设置 `view.keepScreenOn` 的实现。保留旧异常恢复单测与运行测试。 |
| 模型与 MCP | 上游变更涵盖 Gemini 兼容接口、OpenAI Responses、Chat Completions 及 Claude 相关路径。MCP 命名路径无直接变动，模型流式工具调用仍需测试设备的本地 AI 服务与 MCP 端到端验证。 |
| 工作区与数据 | 上游新增本地工作区共享存储挂载。迁移 32→33 重建消息节点索引，33→34 新增 `storage_mounts` 列并默认 `[]`。两步迁移均由上游提供。 |
| 签名 | APK 编译与原证书签名拆为两个步骤。云端运行构建无须访问签名材料，原证书核验及签名脚本在受保护环境中使用。 |

## 本轮实测

| 项目 | 本轮结果 |
|---|---|
| FloatingX 编译与五模块本地 Maven 发布 | PASS，Gradle 8.14.3，165 项任务，6m14s |
| FloatingX JVM/Robolectric | PASS，core 142、system 63、compose 25、app 32，共 262，失败、错误、跳过均为 0 |
| Android 11 首次显示定向用例 | PASS，在 system 模块的 API 30 Robolectric 首次定位用例中通过 |
| RikkaHub `assembleGithubDebug` | PASS，Gradle 9.6.0，最终串行重试 1m34s，294 项任务 |
| RikkaHub 定向 JVM | PASS，Phone Use 17、悬浮窗跟踪 8、浮窗 UI 状态 4。与 FloatingX 合计 291，失败、错误、跳过均为 0 |
| Web 前端 | PASS，Node 24.22.3、pnpm 11.25.0，frozen lockfile、React Router 构建与静态资源复制成功 |
| 运行时 FloatingX AAR | PASS，Gradle 实际解析的 app、core、system、compose 四个模块哈希均与本轮本地 Maven 构建产物相同 |
| 最终 APK 的修复 DEX | PASS，`classes37.dex` 中 `setContentVisible` 具有 `positioned` 条件与 `applyLayout` 调用 |
| APK 包名、SDK、版本与 ABI | PASS，`me.rerere.rikkahub.debug`、3.3.1 / 199、minSdk 26、targetSdk 37。全部 13 个原生库的 ELF 均为 AArch64 |
| ZIP、对齐、组件声明 | PASS，CRC、zipalign、快捷方式目标包名、本地内容提供器身份和 Phone Use 无障碍声明均通过 |
| 迁移 SQL | PASS，宿主 SQLite 使用上游 32→33 的 SQL 与 Room/KSP 实际生成的 33→34 SQL，合成消息和工作区行保留 |
| 原证书签名与签名核验 | NOT_RUN，当前成品明确未签名，apksigner 确认没有有效签名 |
| Android 测试源码编译 | PASS，Phone Use 真服务烟雾测试和上游迁移测试随 `compileGithubDebugAndroidTestKotlin` 编译通过，耗时 49s |
| 模拟器运行与设备 A 回归 | NOT_RUN，ADB 列表为空，未接入设备 A。Phone Use JVM 测试使用 FakeController |
| 覆盖升级、旧数据、AI 服务与 MCP | NOT_RUN（构建阶段未运行），后续已由测试设备实机验收 |

本轮重建的 `floatingx-system-3.0.0.aar` SHA-256 为 `07737f18db7b08c6f9e28442302a04ddca5f9232a64f320490fd4155b25f035f`，与 3.2.0 历史产物一致。实际工作树和源码包逐项比较通过，RikkaHub 1605 项与 FloatingX 216 项，包含两处上游符号链接。压缩包内置 `SOURCE-FILES.sha256`，覆盖 1819 个常规源文件。

编译使用 Temurin JDK 21.0.13+9、上游 SDK 37.2、NDK 28.2.13676358、CMake 3.22.1。工具链准备阶段修正了缺少编译器的默认 JRE 与代理配置，应用首次构建遇到 Maven 响应中断，后续 Gradle 进程在打包前退出。最终使用热缓存、单 worker 和 2800m 堆上限重试通过。构建有上游弃用与前端 sourcemap 警告。

## 交付 APK

| 项目 | 结果 |
|---|---|
| 文件 | `RikkaHub-3.3.1-FloatingFix-arm64-debug-UNSIGNED.apk` |
| 大小 | 60,755,663 字节 |
| SHA-256 | `45e0eab29202cc753f0d1070c278fbdbc0da7967eb2cd8fcfdbdbc2c12d67b3d` |
| 安装状态 | 需在受保护环境用原证书签名并验证后，才可作为覆盖升级候选 |
| GitHub Release（构建阶段快照） | 构建阶段未发布；后续已完成 `v3.3.1-floatingfix.1` 正式发布，3.2.0 继续保留 |

测试设备的备份、签名验证、逐项测试和回退步骤见 [测试设备指南](ONEPLUS8T-3.3.1.md)。完整发布条件包括 Android 11 真机体验及已有数据迁移验收。

## 签名及测试设备后续验收补充（2026-11-23）

本节是上文**云端未签名构建阶段**之后的新验收记录；上文 `NOT_RUN` 不应直接改写为云端实测通过。

- **原签名 APK**：`RikkaHub-3.3.1-FloatingFix-arm64-debug-SIGNED-v2.apk`；60,757,693 字节；SHA-256 `c087995c2583167ea8a9a323767b06109d7dcc7ff921f615e41812ef543ea96b`。测试设备本地 `apksigner verify` 确认 APK v2 有效，原证书 SHA-256 `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`。
- **APK 签名前后对应关系**：从离线构建归档取得原未签名 APK（SHA-256 `45e0eab29202cc753f0d1070c278fbdbc0da7967eb2cd8fcfdbdbc2c12d67b3d`）与签名 APK，逐项比对 1,342 个 ZIP 条目、压缩字节及解压后哈希；内容差异为 0，签名后新增 2,030 字节 APK v2 签名块。详见 [APK 溯源审核](APK-PROVENANCE-3.3.1.md)。
- **测试设备本地 MCP 实测**：真实本地只读 MCP 工具调用成功返回 Android 11/API30/KB2000/arm64-v8a；模型在工具返回后成功续答，本地 AI 服务与 MCP 工具链回环连接正常。
- **用户确认**：用户于 2026-11-23 表示后续各项实机验收已通过，包含此前已反馈的覆盖安装、悬浮窗与历史数据正常。本报告保留为 `USER_REPORTED_PASS`；未获取新的逐项 Phone Use UI 日志或独立的安装包查询输出，不能表示工具独立完成所有 UI 操作。
- **无关服务状态**：测试设备当次只读连接检查中部分无关本地服务端口拒绝连接；未确认根因，未视为 FloatingFix 回归，也未改变服务配置。
- **发布状态**：`v3.3.1-floatingfix.1` Release 已创建并完成签名 APK、对应源码及报告上传与 SHA-256 回读核验；3.2.0 Release 继续保留。
