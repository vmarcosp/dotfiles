"""Apply the selected HDMI profile only while CS2 has focus."""
import json
import os
import select
import signal
import socket
import subprocess
import sys

# NVIDIA vibrance, color temperature (K), Hyprsunset gain (%).
PROFILES = {
    "1": (358, 6000, 100),
    "2": (512, 6400, 100),
    "3": (410, 5300, 98),
    "4": (461, 5800, 85),
    "5": (512, 4450, 82),
}


def vibrance(value):
    subprocess.run(
        ["uvx", "--from", "nvibrant==1.3.1", "nvibrant", str(value)],
        check=True, timeout=10, stdout=subprocess.DEVNULL,
    )


def stop(*_):
    raise SystemExit


def watch(parent, events, profile):
    level, kelvin, gain = profile
    active = False
    tint = None
    try:
        while True:
            window = json.loads(subprocess.check_output(["hyprctl", "activewindow", "-j"]))
            focused = window.get("class") in ("cs2", "steam_app_730")
            if focused and not active:
                active = True
                vibrance(level)
                tint = subprocess.Popen(["hyprsunset", "-t", str(kelvin), "-g", str(gain)])
            elif active and not focused:
                tint.terminate()
                tint.wait()
                vibrance(0)
                active = False
            while True:
                ready, _, _ = select.select([parent, events], [], [])
                if parent in ready:
                    return
                data = events.recv(65536)
                if not data:
                    return
                if b"activewindow" in data or b"workspace>>" in data:
                    break
    finally:
        if tint is not None and tint.poll() is None:
            tint.terminate()
            tint.wait()
        if active:
            vibrance(0)


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, stop)
    runtime = os.environ["XDG_RUNTIME_DIR"]
    instance = os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
    profile = PROFILES.get(os.getenv("CS2_COLOR_PROFILE", "1"))
    if profile:
        with socket.socket(socket.AF_UNIX) as events:
            events.connect(f"{runtime}/hypr/{instance}/.socket2.sock")
            watch(os.pidfd_open(int(sys.argv[1])), events, profile)
