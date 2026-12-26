# RetroArch

`modules.homeManager.retroarch` requires Vulkan to avoid a presentation stall when switching away under Hyprland.

- **NES cartridges:** Mesen is ready to use.
- **Famicom Disk System:** supply `~/Games/bios/disksys.rom`.

## Add games

1. For a new system, enable its core through `programs.retroarch.cores` and [rebuild](../../README.md#deploy). Adding games to an existing system needs no rebuild.
2. Put ROMs in a directory such as `~/Games/roms/nes` and any required firmware under `~/Games/bios`.
3. On first use, run **Main Menu > Online Updater > Update Databases**.
4. Choose **Import Content > Scan Directory**, open the system folder and select **Scan This Directory**.
5. For each new playlist, select **Settings > Playlists > Manage Playlists > [playlist] > Default Core**. Choose Mesen for NES.

## Maintain the library

- **New games or database updates:** rescan the folder. Remove stale entries manually.
- **Unrecognized ROMs:** scans identify games by content. Use **Import Content > Manual Scan** and select the system and core.
- **Missing box art:** check the standard playlist and game names. Art downloads on demand.

Playlists and art remain writable under `~/.config/retroarch`.

## Saves and updates

Move existing saves yourself. Compatible cores use these directories:

| Directory | Behavior |
| --- | --- |
| `~/Games/saves` | Write in-game saves every ten seconds |
| `~/Games/states` | Save state on clean exit and resume next time |

Back up in-game saves before updating. Newer cores may reject old states.

Update RetroArch, cores and controller profiles through the `nixpkgs` input and rebuild. Avoid RetroArch's updater for these packages.

## Mesen controls

- **Player one:** west is NES B and south is NES A.
- **Temporary controls:** use **Quick Menu > Controls**.
- **Persistent exceptions:** save a game or directory remap. Nix owns the [core override and remap](cores/mesen.nix).
- **Display:** leave automatic override loading enabled. Integer scaling can leave larger borders.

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

## Steam Controller

For Steam Input, set the desktop layout to **Gamepad**, keep Steam running and launch RetroArch directly.

The virtual Xbox 360 pad (`28de:11ff`) uses analog triggers and works with the Steam Controller over Bluetooth.

Without Steam Input, the 2026 Steam Controller's wireless puck (`28de:1304`) uses digital trigger clicks. Native USB and Bluetooth modes need separate profiles.
