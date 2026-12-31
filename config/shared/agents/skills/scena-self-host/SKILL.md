---
name: scena-self-host
description: Create an instance theme, set up, diagnose, upgrade, or recover a private or authenticated Scena server with Compose, Portainer, or Fly.io and a separate preview origin.
---

# Run a Scena instance

Use the installed CLI as the source of truth. Run `scena --version` and
`scena hosted setup --help`. If setup is missing, install the current CLI with the [installer](https://github.com/vmarcosp/scena#install). For other platforms, use the
[deployment guides](https://github.com/vmarcosp/scena/blob/main/docs/misc/howto-self-host.md).

## theme

Use `scena-self-host theme` to turn brand inputs into a single deployable
`theme.css`. This is a skill verb. Do not invoke it as a CLI command.

1. Inspect the target release, access mode and existing deployment. Check
   support for `SCENA_THEME_FILE`. Preserve existing overrides. Use the matching
   hosting archive's `deploy/theme/orbit.css` and
   [contract](https://github.com/hypo-labs/scena/blob/main/docs/misc/howto-self-host.md#brand-a-hosted-instance).
2. Collect the approved name, square symbol, horizontal logo, dark variants,
   fonts, palette, button states, shape and elevation from supplied files or
   brand guidelines. Ask only for missing decisions. Identify inferred values.
   Use licensed fonts with system fallbacks. Never import untrusted CSS.
3. Write UTF-8 CSS under 1 MiB. Start with `/* name: Example */` and optional
   `icon`, `logo`, `icon-dark`, `logo-dark` comments, one per line with inline
   base64 PNG data URLs. Check image decoding. Remove all sample names and
   artwork. Map light and dark values with `light-dark()` on `:root`. Cover
   type, borders, shadows, focus, hover, pressed, selected, disabled and errors.
4. Test on a disposable matching server. Set `SCENA_THEME_FILE` to the absolute
   path or mount the file read-only with `compose.theme.yaml`. Check startup,
   health, stylesheet, browser errors, computed styles, tab title and icons.
   Exercise sign-in, Home, administration, review, canvas, embeds, menus,
   dialogs and public sharing in both modes on desktop and touch. Check text
   contrast (4.5:1), keyboard focus, long names and unchanged artifact content.
   Restart without the theme and confirm the default UI returns.
5. Return the file, deployment diff, screenshots, checks and untested paths.
   Apply to a live service only within the authorized scope. Preserve its
   storage, URLs and access settings. Recreate the service after changes.
   Keep the previous file and deployment definition for rollback.

## Inspect first

Confirm the target host, Docker Compose version, disk space, and existing
volumes. Check whether this is a new installation, maintenance, or recovery.
Preserve the existing Compose project name, configuration, and data. For local
or temporary shares, use the Scena skill’s first-review guide.

## Set up a server on a trusted network

Confirm a private IPv4 address on the Docker host. Tell the operator that
anyone who can reach the HTTP service can read, publish, edit, and download all
reviews. Keep both published ports inside the trusted LAN or VPN. Get the
operator’s agreement before passing `--accept-full-access`.

Run on the Docker host. Add `--dry-run` for the plan. Set `--app-port` and
`--preview-port` if the default ports are in use.

```sh
scena hosted setup --headless --private-ip "$PRIVATE_IP" --accept-full-access \
  --output "$NEW_DIR" --deploy --json
```

From the client network, check that the app opens. Publish the built-in sample
with `scena start --remote "$APP_URL" --headless --json` or add the operator’s
HTML path. Open the review and verify that the preview loads and accepts a
comment. Return the URL and the saved deployment directory. If startup fails,
check the Compose project in the saved directory and recover it there.

## Prepare an authenticated instance

Confirm the proxy and two distinct HTTPS names. A provider can assign these
names when the operator has no domain of their own. Use `scena hosted setup`
for the terminal wizard. Run the headless flow yourself from an agent shell.

1. Preview the deployment. Use hostnames without schemes. Google uses `https://accounts.google.com`.
   Add `--external-proxy` for an existing proxy on the host. For Caddy,
   choose a local interface with `--bind-ip`. Use `--ca-file` for a private
   issuer and `--image` for a trusted local build or a release digest.
   For Portainer use `--target portainer --proxy-network "$NETWORK"`.
   For Fly.io use `--target fly --fly-app "$FLY_APP" --region "$REGION"`.
   Follow the corresponding deployment guide after generation. These
   targets only write files.

   ```sh
   scena hosted setup --headless --app "$APP_HOST" --preview "$PREVIEW_HOST" \
     --issuer "$ISSUER" --client-id "$CLIENT_ID" --output "$NEW_DIR" --dry-run --json
   ```

2. Show the callback from the plan. The operator registers the web client.
   If authorized to start local Compose, repeat without `--dry-run` and add
   `--deploy --secret-file "$PRIVATE_FILE"`. The operator must own that
   file and restrict it to mode 0600. Wait for readiness, then verify.
   Otherwise generate files without `--dry-run`. The operator writes
   the secret directly to the indicated file. Never request its value in chat,
   print the environment or capture login codes in logs.
3. Follow the generated permission steps. The image runs as 568:568. Point
   both names at the proxy. Preserve Host and stream events without buffering.
   Caddy binds to loopback until the operator chooses a reachable interface.
   If Cloudflare Tunnel fronts the instance, route both names through the
   tunnel and keep the origin ports on loopback. Check the authenticated
   preview in a browser. If it reports `Blocked resource` for
   `static.cloudflareinsights.com/beacon.min.js`, compare the origin and
   public preview HTML. When Cloudflare injects the beacon, disable Web
   Analytics for the preview hostname or set
   `Cache-Control: private, no-store, no-transform` on preview responses at
   the origin proxy. Reload the review and confirm that the comment picker
   works. [Cloudflare Web Analytics FAQ](https://developers.cloudflare.com/web-analytics/faq/)
4. For manual Compose deployment, run `docker compose config --quiet` and
   `docker compose up -d --pull missing --wait` in the generated directory.
   With an external proxy, include both `-f compose.yaml` and
   `-f compose.external.yaml` in the Compose commands.
   Check `docker compose ps`. Keep port 8787 private.

## Verify the first authenticated review

Run server checks as the service user. For Compose, use
`docker compose exec -T scena scena hosted doctor --data-dir /data --json`.
For Portainer, run `scena hosted doctor --data-dir /data --json` in the
container console. For Fly.io, run it over SSH with `--data-dir /mnt/scena/data`.
Use the same console and data directory for bootstrap, backup and restore.
The Compose examples below apply only to Compose projects.

From the client network run `scena hosted doctor --public-url "https://$APP_HOST" --preview-origin "https://$PREVIEW_HOST" --json`.
Report failed checks with their suggested fixes. Check DNS, TLS, and Host
routing when the container is healthy but the remote checks fail.

For an unassigned administrator on Compose, issue the code only after the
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

Set `SCENA_REMOTE` to the app URL. Use `scena auth login` and
`scena auth status`. For a new organization only, run
`scena hosted first-review --create-organization Product`. For an existing
one, use `scena org list` and `scena hosted first-review --organization "$ORG_ID"`.
Open the printed URL. Repeat the remote doctor command with `--review "$REVIEW_ID"`
to test event streaming. This sends the CLI credential to the app origin.
For issuer discovery, repeat the remote check without `--review` inside the
server container. Add `--auth-config /config/auth.json` for Compose and
Portainer or `--auth-config /mnt/scena/config/auth.json` on Fly.io. The
probe needs the configured secret and CA. Keep them on the server. Have another account comment and
verify delivery without a reload. Revoke the grant and verify the open tab.

## Maintain and recover

Record the image digest, project name and volume. For Compose, run these
commands in the project directory before an upgrade. Store the resulting
snapshot on protected storage outside the host.

```sh
umask 077
CHECK=$(mktemp -d)
SNAP=$(docker compose exec -T scena mktemp -d)/scena.sqlite3
docker compose exec -T scena scena hosted backup --data-dir /data --backup "$SNAP"
docker compose cp "scena:$SNAP" "$CHECK/scena.sqlite3"
chmod 0600 "$CHECK/scena.sqlite3"
scena hosted doctor --backup "$CHECK/scena.sqlite3"
scena hosted restore --data-dir "$CHECK/restore" --backup "$CHECK/scena.sqlite3"
scena hosted doctor --data-dir "$CHECK/restore"
```

Keep the auth config and secrets separately. Remove the temporary container
snapshot after checking the export. Test sign-in and a known review on
isolated storage. Restored sessions and credentials are revoked. Change
`SCENA_IMAGE` in the original `.env` and run `docker compose up -d --wait`
only after authorization. Never delete the volume during an update.

Report the hostnames, version, volume, passed checks, untested steps and
next action. Omit secrets, codes, cookies and private review content.
