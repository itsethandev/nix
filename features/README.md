# Reusable modules

Add this flake as an input named `ethan`. Import each module in the matching NixOS, nix-darwin or Home Manager configuration.

For example, in a NixOS module with access to `inputs`:

```nix
{
  imports = [inputs.ethan.modules.nixos.backups];
  services.restic.backups.documents = {
    repository = "/mnt/backups/documents";
    passwordFile = "/run/secrets/restic-password";
    paths = ["/srv/documents"];
  };
}
```

- Home Manager modules work with standalone or integrated Home Manager.
- Select system and user modules separately, even when they share a name.
- Features supply their own packages. Importing a feature requires no global overlay.
- Optional Hyprland shortcuts and window rules require `wayland.windowManager.hyprland.configType = "lua";`. The desktop sets this by default. Other features leave legacy configurations alone.

## Feature guides

- **System:** [Nix](nix/README.md), [backups](backups/README.md), [Linux application compatibility](linux-app-compatibility/README.md)
- **Access:** [SSH](ssh/README.md), [Tailscale](tailscale/README.md), [file sharing](file-sharing/README.md), [1Password](password-manager/README.md)
- **Desktop:** [Linux desktop](desktop/README.md), [macOS windows](window-management/README.md), [browser](browser/README.md), [color picker](color-picker/README.md), [cursor zoom](cursor-zoom/README.md)
- **Media:** [dictation](dictation/README.md), [Discord](discord/README.md), [music](music/README.md), [recording](recording/README.md), [screenshots](screenshots/README.md)
- **Games:** [Steam](gaming/README.md), [Steam Frame](steam-frame/README.md), [RetroArch](retroarch/README.md), [Bluetooth gamepads](bluetooth-gamepads/README.md), [Switch Pro Controller](switch-pro-controller/README.md)
- **Terminal:** [Fish](terminal/README.md), [Ghostty](ghostty/README.md), [Herdr](herdr/README.md), [Ovis](ovis/README.md)
- **Development:** [Git](git/README.md), [diff review](diff-review/README.md), [Neovim](neovim/README.md), [direnv](direnv/README.md), [Bun](bun/README.md), [Rust](rust-toolchain/README.md), [Vite Plus](vite-plus/README.md)
- **Agents:** [shared tools](agent-tools/README.md), [browser pairing](agent-browser/README.md), [Claude Desktop](claude-desktop/README.md), [OpenCode](opencode/README.md), [Pi](pi/README.md)

Find a feature by its export name: `modules.darwin.appearance` lives in [appearance.nix](appearance.nix). To add or change a feature, read [CONTRIBUTING.md](CONTRIBUTING.md).
