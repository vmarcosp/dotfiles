---
name: notification
description: Show a requested local desktop notification on macOS or Linux.
user-invocable: true
disable-model-invocation: true
---

# Desktop notification

Run only when the user requests a desktop alert. If they specify a milestone, wait for that event.
Use a short title and a plain-text summary safe for a lock screen. Keep secrets and private logs out.

Resolve `SKILL_DIR` to the directory containing this file. Run the bundled Bash script.
Pass each value as a separate argument.

```bash
bash "$SKILL_DIR/scripts/notification" "Review ready" "All checks passed" --subtitle "Build" --tone info
```

- Use `info` by default and `alert` for blockers. macOS uses Glass or Basso. Linux uses low or critical urgency.
- Pass options before `--` when the title or message starts with a dash.
- macOS uses `osascript`. Linux prefers `omarchy-notification-send`, then `notify-send`.

A silent success means the desktop command accepted the request. A printed bell message means terminal fallback only.
If the command fails, report the error in chat. Keep working on the original task.
