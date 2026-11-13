# RikkaHub FloatingFix 3.2.0

非官方修改版，私有维护仓库，无官方认证或背书。当前 main 仅维护 **3.2.0 / 197**，不并行维护旧版发布线。

| 项目 | 当前值 |
|---|---|
| 上游 | RikkaHub 3.2.0 / `e033a47d395fe57d16db2144069c3abdb7117547` |
| FloatingX | 3.0.0 / `e4abf8cb6fd5a54cbacb1926a5cf827a68a00623` |
| 包名 | `me.rerere.rikkahub.debug` |
| 版本 | 3.2.0 / 197 |
| 渠道 / 架构 | GitHub Debug / arm64-v8a |
| Android | minSdk 26；设备 A 为 Android 11 |
| APK 大小 | 60,504,445 字节 |
| APK SHA-256 | `c9644972dac92d951c23fed04f80bb97c886c5774e817d1b5f0e1974abf90637` |
| 证书 SHA-256 | `7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6` |

保留 FloatingFix 首次显示未定位时的最小定位引导，保留官方 3.2.0 Phone Use、后台生成、气泡、聊天面板、流式内容、模型与对话功能。没有重写手机自动化框架。

## 验证

已交付构建的 289 项 JVM/Robolectric 定向测试通过，最终 APK 原签名、包名、版本、DEX 修复及实际依赖核验通过。本次归档只复核既有文件，不重新编译或重跑历史测试。用户在本次授权中确认 3.2.0 已经实机验证；此项为用户报告，非归档过程独立设备复测，未据此声称 Phone Use 的每个动作均有独立实测记录。详见 [测试记录](docs/TEST-REPORT.md)。

## 发布状态

目标 Release 为 `v3.2.0-floatingfix.1`，当前 **PENDING_UPLOAD**：main 的归档文件与版本已更新，Release 及二进制附件尚未上传。旧 Release/标签仅按安全切换条件临时保留，不代表当前维护版本；只有新版附件上传并回读验证后才删除。详见 [归档状态](docs/ARCHIVE-STATUS.md)。

## 源码与重建

[source/SOURCES.json](source/SOURCES.json) 固定上游提交；[patches/](patches/) 提供全部修补及定向测试；[source/ARTIFACTS.json](source/ARTIFACTS.json) 固定已交付 APK、完整对应源码归档及附件哈希。完整 Corresponding Source 包含全部新版应用源码、Phone Use GitHub 服务/主工具实现、FloatingX 修改源码、许可证及构建资料。

运行 `scripts/prepare-source.sh` 获取固定源码并应用补丁，按 [构建说明](docs/UPDATE-GUIDE.md) 配置环境后运行 `scripts/build-debug.sh`。原密钥与密码由仓库外路径提供，脚本不生成替代密钥。

## 覆盖升级

同包名、同原证书、更高 versionCode 已由最终 APK 核验。升级前自行导出备份，直接选择更新，不卸载、不清数据；正式包 `me.rerere.rikkahub` 保持独立。回退不是直接安装低版本 APK，见 [升级与回退](docs/UPGRADE-AND-ROLLBACK.md)。

RikkaHub 为 AGPL-3.0，FloatingX 为 MIT；保留许可证与上游署名。私有仓库不免除向 APK 接收者提供相应源码的义务。签名材料和个人凭据不进入仓库或 Release。
