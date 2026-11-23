# 构建与原证书签名

## 复建环境

在独立目录中使用完整 JDK 21、Android SDK（平台 36、37.0、37.2，Build Tools 35/37）、NDK 28.2.13676358、CMake 3.22.1、Node.js 24 和 pnpm 11。固定 Gradle 为 FloatingX 8.14.3、RikkaHub 9.6.0。用已有工具时先确认版本及宿主可执行性，设备 A 的 Termux 工具链与 Linux x86_64 SDK 二进制的可执行性需分别核对。构建本身可在 Linux 完成，原证书签名安排在已有的受保护环境中。

```bash
export JAVA_HOME=/path/to/jdk-21
export ANDROID_HOME=/path/to/android-sdk
export PATH="$JAVA_HOME/bin:$PATH"
bash scripts/prepare-source.sh
RUN_FX_TESTS=1 RUN_PHONE_TESTS=1 bash scripts/build-debug.sh
```

对应源码包中的 `sources/` 已包含五份补丁，可直接进入构建。构建先向本地 `patched-maven/` 发布 FloatingX，再组装 GitHub Debug 并比对运行时实际解析的 AAR SHA-256。由专属 Maven 源解析 FloatingX，修补产物缺失会使解析失败。可用 `FX_GRADLE`、`RIKKA_GRADLE` 指向同版本 Gradle，并设置 `GRADLE_WORKERS` 与 `RIKKA_HEAP` 配合可用内存。默认 versionCode 为 199。本轮云端打包重试使用 `GRADLE_WORKERS=1 RIKKA_HEAP=2800m`。

在 `sources/rikkahub/app/build/outputs/apk/github/debug/` 选取文件名含 `arm64-v8a` 的未签名产物，避免误选 x86_64 或 universal。下面的示例使用实际文件名代替占位符。

```bash
bash scripts/verify-apk.sh --unsigned /path/to/arm64-unsigned.apk evidence/unsigned
```

## 原证书签名

在设备 A 或可安全使用原签名材料的既有本地环境执行。使用仓库外的原密钥库、原密码文件和已支持的 Build Tools。若设备 A 工具不齐，可在受保护机器上执行全量验证，并在设备 A 本地完成签名及指纹复核。签名脚本校验输入 APK 与密钥身份，用原别名签名，再校验产物，并拒绝覆盖已有输出。

```bash
export FLOATINGFIX_KEYSTORE=/private/path/original.keystore
export FLOATINGFIX_PASSWORD_FILE=/private/path/original-password-file
bash scripts/sign-apk.sh /path/to/arm64-unsigned.apk /private/path/FloatingFix-3.3.1-arm64.apk
bash scripts/verify-apk.sh /private/path/FloatingFix-3.3.1-arm64.apk evidence/signed
```

验证脚本要求 SDK 中的 `aapt2`、`apksigner`、`zipalign`、`dexdump`，以及 Python 3。可用 `ANDROID_BUILD_TOOLS` 指向已有同等工具目录。仅保留签名摘要、APK SHA-256、实际依赖哈希和只含测试数据的证据。签名及静态验证通过后，按设备指南备份和执行 Android 11 回归。
