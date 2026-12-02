# NOTICE

## 与 AnLink 官方的关系

本仓库是**第三方兼容性补丁**，与 AnLink 作者无关，也未经其授权。

- AnLink（含 `AnLink.exe`、`an-link`、`ald.exe` 等）版权归 AnLink 作者所有。
- 本仓库**不包含** AnLink 官方安装包，也不分发完整安装目录。
- `release/AnLink-A14-Patch.exe` 内嵌的 `an-link` 是基于用户本机已安装的 AnLink 3.10 修改得到的衍生文件，
  仅包含使 AnLink 在 Android 14–16 上正常工作的必要改动：
    `ScreenEncoder`（虚拟显示）、`Device`/`wrappers/DisplayControl`/`wrappers/PowerOffTask`（息屏）、
    `Server`/`wrappers/ServiceManager`（输入注入）、`wrappers/WindowManager`（旋转）、
    `wrappers/ClipboardManager`（剪贴板）。

## 使用前提

使用本补丁前，你应当已经合法持有 AnLink 3.10。补丁不提供、不绕过任何授权机制，
也不修改 AnLink 的界面、付费/激活逻辑或联网行为。

## 来源与致谢

修复思路来自 scrcpy 上游（Genymobile/scrcpy）：

- issue #4467 — *Doesn't work after upgrading to Android 14*（Fixed in 2.3.1）
- issue #4656 / pull #4657 — 后续固件上的同类问题
- 实现参考：`server/src/main/java/com/genymobile/scrcpy/video/ScreenCapture.java`
- 息屏参考：`server/src/main/java/com/genymobile/scrcpy/device/Device.java`、
  `server/src/main/java/com/genymobile/scrcpy/wrappers/DisplayControl.java`

v1.4 的输入注入（system context 兜底）、旋转（`freezeRotation` 新签名自适应）、异步息屏
（`scheduleDisplayPowerOff` 的 200ms 延迟思路）同样参考 scrcpy 4.1 的对应实现。

scrcpy 以 Apache-2.0 许可发布。本仓库的 `DisplayControl`、`PowerOffTask` 等兼容包装类
是对其公开系统类加载、物理显示与电源 API 用法的 smali 适配；相关实现仍受 Apache-2.0 约束。

## 许可

本仓库中由本项目编写的代码（安装器、构建脚本、文档）以 MIT 发布，见 [LICENSE](LICENSE)。
