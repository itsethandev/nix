# OpenCode

`modules.nixos.opencode` enables nix-ld with the shared libraries required by the embedded browser. Select it alongside the Home Manager module on NixOS.

`modules.homeManager.opencode` installs OpenCode 2.6.6 (CLI and desktop app) on Linux and macOS, with the shared agent instructions, ItsSkills catalog, and `opencode-mobile-notifications` plugin. The version override is also exported as `overlays.opencode`. Web searches and page fetches are allowed without prompts for all agents by default. Shared instructions encourage proactive web research. The question tool is denied by default.

Herdr integration is added when Herdr is enabled. The CLI enables system notifications, shows large pastes as full text, previews images in the prompt and transcript, and uses the Stylix theme when Stylix is enabled.

Home Manager keeps its settings separate from the writable `opencode.json(c)` and `cli.json` files under `$XDG_CONFIG_HOME/opencode` (normally `~/.config/opencode`). Launches must inherit the Home Manager session variables to load the Nix layer. Nix settings take precedence over matching user settings; project settings can still override server settings, but there is no project-local `cli.json`.

With Hyprland and Ghostty independently enabled, Super+Shift+A opens OpenCode in a plain Ghostty terminal.
