# RetroArch

`modules.homeManager.retroarch` requires Vulkan. This avoids a presentation stall when switching away under Hyprland. Mesen is ready for NES cartridges. Famicom Disk System games also need `~/Games/bios/disksys.rom`.

## Add games

1. For a new system, enable its core through `programs.retroarch.cores` and [rebuild](../../README.md#deploy). Adding games to an existing system needs no rebuild.
2. Put ROMs in a directory such as `~/Games/roms/nes` and any required firmware under `~/Games/bios`.
3. On first use, run **Main Menu > Online Updater > Update Databases**.
4. Choose **Import Content > Scan Directory**, open the system folder and select **Scan This Directory**. Rescan after additions or database updates. Remove stale playlist entries manually.
5. For each new playlist, select **Settings > Playlists > Manage Playlists > [playlist] > Default Core**. Choose Mesen for NES.

Scans identify games by content. For unrecognized ROMs use **Import Content > Manual Scan** and select the system and core. Box art downloads on demand and requires standard playlist and game names. Playlists and art remain writable under `~/.config/retroarch`.

## Saves and updates

Move existing saves yourself. Supported games flush in-game saves to `~/Games/saves` every ten seconds. On clean exit, compatible cores save state in `~/Games/states` and resume it next time.

Back up in-game saves before core updates: newer cores may reject old states. Update RetroArch, cores and controller profiles through the `nixpkgs` input and rebuild. Avoid RetroArch's updater for these packages.

## Mesen controls

Player one's west button is NES B and south is NES A. **Quick Menu > Controls** changes are temporary. Save game or directory remaps for exceptions. Nix owns the [core override and remap](cores/mesen.nix). Leave automatic override loading enabled. Integer scaling can leave larger borders.

Only Mesen enables rewind and one-frame run-ahead by default. Toggle run-ahead off if the extra CPU load causes stuttering or a game misbehaves.

## Controller hotkeys

On Linux, hold Select/Back and use these positions regardless of button labels. Profiles without a Select/Back mapping keep their bindings.

| Control | Action |
| --- | --- |
| Left / right trigger | Hold to rewind / fast-forward (up to 3×) |
| Left / right shoulder | Load / save state |
| D-pad up | Toggle run-ahead |
| Start | Close game and return to library |
| Top / left / bottom face button | Quick menu / toggle FPS / reset game |

For Steam Input, set the desktop layout to **Gamepad** and keep Steam running. Launch RetroArch directly. The virtual Xbox 360 pad (`28de:11ff`) uses analog triggers and works with the Steam Controller over Bluetooth.

Without Steam Input, the 2026 Steam Controller's wireless puck (`28de:1304`) uses digital trigger clicks. Native USB and Bluetooth modes need separate profiles.
