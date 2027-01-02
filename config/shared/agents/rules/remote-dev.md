# Remote development and delivery

Read this rule before delivering an app, localhost preview, or local file.
Apply it during ongoing conversations as well as new ones. The reader can
switch Rex clients during a conversation.

## Identify the reader

An explicit request for remote access, an SSH session (`SSH_CONNECTION` or
`SSH_CLIENT`), or a confirmed remote Rex viewer calls for remote delivery.

In Rex, inspect live state immediately before delivery:

1. Check that `REX_BLOCK` is set and identifies this conversation's live block
   on the current server. Run `rex block inspect "$REX_BLOCK" --json` and
   `rex session inspect "$REX_BLOCK" --json`. Match the exact full block ID
   and its window/session. If startup context says the block is uncertain,
   or inspection fails or disagrees, treat it as unknown. Never substitute
   the focused block, a recent block, or another session.
2. Run `rex block call -b "$REX_BLOCK" size`. Its `owner` is the client ID
   of the block's current size owner. Session inspection can also establish
   ownership when it explicitly identifies the exact block's owner.
   A list of attached clients alone does not establish ownership.
3. Run `rex client ls --json`. Match the full owner ID to exactly one entry
   in `.clients[]` by `client_id`, and confirm the owner is still attached
   to the inspected session. Read `info.platform` and `principal.transport`.
   For example, a Tailscale Mac or iOS client is remote; a Unix client on
   the host is local. Platform alone cannot establish locality. If the owner
   is absent, stale, ambiguous, or its transport is unclear, treat the
   viewer as unknown. Read the current size owner again after matching the
   client. If it changed, repeat the checks once; if still inconsistent,
   treat the viewer as unknown.
4. For an unknown viewer, check whether a remote interactive Rex client is
   currently connected. When there is one and the intended resource is
   authorized for Tailnet access, provide a Tailnet link as a conservative
   fallback. Prefer the same session when it is known. Ignore transient CLI
   clients. Do not infer a specific reader from a global client list.
   If no remote access is indicated, use local delivery. Explain an
   unresolved access limitation if it prevents the requested delivery.

## Deliver access

- For remote delivery, automatically make the requested resource accessible
  on the Tailnet when authorized. Prefer the host's Tailscale IP as the bind
  address. Obtain it with `tailscale ip -4` (or IPv6 if appropriate), and
  get MagicDNS from `tailscale status --json` (`.Self.DNSName`).
  Use a private Tailscale proxy or forward when the app must stay on loopback.
- Scope access to the intended reader under the existing Tailnet access
  controls and application authentication. Avoid wildcard binds, LAN-wide
  listeners, public tunnels, Funnel, and access policy changes by default.
  If a tool requires a wildcard bind, use an existing restriction that
  prevents non-Tailnet access, or use a loopback proxy instead.
- For a local file, share only the requested file or explicitly authorized
  deliverables through a private endpoint or a minimal dedicated directory.
  Keep unrelated files, credentials and repository contents outside the
  served root. Preserve any required access controls.
- Return the working MagicDNS URL and Tailscale IP fallback if available.
  Use the actual scheme, port and path. Preserve authentication and private
  link fragments. Verify the listener and the exact URL, for example with
  a curl request to the Tailnet address. Check from the reader's device if
  possible and state which device was tested. A host-side check alone cannot
  prove the remote client can connect.
- Keep the required service running after delivery for the user's requested
  lifetime. Report the URL, any temporary service and remaining access
  limitation. Stop temporary services when requested or no longer needed.
- For Scena artifacts use the authenticated hosted default in the Scena skill
  on every device, unless the user requests another destination or an existing
  review has its own destination.
