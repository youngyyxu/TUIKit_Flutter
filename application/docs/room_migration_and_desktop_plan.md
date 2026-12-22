# Room 替换与 Application 四端（移动 + 桌面）接入实施方案

## 1. 目标与背景

- **目标**：
  1. 将 `/Users/youngyyxu/Code/TUIKit_Flutter/room` 替换为新版 Room（来源于 `/Users/youngyyxu/Code/atomic_uikit/flutter/room`）。
  2. 将新版 Room 接入 `/Users/youngyyxu/Code/TUIKit_Flutter/application`。
  3. 使 `application` 同时支持**移动端（Android / iOS）**与**桌面端（macOS / Windows）**编译运行。
  4. 严格满足 **GitHub 开源要求**：只纳入本次 Room 与桌面端所需的必要代码，不夹带无关业务提交、内部脚本、调试缓存、个人签名与敏感凭证。
- **当前分支与基线状态**：
  - 当前分支 `dev/room_cp` 已基于最新远端 `main`（`03370c3`，包含 Live 5.4.0 与 VoiceLounge 更新；且 `3057f24` 已移除早期的 CallKit 5.0.0、`provider`、`application/README.md` 与 `application/CODE_MAP.md`）。
  - 早期移动端基线与阶段一～阶段四提交均已逐一 cherry-pick / rebase 到最新 `main` 之上（`9b6b716` → `fa8a628` → `95acee5` → `b91ffd5` → `e2aea67`）。
- **严格对齐的参考提交（均位于 `atomic_uikit` 仓库）**：
  - `e8e049617cb93a58d313c31ee8e0c9802808dcd7`：Application 支持移动端 Room（对应已 rebase 的 `9b6b716`）
  - `8bcd247d8268fb159fdeea20c6fc104b0fe730b3`：Application 支持桌面端 Room（新增 macOS / Windows 工程、桌面端直达会议页、登录/注册宽屏居中限宽）
  - `d2b2a7fe24b3c9feecffed9defe2454e93eb2c2d`：迁移至 `RoomKitManager` 公开 API 与退出销毁逻辑
  - `3ce9aafe6`（原 `e13488222`）：完善桌面端与移动端会前页（`LocalPreView`、`ScheduleView`、密码弹窗、主题/语言双向同步、底栏显隐优化）

---

## 2. 可行性结论与基线评估

**结论：完全可以实现，四端（Android / iOS / macOS / Windows）编译与运行均具备可行性。**

### 2.1 最新 `main`（`03370c3`）+ 基础接入（`9b6b716`）现状核查
1. **底层与移动端原生配置已就绪**：
   - `application/android/app/src/main/AndroidManifest.xml`：已补充 `CAMERA` / `RECORD_AUDIO` / `MODIFY_AUDIO_SETTINGS`。
   - `application/ios/`：已完成 `RoomKitScreenShare/`（3 个文件）、`Podfile` 新增 `RoomKitScreenShare` target（保留 `main` 原有的 `TencentEffect_S1-07` / `TCMediaX` / `TCEffectPlayer` 与 `post_integrate` 框架去重）、`Runner.xcodeproj/project.pbxproj` 挂载扩展 target 与 `FlutterGeneratedPluginSwiftPackage`（不含个人 `DEVELOPMENT_TEAM`）、`Info.plist` 补充后台音频与会议权限描述。
   - `application/pubspec.yaml`：已配置 `atomic_x_core: ^5.4.0`、`tencent_conference_uikit: path: ../room`、`flutter_svg: ^2.3.0`、`tencent_cloud_chat_sdk: ^9.1.7834+1`（override）及 `flutter.config.enable-swift-package-manager: true`（`environment` 保持与 `atomic_uikit/flutter/application/pubspec.yaml` 一致）。
   - `application/assets/`：已包含 `room_quick_meeting.svg`、`room_join_meeting.svg`、`room_schedule_meeting.svg`、`room_logo.svg`。
   - `.gitignore`：已补充 `**/Package.resolved`。

### 2.2 明确不引入的非 Room 仓库分叉项（严格遵循最小必要原则）
逐提交核对后，以下差异均来自 `atomic_uikit` 中与本次 Room / 桌面端无关的提交，**明确不引入**：

| 差异项 | 在 `atomic_uikit` 中的来源提交 | 处理原则 |
|---|---|---|
| CallKit 5.4.0（`lib/call/entry/*`、`audioplayers`、`l10n.yaml`） | `c145d75d5` / `feec7e1fd` | **不引入**；与当前 `main` 一致，通话 Tab 保持占位 |
| `ios/Runner/Info.plist` 横屏方向（`LandscapeLeft/Right`、`PortraitUpsideDown`） | `c145d75d5`（CallKit 5.4.0） | **不引入**；Room 不涉及横竖屏切换，保持仅竖屏配置 |
| `main.dart` 中的 `title: 'App-UIKit'` | `feec7e1fd`（CallKit） | **不引入** |
| `te_beauty_kit` 插件及 `TEBeautyKitLocalizations` | `5203e4f94`（高级美颜） | **不引入**；保留 `main` 现有 `ios/Podfile` 美颜配置 |
| `login_store.dart` / `login_view.dart` 中的 `testEnvironment` / `setTestEnvironment` | `431cb55bb`（测试环境开关） | **不引入**；与本次 Room 桌面端改造无关，开源工程无需暴露内部测试环境接口 |
| `application/pubspec.yaml` 的 `description` 与 `environment` 改动 | 非必要差异 | **不修改**；与 `atomic_uikit/flutter/application/pubspec.yaml` 保持一致 |
| `application/README.md` 与 `application/CODE_MAP.md` | 已在 `main`（`3057f24`）删除 | **不主动恢复**（如后续需要开源文档再按需单独决定） |
| `atomic_uikit/flutter/room/` 下的 `.agents/`、`ci/`、`native_sdk/`、`room_kit_access/` | 内部工程与脚本 | **不引入**；仅同步 `tui_room_kit/` 核心开源插件 |

### 2.3 桌面端编译与运行兼容性分析
1. **现有移动端组件不阻断桌面编译**：`tencent_live_uikit`（5.4.0）、`tencent_chat_uikit`、`tuikit_atomic_x` 仅声明了移动端插件平台，Flutter 构建 macOS / Windows 时会自动跳过其原生注册，仅编译 Dart 代码。
2. **核心底层 SDK 均具备桌面原生支持**：
   - `atomic_x_core`（`^5.4.0`）：支持 Android / iOS / macOS / Windows。
   - `tencent_cloud_chat_sdk`（`^9.1.7834+1`，解析 `9.1.7834+3`）：支持 Android / iOS / macOS / Windows 及 iOS/macOS SwiftPM。
   - `tencent_rtc_sdk`（`13.6.0`，由 `tencent_live_uikit` 5.4.0 间接引入）：包含 `macos/` 与 `windows/` 原生实现。
   - `tencent_conference_uikit`（5.4.2）及 `file_selector`（`^1.1.0`）：完整支持 Android / iOS / macOS / Windows。
3. **运行时平台隔离**：
   - 最新 `main` 已移除 CallKit 5.0.0，`main.dart` 与 `login_store.dart` 不再包含 CallKit 登录/登出及路由监听代码，仅需在 `main.dart` 中用 `if (!isDesktopPlatform)` 隔离移动端竖屏锁定与特效授权初始化（`AppEffectLicense.initialize()`）。
4. **iOS / macOS 包管理轨道统一**：
   - `application/pubspec.yaml` 已开启 `enable-swift-package-manager: true`，`ios/` 与 `macos/` 统一采用 SwiftPM + CocoaPods 双轨配置。
5. **Windows 端 `jni` 传递依赖注意点**：
   - `path_provider_android 2.3.1` 传递引入了声明 `windows` FFI 插件的 `jni 1.1.2`。其 `CMakeLists.txt` 在无 JDK 时会自动跳过构建，但 Windows 构建机若安装了不完整 JDK 需关注链接情况。

---

## 3. 实施步骤与当前进度

### 阶段一：增量同步 `TUIKit_Flutter/room`（5.4.0+1 → 5.4.2）【已完成】

1. **同步源**：`/Users/youngyyxu/Code/atomic_uikit` 的 `HEAD:flutter/room/tui_room_kit`（不含未提交脏文件）。
2. **同步内容**：
   - 对齐 `pubspec.yaml`（5.4.2）、`CHANGELOG.md`、`README.md`、`doc/images/`、`l10n.yaml`、`analysis_options.yaml`、`LICENSE`、`lib/`、`android/`、`ios/`、`macos/`、`windows/`、`example/`。
3. **过滤清单**：未带入 `.agents/`、`ci/`、`native_sdk/`、`room_kit_access/`、`.metadata`、`pubspec.lock`、`.idea/`、`build/` 等；核查无 `DEVELOPMENT_TEAM` 或硬编码密钥。

---

### 阶段二：补齐 `application` 缺失资源【已完成】

1. **`application/assets/room_logo.svg`**：新增桌面端会前页顶栏 Logo（其余 3 个会议 SVG、`pubspec.yaml`、Android Manifest、iOS `RoomKitScreenShare` / `Podfile` / `Runner.xcodeproj` / `Info.plist` 均已在基础提交 `9b6b716` 中就绪）。
2. 执行 `cd application && flutter pub get` 校验依赖解析无冲突。

---

### 阶段三：升级 `application/lib/` 业务代码并完成桌面端适配【已完成】

| 文件路径 | 操作 | 相对 `main` + `9b6b716` 的必要增量改动（仅限 Room 与桌面端适配） |
|---|---|---|
| `lib/room/room_home_view.dart` | 替换升级 | 从旧版 `ConferenceView` 升级为 `RoomKitManager` 公开 API（`createAndJoin` / `join` / `schedule` / `onRoomExited` / `uiConfig`），支持桌面/移动端会前页分发、密码重试、主题与语言双向同步、桌面端预览测试切换 |
| `lib/room/room_home_desktop.dart` | 新增 | 桌面端会前页：顶栏（Logo、深浅主题、语言切换、头像退出菜单）、宽窄屏响应、左侧 `LocalPreView`、右侧发起/预约/房号加入卡与 `ScheduleView` |
| `lib/room/room_home_mobile.dart` | 新增 | 移动端会前页：头像昵称头栏、快速/加入/预约三入口、`ScheduleView`，以及全屏「发起会议 / 加入会议」子页（含麦克风/扬声器/视频开关） |
| `lib/room/room_theme.dart` | 新增 | 会前页浅/深色主题色板 `RoomPreTheme` |
| `lib/room/room_dialog.dart` | 新增 | 通用会前弹窗容器 `RoomDialog` |
| `lib/room/room_password_dialog.dart` | 新增 | 6 位会议密码输入与错密重试弹窗 `RoomPasswordDialog` |
| `lib/main.dart` | 修改 | 1. 新增 `isDesktopPlatform`（`!kIsWeb && (macOS \|\| windows)`）<br>2. 仅在 `!isDesktopPlatform` 执行竖屏锁定与 `AppEffectLicense.initialize()`<br>3. `ThemeData` 增加 Windows 字体回退 `Microsoft YaHei`<br>4. 登录后分流：桌面端直达 `RoomHomeView(..., locale: locale, onLogout: auth.logout)`；移动端进入 `HomeView(auth: auth, locale: locale)`（去掉 `ValueKey`，避免切语言重建 `HomeView` 丢失会议状态） |
| `lib/login/login_store.dart` | 修改 | `logout()` 中在 `_sdk.logout()` 前调用 `await RoomKitManager.destroyInstance()` |
| `lib/login/login_view.dart` | 修改 | 在保留 `main` 现有样式基础上，仅增加 `Center` + `ConstrainedBox(maxWidth: 420)` 适配桌面宽屏 |
| `lib/register/register_view.dart` | 修改 | 仅增加 `Center` + `ConstrainedBox(maxWidth: 420)` 适配桌面宽屏 |
| `lib/home/home_view.dart` | 修改 | 1. 将 `RoomHomeView` 接入 `locale` 与 `onThemeChanged`，新增 `_meetingDark` 状态（并将 `_roomRoom`/`_roomEntering` 规范命名为 `_inMeeting`/`_enteringMeeting`）<br>2. 会议子页与房内均隐藏底栏并扩大分支视口（`_inMeeting \|\| _depth[0] > 1`）<br>3. 联动会议主题切换底栏及系统状态栏深浅色 |
| `lib/home/home_tab_bar.dart` | 修改 | 新增 `bool dark = false` 参数，响应会议 Tab 深色主题 |
| `lib/common/app_strings.dart` | 修改 | 增量补齐 `3ce9aafe6` 新增的会前页与预约相关 `room*` 中英文词条 |

---

### 阶段四：新增桌面端原生平台工程（macOS & Windows）【已完成】

#### 4.1 macOS（`application/macos/`）
对齐 `atomic_uikit/flutter/application/macos/`（commit `8bcd247d8`），仅纳入必要工程文件（不含 `Pods/`、`Podfile.lock`、`xcuserdata/`、`ephemeral/`）：
- `macos/.gitignore`
- `macos/Podfile`（`platform :osx, '11.0'`、`use_frameworks!`）
- `macos/Flutter/`（`Flutter-Debug.xcconfig`、`Flutter-Release.xcconfig`、`GeneratedPluginRegistrant.swift`）
- `macos/Runner/`：
  - `AppDelegate.swift`
  - `MainFlutterWindow.swift`（默认窗口 `1020 × 702`、最小 `684 × 488` 并居中）
  - `Info.plist`（`CFBundleDisplayName = App-UIKit`、`NSCameraUsageDescription`、`NSMicrophoneUsageDescription`）
  - `DebugProfile.entitlements` & `Release.entitlements`（Sandbox + `device.camera` / `device.audio-input` / `network.client` / `network.server` / `files.user-selected.read-only`）
  - `Configs/`（`AppInfo.xcconfig`、`Debug.xcconfig`、`Release.xcconfig`、`Warnings.xcconfig`）
  - `Assets.xcassets/AppIcon.appiconset/`、`Base.lproj/MainMenu.xib`
- `macos/Runner.xcodeproj/` & `macos/Runner.xcworkspace/`（`MACOSX_DEPLOYMENT_TARGET = 11.0`，挂接 `FlutterGeneratedPluginSwiftPackage` 与 `pubspec.yaml` 一致，**不含个人 `DEVELOPMENT_TEAM`**）
- `macos/RunnerTests/RunnerTests.swift`

#### 4.2 Windows（`application/windows/`）
对齐 `atomic_uikit/flutter/application/windows/`（commit `8bcd247d8`），仅纳入必要工程文件（不含 `ephemeral/`、`build/`）：
- `windows/.gitignore`
- `windows/CMakeLists.txt`（`project(app_uikit LANGUAGES CXX)`、`BINARY_NAME "app_uikit"`、C++17）
- `windows/flutter/`（`CMakeLists.txt`、`generated_plugin_registrant.h/.cc`、`generated_plugins.cmake`）
- `windows/runner/`（`CMakeLists.txt`、`main.cpp` 默认 `1020×702` / 最小 `684×488` / 标题 `App-UIKit`、`win32_window.h/.cpp` 含 `ApplyMinimumTrackSize`、`flutter_window.h/.cpp`、`utils.h/.cpp`、`Runner.rc`、`resource.h`、`runner.exe.manifest`、`resources/app_icon.ico`）

---

### 阶段五：基于最新 `main` 的开源合规审查与四端编译验证

#### 5.1 GitHub 开源必要代码审查清单
提交/提 PR 前基于最新 `main` 逐项核查 `git diff main` 与 `git status`：
- [x] **无敏感凭证**：`application/lib/debug/generate_test_user_sig.dart` 中 `sdkAppId = 0`、`secretKey` / `userSig` / `effectLicense*` 为空；`room/example/lib/main.dart` 中 `_sdkAppId = 0`、`_secretKey = ''`。
- [x] **无内部工程与无关改动**：未带入 `atomic_uikit/flutter/room/` 下的 `.agents/`、`ci/`、`native_sdk/`、`room_kit_access/`，且未混入 Call 5.4.0 / `te_beauty_kit` / `testEnvironment` / `Info.plist` 横屏等非 Room 改动。
- [x] **无缓存与个人工程污染**：未引入 `.dart_tool/`、`build/`、`.idea/`、`*.iml`、`Pods/`、`xcuserdata/`、`ephemeral/`、个人 `DEVELOPMENT_TEAM` 或本机绝对路径。
- [x] **刷新锁文件与桌面注册文件**：在最新 `main` 基线上执行 `cd application && flutter pub get`，核对 `pubspec.lock`、`ios/Podfile.lock` 以及 `macos/Flutter/GeneratedPluginRegistrant.swift`、`windows/flutter/generated_plugin_registrant.cc`、`windows/flutter/generated_plugins.cmake` 与当前依赖树完全一致（零额外 diff）。
- [ ] **清理临时方案文档**：合入开源主分支前，确认是否将 `application/docs/room_migration_and_desktop_plan.md` 移出提交（避免将过程方案文档推送至开源仓库）。

#### 5.2 四端编译与回归测试矩阵
- [x] **静态分析与单测**：
  - `cd room && flutter pub get && flutter analyze`（0 error / 0 warning，仅 12 条 `deprecated_member_use` `info`）
  - `cd application && flutter pub get && flutter analyze && flutter test`（`No issues found!`，6/6 `All tests passed!`）
- [x] **Android 编译**：
  - `cd application && flutter build apk --debug --split-per-abi --target-platform android-arm64`（产出 `build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk`）
  - 验证点：RoomKit 前台服务 Manifest 合并正常，与最新 Live 5.4.0 / VoiceLounge 共存无冲突。
- [x] **iOS 编译**：
  - `cd application && flutter build ios --debug --no-codesign`（`pod install` + Xcode 构建产出 `build/ios/iphoneos/Runner.app`）
  - 验证点：`RoomKitScreenShare` 扩展与 SwiftPM/CocoaPods 双轨无 `Multiple commands produce` 冲突。
- [x] **macOS 编译**：
  - `cd application && flutter build macos --debug`（产出 `build/macos/Build/Products/Debug/app_uikit.app`）
  - 验证点：`atomic_x_core`、`tencent_cloud_chat_sdk`、`tencent_rtc_sdk`、`tencent_conference_uikit`、`file_selector_macos` 链接无冲突；运行登录直达 `RoomHomeView`。
- [ ] **Windows 编译（Windows 环境 / VS 2022 C++17）**：
  - `cd application && flutter build windows --debug`
  - 验证点：CMake 构建通过（关注 `jni` FFI 插件无报错）、窗口尺寸约束与 `Microsoft YaHei` 字体回退正常。
- [ ] **功能冒烟回归**：
  - 移动端：会议 Tab（快速/加入含密码/预约、进离房底栏显隐与切 Tab 锁定、深浅主题与语言同步、屏幕共享）+ 最新 Live / VoiceLounge / Chat / Mine 回归。
  - 桌面端（macOS / Windows）：登录 → 会议首页（`LocalPreView`、`ScheduleView`、建会/入会/预约、深浅主题与语言切换、屏幕共享、退出登录并重新登录验证单例重建）。

---

## 4. 风险与注意点

1. **macOS / Windows 下 `tencent_rtc_sdk`（由最新 `tencent_live_uikit` 5.4.0 引入）与 `atomic_x_core` 共存**：
   - 两者在桌面端均会注册原生插件，需在基于最新 `main` 的 `flutter build macos` 与 `flutter build windows` 阶段重新验证无符号或动态库冲突。
2. **本机平台覆盖限制**：
   - 当前 macOS 本机可直接完成 Android / iOS / macOS 三端编译验证；Windows 编译需在 Windows 机器（VS 2022 C++ 桌面开发 + CMake >= 3.14）或 Windows CI 上完成最终验收。
