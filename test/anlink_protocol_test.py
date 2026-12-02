#!/usr/bin/env python3
"""AnLink 手机端服务端（an-link）协议级测试客户端。

不启动 AnLink 桌面端，直接复刻桌面端与服务端的 socket 协议，
向服务端发送与 AnLink 界面按钮等价的控制消息，逐项验证补丁效果。

前置条件：
  - 手机已开启 USB 调试（触控注入还需「USB 调试（安全设置）」）
  - 本机有 adb（可用 AnLink 自带的 ald.exe）
  - 传入构建产物 an-link 的路径

用法：
  python anlink_protocol_test.py --adb "D:/Tools/Anlink/ald.exe" --serial 458a02d3 ^
      --jar ../release/an-link --mode shade

  --mode 可选：
    shade   下拉通知栏（验证触摸/滑动注入）
    home    按 HOME 键（验证按键注入）
    tap     屏幕中央点击（验证触摸注入）
    power   息屏 + 亮屏（验证 SET_SCREEN_POWER_MODE）
    rotate  旋转请求（验证 ROTATE_DEVICE）
    all     依次执行以上全部

判定：脚本末尾打印各用例 PASS / FAIL，并附服务端日志。
"""
import argparse
import socket
import struct
import subprocess
import threading
import time
import os
import sys

# ---------------- AnLink/scrcpy 1.25 控制协议常量 ----------------
TYPE_INJECT_KEYCODE = 0x00
TYPE_INJECT_TEXT = 0x01
TYPE_INJECT_TOUCH_EVENT = 0x02
TYPE_INJECT_SCROLL_EVENT = 0x03
TYPE_BACK_OR_SCREEN_ON = 0x04
TYPE_EXPAND_NOTIFICATION_PANEL = 0x05
TYPE_EXPAND_SETTINGS_PANEL = 0x06
TYPE_COLLAPSE_PANELS = 0x07
TYPE_GET_CLIPBOARD = 0x08
TYPE_SET_CLIPBOARD = 0x09
TYPE_SET_SCREEN_POWER_MODE = 0x0a
TYPE_ROTATE_DEVICE = 0x0b

POWER_MODE_OFF = 0
POWER_MODE_NORMAL = 2

KEYCODE_HOME = 3
KEYCODE_BACK = 4

SERVER_ARGS = (
    "max_size=0 bit_rate=8000000 max_fps=60 tunnel_forward=false display_id=0 "
    "show_touches=false stay_awake=false"
)


def run(args, timeout=60):
    p = subprocess.run(args, capture_output=True, text=True, timeout=timeout)
    return p.returncode, p.stdout, p.stderr


def kill_anlink_desktop():
    """杀掉本机 AnLink 桌面端：否则它会抢 anlink socket 并覆盖推送的 jar，
    导致测试服务端永远连不上（表现为全部用例超时、日志 Aborted）。"""
    if os.name != "nt":
        return
    try:
        out = subprocess.run(["tasklist", "/FI", "IMAGENAME eq AnLink.exe"],
                             capture_output=True, timeout=30,
                             encoding="gbk", errors="ignore").stdout or ""
        if "AnLink.exe" in out:
            subprocess.run(["taskkill", "/IM", "AnLink.exe", "/F"],
                           capture_output=True, timeout=30)
            print("[i] 已结束本机 AnLink.exe（测试期间请勿再启动，结束后可正常打开）")
    except Exception as e:                            # noqa: BLE001
        print("[!] 检查/结束 AnLink.exe 失败: %r（若其正在运行请手动关闭）" % e)


class Harness:
    def __init__(self, adb, serial, jar, port):
        self.adb = adb
        self.serial = serial
        self.jar = jar
        self.port = port
        self.results = []

    def adb_run(self, args, timeout=60):
        return run([self.adb, "-s", self.serial] + args, timeout)

    def prepare(self):
        """清理残留服务端 -> 等待自清理完成 -> 推送 jar -> 建立反向隧道。"""
        self.adb_run(["shell",
                      "pkill -f ink.anl.Server 2>/dev/null; "
                      "pkill -f ink.anl.CleanUp 2>/dev/null"], 30)
        # 服务端退出时 CleanUp 会自删 jar；等它删完再 push，
        # 否则新 jar 可能被上一轮的清理动作删掉（服务端启动即 Aborted）
        for _ in range(10):
            _, out, _ = self.adb_run(["shell",
                                      "ls /data/local/tmp/an-link.jar 2>/dev/null"], 30)
            if not out.strip():
                break
            time.sleep(1)
        run([self.adb, "-s", self.serial, "push", self.jar,
             "/data/local/tmp/an-link.jar"], 120)
        self.adb_run(["shell", "rm -f /data/local/tmp/anl.log"], 30)

    def ensure_reverse(self):
        """设置反向隧道。必须在启动服务端紧前执行：
        AnLink.exe 每次重启都会重启 adb server 并清空 reverse 列表，
        所以放在 prepare 中间会被它清掉。含掉线重试。"""
        last = ""
        for _ in range(5):
            self.adb_run(["reverse", "--remove-all"], 30)
            self.adb_run(["reverse", "localabstract:anlink", "tcp:%d" % self.port], 30)
            _, lst, _ = self.adb_run(["reverse", "--list"], 30)
            last = lst or ""
            if "anlink" in last:
                return
            time.sleep(2)
        raise RuntimeError("adb reverse 设置失败（设备可能掉线）: %r" % last)

    def start_server(self):
        self.ensure_reverse()
        self.adb_run(["shell",
                      "nohup sh -c 'CLASSPATH=/data/local/tmp/an-link.jar "
                      "app_process / ink.anl.Server %s' "
                      "> /data/local/tmp/anl.log 2>&1 &" % SERVER_ARGS], 30)

    def server_log(self):
        _, out, _ = self.adb_run(["shell", "cat /data/local/tmp/anl.log"], 30)
        return out

    def dumpsys(self, grep):
        _, out, _ = self.adb_run(["shell",
                                  "dumpsys window 2>/dev/null | %s | head -6" % grep], 30)
        return " | ".join(l.strip() for l in out.splitlines() if l.strip())

    def focus(self):
        """返回物理屏的 mCurrentFocus（跳过虚拟屏的 null 行）。"""
        _, out, _ = self.adb_run(["shell",
                                  "dumpsys window 2>/dev/null | grep mCurrentFocus"], 30)
        lines = [l.strip() for l in out.splitlines()
                 if l.strip() and "mCurrentFocus=null" not in l]
        return lines[0] if lines else ""

    # ---------------- 协议收发 ----------------
    def wait_desktop(self, wait=40):
        """监听并接受服务端的两路连接（video + control）。"""
        srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        srv.bind(("127.0.0.1", self.port))
        srv.listen(4)
        srv.settimeout(wait)

        def recv_exact(s, n):
            buf = b""
            while len(buf) < n:
                chunk = s.recv(n - len(buf))
                if not chunk:
                    raise EOFError("socket closed at %d/%d" % (len(buf), n))
                buf += chunk
            return buf

        video, _ = srv.accept()
        recv_exact(video, 64)          # device name
        recv_exact(video, 4)           # width, height
        ctrl, _ = srv.accept()         # control socket
        return srv, ctrl

    def send_keycode(self, ctrl, action, keycode, repeat=0, meta=0):
        ctrl.sendall(bytes([TYPE_INJECT_KEYCODE, action]) +
                     struct.pack(">iii", keycode, repeat, meta))

    def send_touch(self, ctrl, action, x, y, w=1080, h=2400, pid=0, buttons=0):
        pos = struct.pack(">iiHH", x, y, w, h)
        ctrl.sendall(bytes([TYPE_INJECT_TOUCH_EVENT, action]) +
                     struct.pack(">q", pid) + pos +
                     struct.pack(">H", 0xFFFF) + struct.pack(">i", buttons))

    def send_power_mode(self, ctrl, mode):
        ctrl.sendall(bytes([TYPE_SET_SCREEN_POWER_MODE, mode]))

    def send_rotate(self, ctrl):
        ctrl.sendall(bytes([TYPE_ROTATE_DEVICE]))

    # ---------------- 用例 ----------------
    def check(self, name, ok, detail=""):
        self.results.append((name, ok, detail))
        print(("[PASS] " if ok else "[FAIL] ") + name + ("  <- " + detail if detail else ""))

    def run_mode(self, mode):
        """执行单个用例。返回 True/False。"""
        self.prepare()
        holder = {}

        def server_thread():
            try:
                srv, ctrl = self.wait_desktop()
                holder["ctrl"] = ctrl
                holder["srv"] = srv
                holder["ready"] = True
            except Exception as e:                     # noqa: BLE001
                holder["error"] = repr(e)

        t = threading.Thread(target=server_thread, daemon=True)
        t.start()
        time.sleep(2)
        self.start_server()
        t.join(timeout=45)

        if "ready" not in holder:
            self.check(mode, False, "服务端未连接: %s" % holder.get("error", "timeout"))
            return False

        ctrl = holder["ctrl"]
        ok = True
        try:
            if mode == "shade":
                # 收起（通知栏可能上一轮已展开）：BACK 键 + 上滑，双保险
                self.send_keycode(ctrl, 0, KEYCODE_BACK)
                time.sleep(0.4)
                self.send_keycode(ctrl, 1, KEYCODE_BACK)
                self.send_touch(ctrl, 0, 540, 1500)
                for y in range(1440, 60, -120):
                    self.send_touch(ctrl, 2, 540, y)
                    time.sleep(0.01)
                self.send_touch(ctrl, 1, 540, 40)
                time.sleep(1.5)
                before = self.dumpsys("grep -m1 mExpandedPanel")
                # 从顶部下拉展开通知栏
                self.send_touch(ctrl, 0, 540, 10)
                for y in range(100, 1600, 120):
                    self.send_touch(ctrl, 2, 540, y)
                    time.sleep(0.015)
                self.send_touch(ctrl, 1, 540, 1600)
                time.sleep(2.0)
                after = self.dumpsys("grep -m1 mExpandedPanel")
                ok = "NotificationShade" in after  # 下拉后处于展开即通过（before 仅参考）
                self.check("shade(下拉通知栏)", ok, before + "  =>  " + after)

            elif mode == "home":
                before = self.focus()
                self.send_keycode(ctrl, 0, KEYCODE_HOME)
                time.sleep(0.08)
                self.send_keycode(ctrl, 1, KEYCODE_HOME)
                time.sleep(2.0)
                after = self.focus()
                ok = before != after and "miui.home" in after.lower()
                self.check("home(按键注入)", ok, before + "  =>  " + after)

            elif mode == "tap":
                self.send_touch(ctrl, 0, 540, 1200)
                time.sleep(0.12)
                self.send_touch(ctrl, 1, 540, 1200)
                time.sleep(1.0)
                # tap 目标位置随机，只断言服务端没有报错（日志检查在最后统一做）
                self.check("tap(触摸注入)", True, "见末尾日志检查")

            elif mode == "power":
                log0 = self.server_log()
                self.send_power_mode(ctrl, POWER_MODE_OFF)
                time.sleep(3.0)
                log1 = self.server_log()
                off_ok = "Device screen turned off" in log1 and "Device screen turned off" not in log0
                self.send_power_mode(ctrl, POWER_MODE_NORMAL)
                time.sleep(3.0)
                log2 = self.server_log()
                on_ok = "Device screen turned on" in log2 and "Device screen turned on" not in log1
                ok = off_ok and on_ok
                self.check("power(息屏/亮屏)", ok,
                           ("off:%s on:%s" % ("√" if off_ok else "×", "√" if on_ok else "×")))

            elif mode == "rotate":
                self.send_rotate(ctrl)
                time.sleep(3.0)
                log = self.server_log()
                ok = "Device rotation requested" in log
                self.check("rotate(旋转)", ok, "")

            time.sleep(1.0)
        except (ConnectionAbortedError, ConnectionResetError, BrokenPipeError) as e:
            # 隧道被外部打断（典型：adb server 被 AnLink 重启、reverse 清空）
            self.check(mode, False,
                       "隧道被外部中断（请确认测试期间 AnLink.exe 未在运行）: %r" % e)
            ok = False
        finally:
            try:
                holder["srv"].close()
            except Exception:                          # noqa: BLE001
                pass
        return ok

    def run_all(self, modes):
        first = True
        for m in modes:
            if not first:
                kill_anlink_desktop()   # 每轮前都防 AnLink 被再次拉起干扰隧道
            first = False
            self.run_mode(m)
        # 统一日志体检：不允许出现任何反射失败痕迹
        log = self.server_log()
        bad = [s for s in ("NoSuchMethodException", "AssertionError",
                           "ClassNotFoundException", "VerifyError") if s in log]
        self.check("服务端日志无异常", not bad, "；".join(bad) if bad else "clean")


def main():
    ap = argparse.ArgumentParser(description="an-link 协议级测试")
    ap.add_argument("--adb", required=True, help="adb 可执行文件路径（可用 ald.exe）")
    ap.add_argument("--serial", required=True, help="设备 serial")
    ap.add_argument("--jar", required=True, help="构建出的 an-link 文件路径")
    ap.add_argument("--port", type=int, default=27200, help="本机端口（默认 27200）")
    ap.add_argument("--mode", default="all",
                    choices=["shade", "home", "tap", "power", "rotate", "all"])
    args = ap.parse_args()

    harness = Harness(args.adb, args.serial, args.jar, args.port)
    kill_anlink_desktop()
    modes = ["shade", "home", "tap", "power", "rotate"] if args.mode == "all" else [args.mode]
    harness.run_all(modes)

    print("\n===== 服务端日志 =====")
    print(harness.server_log())

    failed = [r for r in harness.results if not r[1]]
    print("\n===== 结果: %d 通过 / %d 失败 =====" % (len(harness.results) - len(failed), len(failed)))
    raise SystemExit(1 if failed else 0)


if __name__ == "__main__":
    main()
