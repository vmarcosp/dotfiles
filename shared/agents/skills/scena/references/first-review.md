# Open the first Scena review

Run commands on the machine that should run Scena. For a new team instance,
run setup on the Docker host and publish from the machine with the HTML file.
Install the CLI on both machines if they differ.

Run `scena --version` and `scena start --help`. If Scena is missing, install
it in the user's home directory and check the version again.

```sh
curl -fsSL https://raw.githubusercontent.com/hypo-labs/scena/main/install.sh | bash
```

The default executable is `~/.local/bin/scena`. Use that path if the agent's
shell lacks it. The installer leaves the active skill in place. If the CLI
predates `scena start`, use the corresponding commands below or update Scena
if the user asks. An update can interrupt reviews in the current profile.

Use the location in the user's request. When the request leaves it open,
start locally if the user is at the same desktop. Use the built-in sample
if the user wants to try Scena and has no file. Pass the source path when
starting a review of their own HTML. Run `scena start [path]` when the user
wants to choose in a terminal. For an agent shell, use the headless forms.

## Choose by intent

Ask only for missing information. Who should open it? Must it stay online
after this computer shuts down? Should each person sign in? A private network
can use either form of hosting. Never expose a trusted catalog publicly.

- Only the author on this computer. Open locally.
- Another device while this computer stays on. Give the author a write link
  for commenting. For guests, choose a read-only link or a scoped invite.
- An outside guest for a limited time. Issue a scoped invite.
- A server already exists. Skip installation on that server. Use its app URL.
- A permanent catalog for a trusted network. Use private IP only after
  explicit full-access consent. For accounts or public reach, use HTTPS and sign-in.

For LAN and VPN options, run `scena hosted interfaces --json` on the machine
that will serve the review. Match the network the reader uses. Loopback works
only on this machine. Never guess which network is trusted.

## On this desktop

Clear `SCENA_REMOTE` and `SCENA_BOARD_LINK` for the local commands. Run `scena start --local --headless --no-browser --json` for the sample. Add the
HTML path for an existing file. Use `browser_url` (or `launcher_url` on older builds) to open the author view in
the user's browser on this machine. Keep that URL private. If the CLI lacks `start`, use `scena open` with the user's file. For a sample,
set `SKILL_DIR` to the directory containing this skill's SKILL.md and copy
the bundled starter first. Keep the copy while the review is active.

```sh
sample_dir=$(mktemp -d)
cp "$SKILL_DIR/assets/document/index.html" "$sample_dir/proposal.html"
env -u SCENA_REMOTE -u SCENA_BOARD_LINK scena open "$sample_dir/proposal.html" --no-browser --json
```

## From another device on a private network

For the author's own device, use `scena start ./proposal.html --tailscale --write --headless --json`.
For a trusted LAN, replace `--tailscale` with `--ip 192.168.1.2` using the actual
private IP assigned to the Scena host. Omit `--write` for a read-only guest link.
Anyone with that link can act as the author. Use a named invite for guests. The Scena process and source stay on the author's machine.

With an older CLI, open the source or the starter copy as above, then run
`scena tailnet <review-id> --write` for the author's Tailscale device. Check `scena tailnet --help` for
`--ip` before using another VPN or LAN address. Give the full `browser_url` (including its fragment) and `ip_url` fallback to
its intended recipient. Use `dns_url` when an older build lacks `browser_url`. Keep write links private. Confirm that the recipient
can reach the selected private interface.

## Invite a temporary guest

When the author requests an external guest, check that `cloudflared` is installed.
Use an existing review ID or run `scena start --local --headless --json` with
the optional source path. Run `scena share "$REVIEW_ID" --tunnel --name "$GUEST" --pin --ttl 24h`
with the agreed name and lifetime. Give the private invite to its intended
recipient and keep the PIN on a separate channel. Run `scena share revoke "$INVITE_ID"`
to invalidate the invitation or `scena share stop "$REVIEW_ID"` to stop the tunnel.
The computer must stay online.

## On a new server by private IP

Use this for a permanent review library on a trusted LAN or VPN. Confirm the
host and private IP. Explain that anyone who reaches the HTTP service can
read, publish, edit, and download every review. Get the operator's agreement
before using `--accept-full-access`. Keep both ports inside the trusted network.

Run this on the server. Add `--dry-run` to check the plan first. If a port is
in use, select a free port with `--app-port` or `--preview-port`.

```sh
scena hosted setup --headless --private-ip 192.168.1.2 \
  --accept-full-access --output scena-private --deploy --json
```

With matching v0.6.1 or later binaries, run
`scena hosted doctor --private-ip 192.168.1.2 --json` from the client using
the actual server address and ports. Use the app URL from setup to open
the first review from the client. If startup
fails after setup writes its files, diagnose the saved deployment in place.
Keep the original directory and data volume.

## On an authenticated server

Use authenticated hosting when viewers must sign in, whether they connect
through a private network or over the internet. Confirm two distinct HTTPS
names and an OIDC provider. A provider can assign the names when the operator
has no domain of their own. Check the [deployment guide][deploy] for TLS and
proxy routing and [managed HTTPS names][managed-names] for assigned names.

Run `scena hosted setup` for the terminal wizard. From an agent shell, get the
callback by planning the deployment. Use the exact issuer URL. Google uses
`https://accounts.google.com`. This example assumes an existing proxy that
routes both names to `127.0.0.1:8787` and preserves the `Host` header.

```sh
scena hosted setup --headless --app "$APP_HOST" --preview "$PREVIEW_HOST" \
  --issuer "$ISSUER" --client-id "$CLIENT_ID" --output "$NEW_DIR" \
  --external-proxy --dry-run --json
```

Use a placeholder client ID for this plan if the operator needs the callback
before creating the OIDC client. Have them register the callback and save the
client secret to a private file they own, with mode `0600`. Rerun with the
actual client ID and add `--deploy --secret-file "$PRIVATE_FILE"` in place of
`--dry-run`. For Caddy, use `--bind-ip` with a reachable local interface in
place of `--external-proxy`. Run setup and diagnostics yourself when authorized.

Only Compose supports `--deploy`. For Portainer use `--target portainer --proxy-network "$NETWORK"`.
For Fly.io use `--target fly --fly-app "$FLY_APP" --region "$REGION"`.
Omit Compose flags for those targets. Setup only generates files. Follow the
target guide to finish deployment and check the app before publishing.

Use the `next_steps` from setup to verify the app and preview from the client
network. On a new instance, have the operator sign in and finish administrator
bootstrap. For an unassigned administrator on Compose, issue the code only after the
operator signs in. In the project directory, send it straight to an
operator-only file. Never echo it or include it in tool output.

```sh
umask 077
code_file=$(mktemp)
docker compose exec -T scena scena hosted bootstrap --data-dir /data > "$code_file"
printf '%s\n' "$code_file"
```

Tell the operator where to read the code privately and enter it at
`/auth/bootstrap`. Delete the temporary file after use. Skip this step
if an administrator already exists.

## Publish and check

For a server that already runs, start with its app URL and skip server setup.
Run `scena start --remote "$APP_URL" --headless --json` for the sample. Add the
HTML path to publish an artifact. For an authenticated instance, check the
client login with `scena --remote "$APP_URL" auth status`. Ask the operator to
complete browser sign-in with `scena --remote "$APP_URL" auth login` as needed.
Scena uses the account's only organization by default. If there are several,
list them with `scena --remote "$APP_URL" org list` and pass `--organization`.
For a new instance, choose its first organization name with the operator.
Use `scena --remote "$APP_URL" hosted first-review --create-organization Product`
for the sample. To publish the operator's HTML first, get their user ID from
`auth status` and create the organization with
`scena --remote "$APP_URL" org create Product --owner "$USER_ID"`. Then
publish their HTML into the new organization.

Check the review in a browser from the reader's network when available. Check
that the preview loads and that the intended reader can view or comment. Give
the review URL first, then the review ID and source path if there is one.

[deploy]: https://github.com/hypo-labs/scena/blob/main/docs/misc/howto-self-host.md
[managed-names]: https://github.com/hypo-labs/scena/blob/main/docs/misc/howto-self-host.md#use-managed-https-names
