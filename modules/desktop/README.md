# Desktop

Linux desktop modules, selected separately:

- `modules.nixos.desktop` provides Hyprland with UWSM and XWayland, the Noctalia greeter, Stylix and PipeWire. Run JACK applications with `pw-jack <command>`. Configure automatic login separately.
- `modules.homeManager.desktop` configures Hyprland, Noctalia and XDG home directories without exporting directory variables. Idle locking and automatic suspend are disabled. Locking before suspend follows the upstream default.

See [system hotkeys](../../docs/hotkeys.md). App launchers, screenshots, color picking, dictation and zoom require their respective features.
