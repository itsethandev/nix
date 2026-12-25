# OpenCode

`modules.nixos.opencode` enables nix-ld with the shared libraries required by the embedded browser. Select it alongside the Home Manager module on NixOS.

`modules.homeManager.opencode` installs the CLI and desktop app on Linux and macOS with [global instructions](../../static/ai/AGENTS.md), ItsSkills and mobile notifications. Agents can search and fetch web pages without prompts by default. The question tool is denied by default.

The CLI integrates with Herdr and Stylix when enabled. The package override is available as `overlays.opencode`.

Home Manager keeps its settings separate from the writable `opencode.json(c)` and `cli.json` files under `$XDG_CONFIG_HOME/opencode` (normally `~/.config/opencode`). Launches must inherit the Home Manager session variables to load the Nix layer. Nix settings take precedence over matching user settings; project settings can still override server settings, but there is no project-local `cli.json`.

With Hyprland and Ghostty independently enabled, Super+Shift+A opens OpenCode in a plain Ghostty terminal.
