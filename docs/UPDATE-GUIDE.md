# RikkaHub FloatingFix 后续维护指南

本修复针对 RikkaHub 3.1.1 / FloatingX 3.0.0。真正解决一加 8T 故障仍需真机验收；APK 构建成功、单测通过不能代替这一项。

## 必须保存

- 当前可用 APK、SHA256、BUILD-REPORT.md、FloatingFix.patch、集成补丁及工程归档。
- 专用 `rikkahub-floatingfix.p12` 与单独交付的密码文件。两者保存在自己控制的私密位置，至少两份备份；不要上传公共仓库、公开附件或公共日志。
- `SIGNING-CERT-SHA256.txt` 是公钥证书指纹，可以公开。它不能恢复私钥。
- 工程归档不包含私钥和密码；云端工作目录不能作为唯一备份。

## 官方发布新版本

1. 先选定明确版本。运行 `check-upstream.sh <RikkaHub tag> <FloatingX tag>` 获取源码 SHA、依赖版本、显示方法及补丁上下文检查结果。脚本只提供审查材料，不自动判断修复成功。
2. 阅读新版 FloatingX 的首次 show、attach、尺寸回调、定位及 hide 路径，结合 RikkaHub 悬浮窗调用代码和上游变更记录，确认是否仍存在 GONE→无法测量→无法定位的循环。
3. 如果上游已经解决，停止应用本补丁，优先用官方版验证。官方正式包不能覆盖独立 Debug 包，也不会自动迁移其数据。需要迁移时先从测试版导出备份，再在正式版内按用户选择导入。
4. 如果仍有同类问题且补丁适用，在新隔离分支中应用最小补丁，重新构建所有匹配的 FloatingX 模块，并更新隔离仓库/替换规则。不要只改磁盘源码。
5. 如果 FloatingX 版本、模块结构或 RikkaHub 悬浮窗框架更换，先重新审查相关路径；不能仅凭 `git apply` 成功就沿用旧修复。

## 重复构建本版

解压工程归档，保持 `sources/FloatingX`、`sources/rikkahub`、`patched-maven`、`deliverables` 的相对位置。

环境要求：JDK 21、Gradle wrapper 所需网络、Android SDK、pnpm 11 / Node 22 或更新兼容版本。具体已验证版本见 BUILD-REPORT.md。Android SDK 需接受许可并具备平台 36、37.0、37.2，Build Tools 35/37、NDK 28.2.13676358、CMake 3.22.1；AGP 可以下载缺失组件。

设置 `JAVA_HOME`、`ANDROID_HOME`、`FLOATINGFIX_KEYSTORE`、`FLOATINGFIX_PASSWORD_FILE`，运行 `deliverables/build-debug.sh`。脚本读取原有密钥，不自动生成新密钥，不安装到设备，不访问正式版数据。若环境需要代理，按环境配置 `GRADLE_OPTS`；不把本次临时代理地址写入可复用脚本。

`RUN_FX_TESTS=1` 可同时运行 FloatingX core/system/compose/app JVM 测试。Robolectric 可能需要联网下载 Android 测试镜像。没有模拟器时应记录 ANDROID_RUNTIME_TEST=NOT_RUN。

之后对真实构建输出运行 `verify-apk.sh <实际 APK 路径>`。该脚本检查 Manifest、minSdk、arm64 原生库、ZIP CRC、签名、对齐及 DEX 中 `FxWindowContainer.setContentVisible` 的首次定位调用。依赖解析证据仍需同时保存，二者相互补充。

## 新版本移植

- 新建隔离源码目录和维护分支，记录官方 commit 与依赖版本。
- 将 FloatingFix.patch 与集成补丁分开管理。集成补丁只覆盖：私有本地 Maven 接入、专用测试签名、Debug 应用名称/快捷方式隔离、无真实 Firebase 凭据的离线配置。
- 使用本地仓库 `exclusiveContent` 强制所有 `io.github.petterpx` 依赖仅从补丁仓库解析。不要直接复用旧版 AAR 给不同版本的新源码。
- 显式运行 `dependencyInsight --configuration githubDebugRuntimeClasspath --dependency floatingx` 并保留 AAR 路径/哈希。确认 APK 的 DEX 中仍有实际补丁。
- 不升级不相关的主依赖，不改正式包名，不复制用户生产 API 密钥、MCP 凭据或聊天数据库。

## 签名与 versionCode

测试包名固定 `me.rerere.rikkahub.debug`，使用本次专用私钥与 alias `rikkahub-floatingfix`。后续构建必须使用同一证书；构建后再次比对 SIGNING-CERT-SHA256.txt。

本版 versionCode 以 BUILD-REPORT.md 为准。后续通过 `FLOATINGFIX_VERSION_CODE` 指定严格更大的整数（同时更新构建报告）；不得超过 Android 上限 2100000000。不要用清数据来处理版本号问题。

在包名一致、签名一致、versionCode 合规、系统支持的情况下，可直接更新测试版并保留其数据。Android 的实际安装与数据库升级仍需真机验证。用户若已有另一个同包名 Debug 包且签名不同，本次证书不能覆盖它。

密钥丢失后无法由 APK、公钥指纹或密码单独恢复私钥。若必须换签名，优先保留旧测试版，改用另一个测试包名并从用户自愿导出的备份迁移；不要卸载正式版。不自动更换密钥或采用强制覆盖、清数据作为修复。

## 安全安装与真机验收

1. 安装前确认安装界面是“RikkaHub FloatingFix”，包名为 `me.rerere.rikkahub.debug`；它是新应用，不要求卸载正式 RikkaHub。
2. 不导入生产备份。使用单独测试配置；如需模型服务，用户自行配置受控测试凭据。
3. 给测试版单独授予悬浮窗权限，开启“后台生成→后台悬浮窗”。发起足够长的生成后回桌面。
4. 验证气泡可见、能展开聊天面板、后台生成持续、hide/show 正常、旋转不明显跳位、关闭无残留且不阻挡其他应用触摸、首次显示无明显左上角闪烁。
5. 有只读 ADB 证据时核对 APPLICATION_OVERLAY、VISIBLE、mHasSurface=true、HAS_DRAWN、isVisible=true 及非零尺寸。只看画面不能声称已核对这些 WMS 字段。
6. 未获得上述真机证据时保持 `REAL_DEVICE_TEST_PENDING`。

测试版的应用内官方更新提示指向官方安装包；后续修复版应使用本维护流程生成，不要用该提示替代修复版升级。

正式版与测试版共享部分官方隐式 Intent action / rikkahub URI scheme，Android 可能显示选择器。这不构成安装或数据目录冲突。Debug 桌面静态快捷方式已经明确指定测试包；测试期间不要将其设为处理外部链接的默认应用。

## 回滚

先导出测试版数据备份，保留上一个已验证 APK 和工程。较低 versionCode 通常无法正常覆盖安装；更稳妥的回滚是用上一个工作正常的源码、同一私钥，以更高 versionCode 重建。新数据库结构可能无法被旧源码读取，必要时使用与旧源码匹配的测试版备份。此操作只涉及 Debug 测试版，正式版保持原样。


## GitHub 版本维护

本版 tag 为 v3.1.1-floatingfix.1，后续使用 v<官方版本>-floatingfix.<序号>。先检查上游是否已修复；已修复则不再应用补丁，优先验证官方版。仍有问题才在独立分支移植；架构更换时重新审查，不机械套用。重新测试、构建、核对包名/签名/更高versionCode并经真机确认后创建新Pre-release。源码获取见 scripts/prepare-source.sh；完整源码附件解压后保留 sources/ 与 deliverables/ 布局。本轮未重新执行构建。私钥丢失不可保证原数据直接覆盖升级。
