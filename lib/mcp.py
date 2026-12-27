"""Share the two approved Codex MCP definitions with Claude Code and OpenCode v2."""
import json
import os
from pathlib import Path
import sys
import tempfile

try:
    import tomllib
except ImportError:
    sys.exit("MCP configuration requires Python 3.11+ (Homebrew python on macOS).")

home = Path.home()
mode = sys.argv[1]
apply = mode == "--mcp"
if mode not in ("--mcp", "--check-mcp", "--inventory"):
    sys.exit("Unknown MCP mode")
os.umask(0o077)
source = Path(__file__).resolve().parents[1] / "config/shared/codex/config.toml"
servers = tomllib.loads(source.read_text())["mcp_servers"]
pw = servers["playwright"]
ctx = servers["context7"]
url = ctx["url"]
headers = ctx["env_http_headers"]
if url != "https://mcp.context7.com/mcp" or headers != {"CONTEXT7_API_KEY": "CONTEXT7_API_KEY"}:
    sys.exit("Unexpected Context7 endpoint or header. Check the shared definition.")
command = [pw["command"], *pw["args"]]
claude = {
    "playwright": {"type": "stdio", "command": command[0], "args": command[1:]},
    "context7": {"type": "http", "url": url,
                 "headers": {k: "${" + v + ":-}" for k, v in headers.items()}},
}
opencode = {
    "playwright": {"type": "local", "command": command},
    "context7": {"type": "remote", "url": url, "oauth": False,
                 "headers": {k: "{env:" + v + "}" for k, v in headers.items()}},
}
legacy = {
    "playwright": {"type": "local", "command": command[:3], "enabled": True},
    "context7": {k: v for k, v in opencode["context7"].items() if k != "oauth"} | {"enabled": True},
}
changes = []
issues = []


def load(path):
    if path.is_symlink():
        sys.exit(f"Refusing linked MCP state: {path}")
    original = path.read_bytes() if path.exists() else None
    data = json.loads(original) if original is not None else {}
    changes.append((path, original, data))
    return data


def merge(agent, current, expected):
    for name, entry in expected.items():
        status = "ok"
        if name not in current:
            if apply:
                current[name] = entry
                status = "add"
            else:
                status = "missing"
        elif current[name] != entry:
            status = "local override preserved"
        print(f"{agent}/{name}: {status}")
        if status not in ("ok", "add"):
            issues.append(name)


def save(path, original, data):
    if original is not None and json.loads(original) == data:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        tmp.write((json.dumps(data, indent=2, ensure_ascii=False) + "\n").encode())
    pending = Path(tmp.name)
    try:
        if path.is_symlink() or (path.read_bytes() if path.exists() else None) != original:
            sys.exit(f"File changed during setup: {path}. Retry.")
        if original is not None:
            backup = Path(tempfile.mkdtemp(prefix=path.name + ".bak.dotfiles.", dir=path.parent))
            (backup / path.name).write_bytes(original)
        os.replace(pending, path)
    finally:
        pending.unlink(missing_ok=True)


codex = Path(os.environ.get("CODEX_HOME") or home / ".codex") / "config.toml"
if codex.resolve() != source:
    issues.append("codex")
    print("Codex: expected the shared config link. Check ./install.sh --links.")
else:
    print("Codex/playwright: ok\nCodex/context7: ok")

claude_dir = os.environ.get("CLAUDE_CONFIG_DIR")
claude_file = Path(claude_dir) / ".claude.json" if claude_dir else home / ".claude.json"
merge("Claude", load(claude_file).setdefault("mcpServers", {}), claude)
overlay = home / ".config/opencode/mcp.local.json"
if os.getenv("OPENCODE_CONFIG") and Path(os.environ["OPENCODE_CONFIG"]) != overlay:
    issues.append("OPENCODE_CONFIG")
    print("OpenCode: custom OPENCODE_CONFIG preserved")
else:
    data = load(overlay)
    data.setdefault("$schema", "https://opencode.ai/config.json")
    mcp = data.setdefault("mcp", {})
    entries = mcp.setdefault("servers", {})
    for name, old in legacy.items():
        if name not in mcp:
            continue
        if mcp[name] != old:
            issues.append(name)
            print(f"OpenCode/{name}: legacy override preserved")
            opencode.pop(name)
        elif apply:
            del mcp[name]
        else:
            issues.append(name)
            print(f"OpenCode/{name}: legacy entry")
    merge("OpenCode", entries, opencode)

if apply:
    for change in changes:
        save(*change)
print("CONTEXT7_API_KEY:", "present" if os.getenv("CONTEXT7_API_KEY") else "absent in this shell")
if mode == "--check-mcp" and issues:
    sys.exit(1)
