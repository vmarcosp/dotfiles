# shellcheck shell=bash
# Playwright + Context7 on this machine only (never committed).
ensure_local_mcp() {
  python3 - "$@" <<'PY'
import json
from pathlib import Path

opencode_path = Path.home() / ".config" / "opencode" / "mcp.local.json"
opencode_path.parent.mkdir(parents=True, exist_ok=True)
opencode = {"$schema": "https://opencode.ai/config.json", "mcp": {}}
if opencode_path.is_symlink():
    raise SystemExit("Refusing to overwrite linked mcp.local.json")
if opencode_path.is_file():
    opencode = json.loads(opencode_path.read_text())
mcp = opencode.setdefault("mcp", {})
mcp.setdefault("playwright", {
    "type": "local",
    "command": ["npx", "-y", "@playwright/mcp@latest"],
    "enabled": True,
})
mcp.setdefault("context7", {
    "type": "remote",
    "url": "https://mcp.context7.com/mcp",
    "enabled": True,
    "headers": {"CONTEXT7_API_KEY": "{env:CONTEXT7_API_KEY}"},
})
opencode["$schema"] = "https://opencode.ai/config.json"
opencode_path.write_text(json.dumps(opencode, indent=2) + "\n")
opencode_path.chmod(0o600)
print(f"wrote {opencode_path}")
PY
}
