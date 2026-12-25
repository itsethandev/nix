# Herdr

`modules.homeManager.herdr` uses terminal colors and disables background notification popups. Navigate workspaces with `J` and `K`.

- **New panes:** use the server's `$SHELL` unless you override it through `programs.herdr`.
- **Linux:** enable a graphical session for automatic server startup. The service leaves running servers alone. Ghostty is optional.
- **macOS:** start the server yourself.

## Mobile access

`modules.homeManager.herdr-core` installs `hc` for the mobile app over SSH. Its sessions are separate from Herdr TUI sessions.
