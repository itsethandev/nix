# Gaming

## NixOS

`modules.nixos.gaming` enables Steam, GameMode, Gamescope and Xbox/Switch controller support.

- Choose firewall openings on the host with `programs.steam.{remotePlay,dedicatedServer,localNetworkGameTransfers}.openFirewall`.
- Assign user groups separately.

## Home Manager on Linux

`modules.homeManager.gaming` installs Steam, Archipelago and Barnyard, the Ultimate Chicken Horse mod manager.

- When NixOS Steam is enabled, its package supplies the graphics libraries, runtime and controller integration. Otherwise you get standard Steam.
- `Super+Ctrl+H` toggles MangoHud across the session. It starts hidden.
- On Hyprland, `Super+Shift+S` opens Steam on workspace 5. Recognized games and RetroArch open fullscreen there.
- RetroArch rules cover Wayland and X11. Install RetroArch separately.
