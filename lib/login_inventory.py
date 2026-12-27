"""Compare Omarchy login rules to launchers and currently open windows."""
import json
import os
from pathlib import Path
import re
import subprocess
import sys

profile = sys.argv[1]
if profile not in ("pc", "macbook"):
    sys.exit("Unknown Omarchy profile")

# Read the same table as Hyprland without running any startup commands.
rules = subprocess.check_output(
    ["lua", "-E", "-", profile],
    cwd=Path(__file__).resolve().parents[1] / "config/omarchy",
    input="""
package.loaded["hypr.machine"] = arg[1]
for _, app in ipairs(require("hypr.login")) do
  print(app.desktop, app.class, app.workspace)
end
""", text=True,
)
roots = [os.getenv("XDG_DATA_HOME") or Path.home() / ".local/share"]
roots.extend((os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":"))

try:
    clients = json.loads(subprocess.check_output(
        ["hyprctl", "-j", "clients"], stderr=subprocess.DEVNULL, timeout=4,
    ))
except (OSError, subprocess.SubprocessError, json.JSONDecodeError):
    clients = None

for rule in rules.splitlines():
    desktop, pattern, expected = rule.split("\t")
    found = any((Path(root) / "applications" / desktop).is_file() for root in roots if root)
    launcher = "found" if found else "missing"
    actual = "session unavailable"
    if clients is not None:
        workspaces = sorted({str(c["workspace"]["id"]) for c in clients
                             if re.search(pattern, c.get("initialClass") or "")})
        actual = ", ".join(workspaces) or "no matching window"
    print(f"{desktop}: launcher {launcher}, expected {expected}, now {actual}")
