# AnLink Android 14–16 / HyperOS 兼容补丁

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![Platform: Windows](https://img.shields.io/badge/platform-Windows-0078D6)
![Android: 14–16](https://img.shields.io/badge/Android-14%20%2F%2015%20%2F%2016-3DDC84)
![Version: v1.4](https://img.shields.io/badge/patch-v1.4-blue)

> 让 **AnLink 3.10**（2022 年停更的最后一版）重新在 **Android 14 / 15 / 16**（含 **HyperOS 2/3、
Flyme 等**厂商 ROM）上完整可用：投屏、触控/键鼠输入、剪贴板同步、旋转与息屏控制。

> 本项目fork来自：https://github.com/sannkyu831/anlink-a14-patch
> 现状：AnLink 官方 2022-05 之后未再更新，内置手机端服务端停留在 scrcpy 1.25 水平。
> Android 14 起连续移除/改动了它反射依赖的一批内部 API，于是新手机上「能连上、但黑屏 /
> 能看不能控 / 息屏旋转失效」。上游 scrcpy 早已修复同类问题，但 AnLink 是私有 fork
> （包名改成 `ink.anl`），无法直接换用新版 server —— 所以有了这个 smali 字节码补丁。

## 症状与对应修复

| 现象 | 根因 | 修复 |
|---|---|---|
| 连上但黑屏 / 一直转圈 | Android 14 移除 `SurfaceControl` 虚拟显示事务 API | v1.2：改走 `DisplayManager.createVirtualDisplay` |
| 有画面但点击/滑动无反应 | Android 14+ `InputManager.getInstance()` 依赖 `currentApplication()`，app_process 下为 null → NPE | **v1.4：主线程伪造 Application + system context 兜底** |
| 息屏按钮无效 | 补丁 v1.2 硬加载魅族专有类，其它 ROM 上 `ClassNotFoundException` → 整条息屏链路报废 | **v1.4：该类改为可选加载，回退 AOSP `DisplayControl`** |
| 旋转按钮无效 | Android 14+ `freezeRotation`/`thawRotation` 增加签名加了 `displayId` 参数，老反射必然 `NoSuchMethodException` | **v1.4：新旧签名两级自适应** |
| 电脑↔手机剪贴板乱码/失效 | Android 14+ `IClipboard` 各方法签名新增 `AttributionSource` 等参数 | **v1.4：按参数个数自适应调用** |
| 点击「息屏」后投屏画面冻结 | 息屏走物理面板电源，不暂停主显示渲染 | v1.2 语义，与 scrcpy 一致 |

## 真机验证矩阵（v1.4）

| 功能 | 验证方式 | 结果 |
|---|---|---|
| 投屏画面 | 1080p H.264 流正常出虚拟屏 `DisplayManager` 通道 | ✅ |
| 触摸点击 / 滑动 | 协议注入 `TYPE=2` 滑动，成功拉下通知栏（`mExpandedPanel=NotificationShade`） | ✅ |
| 按键 | 注入 HOME 键，前台由支付宝切回 Launcher | ✅ |
| 息屏 / 亮屏 | 注入 `TYPE_SET_SCREEN_POWER_MODE`，`Device screen turned off/on` | ✅ |
| 旋转 | 注入 `TYPE_ROTATE_DEVICE`，`Device rotation requested: landscape` | ✅ |
| 服务端日志 | 全流程无 `NoSuchMethodException` / `AssertionError` / JNI abort | ✅ |

测试设备：Xiaomi 13（fuxi），HyperOS 3.0.306（Android 16 / SDK 36）；另有 Flyme（Android 15）
真机验证过 v1.2 的息屏路径。测试方法与判定见 [test/](test/) 脚本和 [docs/verification.md](docs/verification.md)。

## 使用

### 方式一：补丁安装器（推荐）

1. 下载 [`AnLink-A14-Patch.exe`](../../releases/latest) → 双击 → 点「安装补丁」
2. 安装器会：自动定位 AnLink → 备份官方 `an-link` 为 `an-link.orig-310` → 写入补丁版 → 可一键「还原官方版本」

### 方式二：手动替换

1. 关闭 AnLink
2. 备份安装目录里的 `an-link`
3. 用 [Release](../../releases/latest) 附件的同名文件覆盖
4. 启动 AnLink

> 只改这一个文件。`an-link` 是手机端 dex 容器（zip，内含 `classes.dex`）。
> 桌面端 `AnLink.exe`、`ald.exe` 不做任何修改，不联网、不收集数据。

### 修复「USB 调试（安全设置）」

若日志出现 `INJECT_EVENTS permission`，需在手机开发者选项里开启
**「USB 调试（安全设置）」** 并重启手机（MIUI/HyperOS 对触控注入的额外要求）。

## 修复原理速要

每处修复都以「老系统走原路径、新系统走新路径、全链路 try-catch 兜底」为原则，
`SDK_INT < 34` 行设备行为与原版一致：

| # | 补丁片段 | 改动 |
|---|---|---|
| 01–05 | `ScreenEncoder` 虚拟屏 | SDK 34+ 返回 null 触发 `DisplayManager.createVirtualDisplay` 分流；`createDisplayLegacy` 保留原实现；异常回退 SurfaceControl 老路径 |
| **06, 08, 14** | `Device.setScreenPowerMode` + `wrappers/PowerOffTask` | 优先 `SurfaceControl.getPhysicalDisplayIds`；不可用则走 DisplayControl。**v1.4：电源调用改为独立线程延迟 200ms 执行**（scrcpy `scheduleDisplayPowerOff` 同款思路），修复 HyperOS 3.0 上与编码线程竞态导致的 native SIGSEGV |
| **07** | `wrappers/DisplayControl` | **v1.4：`DeviceControlService`（魅族）改为可选加载，缺失时直接用 AOSP `display.DisplayControl` 类**；`SYSTEMSERVERCLASSPATH` 完整保留厂商 jar |
| **09** | `ServiceManager.getInputManager` | **v1.4：先试 `InputManager.getInstance()`；失败用 system context `getSystemService("input")`** |
| **10–11** | `Server.main` / `streamScreen` | **v1.4：主线程在所有工作线程启动前 `prepareMainLooper()` + `fillAppInfo()`**，伪造 Application，消除注入线程 `Looper.prepare()` 崩溃；`streamScreen` 不再重复建 Looper |
| 12 | `wrappers/ClipboardManager` | `IClipboard` 新旧签名按参数个数自适应 |
| **13** | `wrappers/WindowManager` | **v1.4：`freezeRotation(displayId, rotation)` / `thawRotation(displayId)` 新签名自适应，displayId 固定 0**；`getRotation`→`getDefaultDisplayRotation` 兜底保持原样 |

细节与调用链分析见：
[根因分析](docs/root-cause.md) · [补丁差异](docs/patch-diff.md) · [验证记录](docs/verification.md)

## 自己构建

```powershell
# 从本机已安装的 AnLink 3.10 构建（推荐从官方 an-link 出发，避免叠加旧补丁）
.\build\build.ps1

# 指定 AnLink 目录 / 输出目录
.\build\build.ps1 -AnLinkDir 'D:\Tools\Anlink' -OutDir .\release
```

流程：解出 `an-link` 的 `classes.dex` → baksmali 2.5.2 反汇编 →
[`patch/apply-patch.ps1`](patch/apply-patch.ps1) 打补丁 → smali 重新汇编 →
打回 zip → `csc` 编译安装器（内嵌 `an-link` payload）。

工具链（JDK 17、baksmali/smali 2.5.2 等）由脚本自动下载到 `build/.tools`（已 gitignore）。
产物在 `release/`：`an-link` + `AnLink-A14-Patch.exe` + `SHA256.txt`。

### 仓库结构

```
build/     build.ps1                  一键构建（工具链自动下载）
patch/     01–14*.smali               smali 补丁片段
           apply-patch.ps1            应用全部补丁（可重复运行，幂等）
           apply-rotation.ps1         旋转补丁（字段 + 4 方法替换）
installer/ AnLinkA14Setup.cs          WinForms 安装器（定位/备份/还原/日志）
test/      anlink_protocol_test.py    独立桌面端模拟器，按控制消息逐项验证
docs/      root-cause / patch-diff / verification（v1.2 记录在 verification-v12.md）
release/   构建产物（exe/an-link 走 GitHub Releases，SHA256.txt 入库）
```

## 已知限制

- AnLink 已停更，未来 Android 大版本再改动相关 API，需要再做一次字节码适配
- 息屏走「物理面板电源」语义（与 scrcpy 一致）：`dumpsys display` 的 `mScreenState` 仍为 ON，属预期
- 二级显示 / 折叠屏的旋转仅处理默认屏（`displayId=0`）
- 仅兼容 AnLink 3.10（其它版本未验证）

## 参考

- scrcpy issue #4467 — *Doesn't work after upgrading to Android 14*（rom1v: Fixed in 2.3.1）
- 上游实现：`ScreenCapture.java`、`Device/Device.java`、`wrappers/{DisplayControl,InputManager,WindowManager}.java`
- 魅族路径提示：Flyme 将 `DeviceControlService` 放在 `service-flyme.jar`（v1.2 引入，v1.4 改为可选）

## 许可

补丁代码以 MIT 发布（[LICENSE](LICENSE)）；`DisplayControl` 适配自 scrcpy（Apache-2.0）。
AnLink 本体版权归其作者所有，本仓库不包含任何官方安装包，详见 [NOTICE.md](NOTICE.md)。
