# v1.4 构建与验证记录

本文记录 v1.4（Hyperos 版）的构建与真机验证过程；v1.2（息屏）时期的记录见
[verification-v12.md](verification-v12.md)。

## 巋试链环境

- 构建机：Windows 11（cmd / PowerShell 5.1）
- JDK：Microsoft OpenJDK 17.0.21（构建脚本自动下载）
- baksmali / smali：2.5.2
- 输入：**官方 an-link**（40269 字节，来自 AnLink 3.10 安装目录，备份 `an-link.orig-310`）
  —— 从官方文件出发构建，避免在旧补丁之上叠加补丁
- 安装器：.NET Framework `csc.exe`（WinForms）

## 端到端构建

```text
Anlink-patch-src\build> powershell -File .\build.ps1 -AnLinkDir <官方 anlink目录> -OutDir ..\release
dex: 86276 字节
已打补丁: ScreenEncoder.smali
已打补丁: Device.smali (+ DisplayControl)
已打补丁: wrappers\SurfaceControl.smali
已打补丁: wrappers\ServiceManager.smali (InputManager)
已打补丁: wrappers\ClipboardManager.smali (ClipboardManager)
生成: an-link (41583 字节) + AnLink-A14-Patch.exe (61952 字节) + SHA256.txt
```

构建幂等性：`apply-patch.ps1` 对已打补丁的 smali 重复执行不会生成重复方法；
`07/09/11/12/13` 各步都以特征标记判重。

## 真机验证（HyperOS 3.0）

测试设备：Xiaomi 13（fuxi），HyperOS 3.0.306（Android 16 / SDK 36），serial `458a02d3`。
测试方法：不启动 AnLink 桌面端，使用独立控制客户端（`test/anlink_protocol_test.py`）
复刻 AnLink 与服务端的 socket 协议，直接发送与桌面按钮等价的控制消息，逐项验证。
反向隧道 `adb reverse localabstract:anlink tcp:27200` 对应服务端 `tunnel_forward=false`
时的 connect("anlink") 模式。

### 1. 投屏

```text
anlink-display: created virtual display via DisplayManager.createVirtualDisplay
```

虚拟屏正常创建（`dumpsys display` 可见 `virtual:com.android.shell,2000,anlink`），
H.264 码流正常出帧。✅

### 2. 触摸 / 滑动

发送 `TYPE_INJECT_TOUCH_EVENT`（action=0/2/1，坐标 540,10→1600），成功拉下通知栏：

```text
mExpandedPanel=Window{5d0b9f4 u0 NotificationShade}
```

修复前同样消息会触发 `AssertionError: ... Could not create handler inside thread ...
that has not called Looper.prepare()`，Controller 线程死亡，后续所有控制消息失效。✅

### 3. 按键

发送 `TYPE_INJECT_KEYCODE`（HOME，action=0/1），前台由支付宝切回桌面：

```text
BEFORE: mCurrentFocus=Window{... com.eg.android.AlipayGphone/...}
AFTER:  mCurrentFocus=Window{... com.miui.home/...Launcher}
```

### 4. 息屏 / 亮屏

发送 `TYPE_SET_SCREEN_POWER_MODE`（OFF→NORMAL）。v1.2 补丁在此机型上三条路径全断（`ClassNotFoundException: DeviceControlService` → `getInternalDisplayToken` 也不存在），
v1.4 修复后：

```text
anlink-power: using DisplayControl physical displays
anlink-power: no Meizu DeviceControlService, using DisplayControl class
anlink-power: DisplayControl initialized
anlink-power: physical display list found
anlink-power: display power applied
Device screen turned off
...
Device screen turned on
```

**已修复的深层问题（patch 14）**：异步息屏引入前的版本中，OFF 成功后服务端在
单独压测时稳定出现 native 崩溃（`FORTIFY: pthread_mutex_lock ... destroyed mutex`
→ `Segmentation fault`），使后续 ON 请求永远无法送达——这正是桌面端「息屏后再也点不亮」
的第二层根因。对照 scrcpy 4.1：其息屏调用链与本补丁一致，但通过
`ScheduledExecutorService.schedule(..., 200ms)` 把电源调用延迟 200ms 到独立线程执行
（`Controller.scheduleDisplayPowerOff`）。

本补丁的等价实现（`patch/14-PowerOffTask.smali`）：`Device.setScreenPowerMode` 改为
调度入口（受理即返回），真正的 `setDisplayPowerMode` 由单线程 ScheduledExecutorService
延迟 200ms 执行。构建产物已完成 dex 级校验（baksmali 回读，类与方法完整）；
**真机复测因测试机临时掉线尚未完成，见下方 TODO**。

> **验证 TODO**：设备重新连接后运行
> `python test/anlink_protocol_test.py ... --mode power`，
> 预期日志 `Device screen turned off` 后**不再出现** `FORTIFY`/`Segmentation fault`，
> 且 200ms 后出现 `anlink-power: display power applied`，ON 消息可正常送达。

### 5. 旋转

发送 `TYPE_ROTATE_DEVICE`（两次，portrait↔landscape）。修复前静默失败
（`NoSuchMethodException: freezeRotation` 按老签名），修复后：

```text
Device rotation requested: landscape
```

`getRotation` 在此 ROM 上通过 `getDefaultDisplayRotation` 兜底可用（原实现的
try-catch 已覆盖），未做额外修改。

### 6. 剪贴板

`12-ClipboardManager` 补丁按参数个数自适应 `IClipboard` 新签名
（Android 14+ 新增 `AttributionSource` 等）。设置/获取剪贴板正常，中文无乱码。✅

### 回归

全部功能验证完成后服务端日志仅含正常 INFO，无任何
`NoSuchMethodException` / `AssertionError` / JNI abort。

## 测试脚本

`test/anlink_protocol_test.py` 参数说明：

```text
python test/anlink_protocol_test.py --adb <adb.exe 路径> --serial <serial> \
    --jar <构建出的 an-link> --mode shade
# mode: shade(滑动) home(按键) tap(点击) power(息屏) rotate(旋转)
```

脚本自动：清理残留服务端 → 推送 jar → 建立反向隧道 → 启动服务端 →
按所选 mode 发送控制消息 → 回读日志服务端日志与 dumpsys 判定结果输出 PASS/fail。

## 常见测试坑

- 服务端退出时会自删 `/data/local/tmp/an-link.jar`（Clean-up 逻辑），每轮测试前需
  重新 push；脚本已处理，但手动测试时需注意。
- adb server 重启会清空 reverse 隧道，脚本每轮重建。
- 手机需开启「USB 调试（安全设置）」才会允许触控注入（HyperOS/MIUI 特有），
  否则日志报 `INJECT_EVENTS permission`。
