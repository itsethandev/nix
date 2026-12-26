# OpenCode

`modules.nixos.opencode` enables nix-ld with the shared libraries required by the embedded browser. Select it alongside the Home Manager module on NixOS.

`modules.homeManager.opencode` installs the CLI and desktop app on Linux and macOS with [global instructions](../../static/ai/AGENTS.md), ItsSkills and mobile notifications.

- By default, agents can search and fetch web pages without prompts. The question tool is disabled.
- The CLI uses the Stylix theme when enabled.
- For Herdr session tracking, run `herdr integration install opencode` after activation. Herdr installs the plugins and updates the writable CLI config.
- With Hyprland and Ghostty enabled, `Super+Shift+A` opens OpenCode in a plain Ghostty terminal.
- The package override is available as `overlays.opencode`.

## Which settings apply?

Launch OpenCode with the Home Manager session variables to load Nix settings.

1. User settings live in writable `opencode.json(c)` and `cli.json` files under `$XDG_CONFIG_HOME/opencode` (usually `~/.config/opencode`).
2. Nix overrides matching user settings.
3. Project settings can override server settings. There is no project-local `cli.json`.
