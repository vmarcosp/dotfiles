"""Apply the selected HDMI profile only while CS2 has focus."""
import json
import os
import select
import signal
import socket
import subprocess
import sys
from contextlib import ExitStack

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


def sunset(setting, *values):
    reply = subprocess.check_output(
        ["hyprctl", "hyprsunset", setting, *values], text=True, timeout=3
    ).strip()
    if values and values != ("get",) and reply != "ok":
        raise RuntimeError(f"Hyprsunset rejected {setting}: {reply}")
    return reply


def stop_tint(process):
    process.terminate()
    try:
        process.wait(timeout=3)
    except subprocess.TimeoutExpired:
        process.kill()
        process.wait()


def apply_tint(cleanup, kelvin, gain):
    # Omarchy's night light may already own the compositor color matrix.
    try:
        temperature = sunset("temperature")
    except subprocess.CalledProcessError:
        if subprocess.run(["pgrep", "-x", "hyprsunset"], stdout=subprocess.DEVNULL).returncode == 0:
            raise RuntimeError("Hyprsunset is running but its socket is unavailable")
        process = subprocess.Popen(["hyprsunset", "-t", str(kelvin), "-g", str(gain)])
        cleanup.callback(stop_tint, process)
        return

    gamma = sunset("gamma")
    identity = sunset("identity", "get")
    if identity not in ("true", "false"):
        raise RuntimeError("Cannot determine Hyprsunset identity mode")
    # Setting a temperature clears identity mode. Restore identity last.
    cleanup.callback(sunset, "identity", identity)
    cleanup.callback(sunset, "temperature", temperature)
    sunset("temperature", str(kelvin))
    cleanup.callback(sunset, "gamma", gamma)
    sunset("gamma", str(gain))


def watch(parent, events, profile):
    level, kelvin, gain = profile
    active = False
    with ExitStack() as cleanup:
        while True:
            window = json.loads(subprocess.check_output(["hyprctl", "activewindow", "-j"], timeout=3))
            focused = window.get("class") in ("cs2", "steam_app_730")
            if focused and not active:
                apply_tint(cleanup, kelvin, gain)
                cleanup.callback(vibrance, 0)
                vibrance(level)
                active = True
            elif active and not focused:
                cleanup.close()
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


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, stop)
    runtime = os.environ["XDG_RUNTIME_DIR"]
    instance = os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
    profile = PROFILES.get(os.getenv("CS2_COLOR_PROFILE", "3"))
    if profile:
        with socket.socket(socket.AF_UNIX) as events:
            events.connect(f"{runtime}/hypr/{instance}/.socket2.sock")
            watch(os.pidfd_open(int(sys.argv[1])), events, profile)
