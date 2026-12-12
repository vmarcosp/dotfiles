# Backlog

## Share development tools through mise

Consider using a version-controlled global mise configuration across macOS and
both Omarchy machines. Keep `install.sh` as the bootstrap entry point: it can
install mise where needed, link the shared configuration, and install the
declared tools.

- Start with Node and the CLIs already managed by mise on Omarchy. Replace nvm
  on macOS after verifying the mise setup there.
- Consider migrating other development tools, such as bun, pnpm, uv, and the
  Todoist CLI, when there is a clear benefit. Verify the Todoist CLI's install
  requirements first; its current npm installation permits a specific script.
- Choose version pins or ranges deliberately. `latest` can produce different
  versions on machines installed at different times.
- Keep system packages, desktop apps, fonts, and services with Omarchy or
  Homebrew. Keep Koi's installer and update workflow unless an alternative
  preserves the synchronized binaries and skills.

Migrate incrementally: existing mise installations can be reused when their
versions match the shared configuration. Tools moved from another manager need
to be installed through mise, and npm global packages tied to the old Node may
need to be reinstalled. Check PATH precedence and verify each machine before
removing old installations; unrelated packages do not need to be reinstalled.
