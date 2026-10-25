> 历史构建报告，未重新构建或重跑测试。新增真机核心验证见 TEST-REPORT.md。
> 许可纠正：以源文件 LICENSE 为准；FloatingX 实际为 MIT，历史 POM 的 Apache 标注不能替代许可证。

# RikkaHub 3.1.1 后台悬浮窗修复版构建报告

日期：2026-10-25（北京时间）。构建、静态验收已成功；一加 8T / 氢 OS 11 真机验证为 **REAL_DEVICE_TEST_PENDING**。

## 主成品

- 文件：`RikkaHub-3.1.1-FloatingFix-arm64-debug.apk`
- 文件大小：59,418,158 字节（56.67 MiB）
- SHA256：`f51d47092f56f85ed55e29e18fcacc8d40d0bdb3b75c0b65f91ded158eaa298d`
- applicationId：`me.rerere.rikkahub.debug`
- versionName：3.1.1；versionCode：194。
- minSdk：26；targetSdk：37；compileSdk：37.2。
- 架构：arm64-v8a，13 个 ARM64 `.so`；实际构建输出元数据的 ABI filter 为 arm64-v8a。
- 应用名：RikkaHub FloatingFix；Debug / debuggable 构建。
- 原始 Gradle 输出：`sources/rikkahub/app/build/outputs/apk/github/debug/app-github-arm64-v8a-debug.apk`。已复制并重命名交付，字节未更改。
- Gradle 还生成了 x86_64 和 universal APK；交付的是更适合设备 A 的 arm64 版本。

## 固定源码

| 项目 | 仓库 / tag | commit |
|---|---|---|
| RikkaHub | https://github.com/rikkahub/rikkahub / 3.1.1 | `ad2c4430d50ba52392b2941367f98ef59614cb73` |
| FloatingX | https://github.com/Petterpx/FloatingX / 3.0.0 | `e4abf8cb6fd5a54cbacb1926a5cf827a68a00623` |
| material-color-utilities 子模块 | 官方父仓库固定版本 | `5b3618b16fdc3825e21d5679bafd144662088ea1` |

仅操作隔离工作目录，没有推送官方仓库、修改用户其他项目或访问设备 A。

## 工具链

| 项目 | 实测版本 / 设置 |
|---|---|
| JDK | Eclipse Temurin 21.0.13+9，Java/Kotlin 字节码目标 17 |
| RikkaHub | Gradle 9.6.0 / AGP 9.4.0 / Kotlin 2.4.21 |
| FloatingX | Gradle 8.14.3 / AGP 8.13.2 / Kotlin 2.2.21 |
| Android 平台 | FloatingX 36；RikkaHub 库模块 37.0、app 37.2 |
| Build Tools | 安装 35.0.0、36.0.0、37.0.0；APK 验收使用 37.0.0 |
| 原生工具 | NDK 28.2.13676358 / CMake 3.22.1 |
| 前端 | Node 24.22.1 / pnpm 11.25.0，frozen-lockfile |
| 云端资源设置 | Gradle worker 2；FloatingX heap 2500m，RikkaHub heap 4g；主应用 Kotlin in-process |

未升级项目主要依赖。Gradle 安装包通过公开下载取得，实际执行与项目 wrapper 指定的版本一致。

## 修复与代码审查

只在 FloatingX `FxWindowContainer.setContentVisible()` 中增加：

```kotlin
if (visible && !positioned) {
    applyLayout(posX, posY, lastGravity, isLtr)
}
```

窗口初始仍为 GONE，主动 hide 仍是内容 INVISIBLE / 根窗口 GONE。新逻辑只在用户请求显示且首次定位未完成时运行。

- `applyLayout` 不调用 `setContentVisible`，没有直接递归；首次定位标志在请求 WindowManager 更新前置位。
- `wm.updateViewLayout` 仍受 `isAttachedToWm` 保护，未附加时只记录布局参数。
- 尺寸为零时沿用 `WindowLayoutMath` 的 TOP|LEFT 回退；非零尺寸回调仍经 LocationFeature 计算用户配置的最终锚点。
- 已定位后的 hide/show 不重复执行引导分支。旋转及内容尺寸变化继续使用原有重定位路径。
- 本补丁会覆盖所有 FloatingX 系统宿主使用场景，包括聊天/TTS 系统浮窗；未修改应用层生成生命周期或 UI 框架。
- 首帧左上角闪烁、气泡展开、TTS 与真实 WMS 行为不能由静态检查保证，须真机验收。

`FloatingFix.patch` 同时保存修复与回归测试调整。另有独立构建集成补丁，便于升级时单独审查。

## 补丁真正进入 APK 的证据

1. 使用 FloatingX 3.0.0 原始源码构建全部相关模块，并只发布至工程内部 `patched-maven/`，未执行公共发布任务。
2. RikkaHub settings 使用 `exclusiveContent`，所有 `io.github.petterpx` 坐标只能从该隔离仓库解析，版本目录统一为 3.0.0。
3. RikkaHub 的 common 实际使用 floatingx-app / compose / system，core 为传递依赖。四者依赖审计均通过，AAR 路径和 SHA256 保存在 `evidence/dependency-verification.log`，与本地源码构建产物逐一匹配。
4. 编译出的 system AAR 经 javap 检查，确认新增分支和调用存在。
5. **最终 APK 的 classes37.dex** 中，`FxWindowContainer.setContentVisible(Z)V` 含 visible 判断、positioned 判断及 `applyLayout(FFL...FxGravity;Z)V` 调用。保存完整方法反汇编，未使用仅有文字标记的间接证明。

system AAR SHA256：`07737f18db7b08c6f9e28442302a04ddca5f9232a64f320490fd4155b25f035f`。

## 实际构建与验证命令

环境变量提供 JDK/SDK 路径、隔离 GRADLE_USER_HOME、当前云端代理及专用签名。密码没有打印或写入源码。

```bash
# FloatingX（使用同版本 Gradle 8.14.3）
gradle -PfloatingFixLibrariesOnly -PversionName=3.0.0 -PversionCode=1 \
  :floatingx-core:publishAllPublicationsToFloatingFixRepository \
  :floatingx-system:publishAllPublicationsToFloatingFixRepository \
  :floatingx-compose:publishAllPublicationsToFloatingFixRepository \
  :floatingx-app:publishAllPublicationsToFloatingFixRepository \
  :floatingx-scope:publishAllPublicationsToFloatingFixRepository
# 结果：BUILD SUCCESSFUL，165 个任务实际执行。

# RikkaHub（同 wrapper 指定的 Gradle 9.6.0，官方 Github Debug 任务）
gradle --no-daemon --no-configuration-cache --max-workers=2 \
  -Dorg.gradle.jvmargs='-Xmx4g -Dfile.encoding=UTF-8' \
  -Pkotlin.compiler.execution.strategy=in-process assembleGithubDebug --stacktrace
# 最终结果：BUILD SUCCESSFUL in 52s；312 tasks，20 executed / 292 up-to-date。
# 复用的是此前本任务中真正执行的编译结果，不是预先存在的官方 APK。

gradle -I deliverables/dependency-evidence.init.gradle \
  :app:floatingFixDependencyEvidence :app:dependencyInsight \
  --configuration githubDebugRuntimeClasspath --dependency floatingx
# 结果：BUILD SUCCESSFUL，四个 FLOATINGFIX_VERIFIED。

deliverables/verify-apk.sh <实际 APK 路径>
# 结果：exit 0，static_apk_verified=true。
```

完整实际日志保存在工程归档 evidence/。可复用脚本 `build-debug.sh` 在完整环境中调用两份官方 wrapper，构建后再独立执行依赖审计。

## 本次环境及集成调整

- FloatingX wrapper 的 `https:////` 地址修正为正常下载地址，保持 Gradle 8.14.3；只构建库时跳过 demo app。
- 显式传入固定版本，避免上游脚本从错误当前目录读取 Git 版本号。
- FloatingX 与 RikkaHub 的首次并行初始化遇到共享 Gradle cache 锁，改为顺序执行，不重复下载已取得依赖。
- 旧 sdkmanager 将 Android 37.2 包解压为嵌套目录；将官方包内部完整 37.2 目录移至平台根目录，未改 android.jar 或项目 compileSdk。以后应使用能正确安装该平台的 SDK 管理工具。
- 前端 `tsx copy.ts` 在本云端 IPC 限制下失败，改为等价的 `node --import tsx copy.ts`；frozen lockfile 未升级。
- 自编依赖审计最初使用旧式解析 API，触发 AGP 9 多产物歧义；已改为按 FloatingX 模块及 AAR 类型筛选，并移至 APK 构建后执行。修正后的审计真实通过。
- 上一轮中断留下异常 JDK image transform 缓存；隔离该单项缓存并重新生成后构建成功。没有因此换 JDK 或改业务源码。
- 验收脚本已适配 Build Tools 37 的 `V2 Signer` 输出格式，并对真实 APK 完整运行通过。

## 签名与长期升级

- APK v2 签名：有效；Android 11 支持。v1/v3/v4 未启用，未使用 SourceStamp。
- 专用测试 RSA 3072 位私钥，PKCS12，alias `rikkahub-floatingfix`。
- 证书 SHA256：`7fdd637503c73726b593a1c713970590bf374946ec780c4d66298f2143a1d8a6`。
- 证书 SHA1：`76a6f337b9d148ae858d50bf6d16bdcad784ceda`。
- 已独立交付加密 keystore 备份 ZIP 与单独密码文件，未放入工程归档或公共仓库。用户需下载并自持备份；不能依赖临时云端目录。
- 后续相同包名、同一私钥、合规递增 versionCode 时具备覆盖升级条件。本版 194，未来使用 `FLOATINGFIX_VERSION_CODE` 指定更大整数。
- 尚未执行重复安装/覆盖升级真机测试。签名不同的既有 Debug 包不能直接被本包覆盖。

## 正式版隔离及凭据检查

- 正式版 `me.rerere.rikkahub` 未操作，未卸载、覆盖、清数据或改变权限。
- 测试版独立包名、独立数据目录，无 sharedUserId。
- 最终 Manifest 中全部六个 Provider authorities 均以前缀 `me.rerere.rikkahub.debug.` 开头，包括 FloatingX/Firebase/启动与文件 Provider。
- Debug 静态快捷方式三处 targetPackage 均为测试包，避免误进入正式版。
- 共存配置静态检查通过；**未实际连接设备安装**。共享官方隐式 URI/action 可能弹出选择器，不构成安装冲突，详见 UPDATE-GUIDE.md。
- 无 Root 需求。未连接设备 A、Termux 或生产 MCP。
- 未使用用户 API 密钥、模型/MCP 配置或聊天数据。Firebase 使用明确的离线测试标识，并关闭统计/崩溃及默认数据收集；没有上游真实 Firebase 凭据。

## JVM 回归与覆盖限制

四个模块 JVM/Robolectric 测试全部成功，共 **262** 项，0 失败、0 错误。

| 模块 | 测试数 | 失败 | 跳过 |
|---|---:|---:|---:|
| floatingx-core | 142 | 0 | 0 |
| floatingx-system | 63 | 0 | 0 |
| floatingx-compose | 25 | 0 | 0 |
| floatingx-app | 32 | 0 | 0 |

新增 API 30 用例 `unmeasured first show attaches then resolves the requested anchor` 已实际执行通过；覆盖首次内容尺寸为零、show 破环、尺寸回调后最终锚点、hide/show、命中测试及摘除窗口。原有测试继续覆盖系统宿主、尺寸变化、旋转、键盘/返回键、cancel/release、Compose 和 app 宿主。

实际测试命令：

```bash
gradle -PfloatingFixLibrariesOnly -PversionName=3.0.0 -PversionCode=1 \
  -I deliverables/test-network.init.gradle \
  :floatingx-core:testDebugUnitTest :floatingx-system:testDebugUnitTest \
  :floatingx-compose:testDebugUnitTest :floatingx-app:testDebugUnitTest
```

结果：BUILD SUCCESSFUL in 4m 17s；136 个任务，127 executed / 9 up-to-date。JUnit XML 原件保存在 evidence/tests/。

没有运行完整 RikkaHub 全量 test/lint；未启动图形 Android 模拟器，也未安装到实机。Robolectric 是 JVM 仿真测试，不能写成真实 Android 运行测试。

| 验收项目 | 结论 |
|---|---|
| APK ZIP CRC / aapt 解析 / zipalign | PASS |
| 包名、minSdk、arm64 库 | PASS |
| apksigner、签名连续性指纹 | PASS |
| 实际 FloatingX 依赖 AAR 路径和哈希 | PASS |
| 最终 APK 补丁 DEX 指令 | PASS |
| Bash 语法 / Python 语法 / git diff --check | PASS |
| check-upstream.sh 远端升级分支实跑 | NOT_RUN（仅语法与 --help 检查） |
| Android 图形/运行时安装测试 | NOT_RUN |
| 一加 8T / Android 11 真机 | REAL_DEVICE_TEST_PENDING |

真机必须进一步核对 APPLICATION_OVERLAY 注册、mViewVisibility=VISIBLE、mHasSurface=true、mDrawState=HAS_DRAWN、isVisible=true、非零尺寸；同时观察气泡、展开面板、后台生成、触摸透传、关闭释放、旋转及首帧闪烁。未经这些检查不能声称故障已真正修复。
