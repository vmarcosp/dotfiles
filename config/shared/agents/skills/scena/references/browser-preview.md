# Open the served review in a browser tool

Use a browser tool on the same host and account as Scena. Open the authorized
HTTP review or board URL on `127.0.0.1`. Browser tools can reject `file://` navigation.
Read the redirect destination from the private launcher that `scena open` or `scena board open` just
printed. Set `launcher_url` to that `file://` URL and capture the output privately.

```sh
review_url=$(node --input-type=module - "$launcher_url" <<'NODE'
import { readFileSync } from 'node:fs'

const launcher = readFileSync(new URL(process.argv[2]), 'utf8')
const url = launcher.match(/location\.replace\("(http:\/\/127\.0\.0\.1:\d+\/(?:reviews|boards)\/[a-f0-9-]+#[a-f0-9]{64})"\)/)?.[1]
if (!url) throw new Error('The launcher has no authorized HTTP review or board URL')
process.stdout.write(url)
NODE
)
```

Pass the captured URL directly to your browser tool's navigation command.
With Playwright MCP, use `browser_tabs` with `action: "new"`.
For isolated QA, also use a unique `isolatedContext` for the run.
The URL fragment grants write access to this review. Keep it out of reports and shared links.
Wait for the preview status to show **Ready** before checking the artifact.
On a board, check Freehand for editing and Comment on artifact for an HTML
comment. The local launcher carries both permissions. If the local owner
restarted, reopen the review or board and read the newly written launcher.
Do not substitute the source HTML or a separate static server for the Scena review.
