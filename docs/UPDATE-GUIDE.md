# 3.2.0 / 197 构建与后续维护

当前固定基线与版本见 source/SOURCES.json，原 APK 和完整源码归档文件名/哈希见 source/ARTIFACTS.json。本次归档不重新编译已验证 APK。

## 从 main 获取相同修改源码

`bash scripts/prepare-source.sh` 在 sources/ 下获取两份固定上游提交，应用 patches/ 内五份补丁。已有 sources/ 时脚本拒绝覆盖。Phone Use 应用、GitHub 无障碍服务、工具入口和让屏逻辑来自官方 3.2.0，不另行实现。

## 如以后需要重建

使用 JDK 21、SDK 36/37.0/37.2、Build Tools 35/37、NDK 28.2.13676358、CMake 3.22.1，Node 24 或兼容版本、pnpm 11。构建 wrapper 对应 FloatingX Gradle 8.14.3 与 RikkaHub Gradle 9.6.0，不降低上游 SDK 或升级主要依赖。

设置 JAVA_HOME、ANDROID_HOME、FLOATINGFIX_KEYSTORE、FLOATINGFIX_PASSWORD_FILE，私钥及密码路径在仓库外。运行 `bash scripts/build-debug.sh`，可设 RUN_FX_TESTS=1 和 RUN_PHONE_TESTS=1。默认版本 197；后续正式交付应使用同原证书及更高版本号，禁止生成替代密钥。

脚本先构建并发布修改版 FloatingX 至工程 patched-maven/。应用 exclusiveContent 仅允许从该仓库解析 io.github.petterpx，缺失时应失败，不回退官方未修补 AAR。构建后独立检查依赖解析、AAR 哈希及最终 APK 的 DEX。

运行 `bash scripts/verify-apk.sh <实际APK>`；验证版本3.2.0/197、包名、签名、API兼容、ARM64、ZIP、对齐、Phone Use 服务和首次定位修复。未来升级须同步修改版本校验，不通过删校验解决失败。

## 发布切换规则

直接更新 main，保留 Git 历史。创建目标 Release、上传白名单产物，重新下载或核对服务端摘要、大小和内容可读取后，再删除旧 Release 和标签。新版任何附件未验证，旧版都保留。当前状态以 ARCHIVE-STATUS.md 为准。

## Phone Use 与真机回归

重点验证 Android 11 的控件读取、第三方应用、点击/长按/滑动/输入、截图，操作时让屏与操作后恢复、触摸透传及用户停止任务。模拟器、JVM 和用户报告必须分别记录。不得把声明存在或 FakeController 测试当成真机操作通过。参见 TEST-REPORT.md 和 ONEPLUS8T-TEST-GUIDE.md。

签名备份与密码保持在用户私密位置，不上传 GitHub。正式包不受操作。覆盖升级与回退见 UPGRADE-AND-ROLLBACK.md。
