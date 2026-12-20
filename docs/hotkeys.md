# Hotkeys

This document defines the authoritative system hotkeys for Linux. Darwin configurations provide a best-effort approximation: they aim for a familiar experience when switching from Linux, rather than exact parity where a binding or behavior is unreasonably difficult to implement.

## How hotkeys are laid out

The modifier keys group hotkeys by purpose, so you can use the combination to anticipate what a hotkey does.

| Key combination | Purpose |
| --- | --- |
| `Super + key` | Window and workspace controls, layouts, core menus, and universal editing actions |
| `Super + Shift + key` | Launching apps |
| `Super + Ctrl + key` | System controls, panels, menus, and quick actions |
| `Hyper + F13–F24` | Reserved for keyboard macro hotkeys |

`Hyper` means `Super + Ctrl + Alt + Shift`.

Adding `Alt` changes how the same action works; it never assigns an unrelated action to that hotkey.

For navigation hotkeys, `Shift` moves or swaps windows rather than launching apps.

Directional navigation uses `H`, `J`, `K`, and `L` for left, down, up, and right, respectively. Adding `Alt` targets monitors instead of windows.

`Tab` cycles through existing workspaces on the focused monitor and wraps at either end. It skips workspace numbers that have not been created, but includes empty workspaces configured to persist. Numbered workspace hotkeys jump directly to workspaces 1–10; `0` selects workspace 10.

## Navigating

| Hotkey | Action |
| --- | --- |
| `Super + Space` | Open the app launcher |
| `Super + W` | Close the window |
| `Super + Alt + W` | Force-kill the window |
| `Super + T` | Toggle the window between tiling and floating |
| `Super + O` | Toggle whether the window is pinned |
| `Super + Y` | Cycle through the dwindle, scrolling, and master layouts |
| `Super + Alt + Y` | Cycle through the layouts in reverse |
| `Super + F` | Make the window full screen |
| `Super + 1/2/3/4/…` | Switch to the numbered workspace |
| `Super + Shift + 1/2/3/4/…` | Move the window to the numbered workspace and follow it |
| `Super + Shift + Alt + 1/2/3/4/…` | Move the window to the numbered workspace without following it |
| `Super + H/J/K/L` | Focus the window in that direction |
| `Super + Alt + H/J/K/L` | Focus the monitor in that direction |
| `Super + Shift + H/J/K/L` | Swap the window with another in that direction, including across monitors |
| `Super + Shift + Alt + H/J/K/L` | Move the window to the monitor in that direction and follow it |
| `Super + Tab` | Switch to the next workspace |
| `Super + Alt + Tab` | Switch to the previous workspace |
| `Super + Shift + Tab` | Move the window to the next workspace and follow it |
| `Super + Shift + Alt + Tab` | Move the window to the previous workspace and follow it |
| `Super + Left Click` | Drag the window |
| `Super + Right Click` | Resize the window |
| `Super + Middle Click` | Reset zoom |
| `Super + Scroll` | Zoom |

## Universal Clipboard

| Hotkey | Action |
| --- | --- |
| `Super + C` | Copy |
| `Super + Alt + V` | Open clipboard history |
| `Super + V` | Paste |
| `Super + X` | Cut |
| `Super + A` | Select all |

## System panels

| Hotkey | Action |
| --- | --- |
| `Super + Ctrl + Space` | Toggle the system panel |
| `Super + Ctrl + Escape` | Open the session panel |
| `Super + Ctrl + A` | Open the audio panel |
| `Super + Ctrl + B` | Open the Bluetooth panel |
| `Super + Ctrl + N` | Open the network panel |

## Quick actions

| Hotkey | Action |
| --- | --- |
| `Super + Ctrl + Alt + Space` | Toggle the top bar |
| `Super + Ctrl + C` | Pick a color and copy its hex code (`#rrggbb`) |
| `Super + Ctrl + Alt + C` | Pick a color and copy its RGB value (`rgb(r, g, b)`) |
| `Super + Ctrl + D` | Hold to dictate |
| `Super + Ctrl + Alt + D` | Toggle dictation |
| `Super + Ctrl + M` | Toggle audio mute |
| `Super + Ctrl + Alt + M` | Toggle microphone mute |
| `Super + Ctrl + V` | Hold to mute only Discord (requires its Push to Mute keybind and Voice Activity mode) |
| `Super + Ctrl + Alt + V` | Toggle mute only in Discord (requires its Toggle Mute keybind) |
| `Super + Ctrl + P` | Take an immediate screenshot of the current monitor |
| `Super + Ctrl + Alt + P` | Toggle the frozen screenshot picker: drag a region, click a window, or click background for the monitor; press `E` or `A` before selecting to annotate |
| `Super + Ctrl + R` | Start or stop a Hex annotation recording |
| `Super + Ctrl + Alt + R` | Toggle the pen during a Hex recording, or start recording with the pen enabled |

## Keyboard macro hotkeys

| Hotkey | Action |
| --- | --- |
| `Hyper + F13` | Hold to dictate while muting Discord; release to stop dictation and unmute (requires Discord's Push to Mute keybind and Voice Activity mode) |

## Multimedia

| Hotkey | Action |
| --- | --- |
| `Volume Up` | Increase audio volume |
| `Volume Down` | Decrease audio volume |
| `Mute` | Toggle audio mute |
| `Brightness Up` | Increase screen brightness |
| `Brightness Down` | Decrease screen brightness |

## Launching apps

| Hotkey | Action |
| --- | --- |
| `Super + Shift + Return` | Open the terminal |
| `Super + Shift + Alt + Return` | Open the terminal with a multiplexer |
| `Super + Shift + A` | Open OpenCode in a plain Ghostty terminal |
| `Super + Shift + B` | Open Zen |
| `Super + Shift + Alt + B` | Open Zen in incognito mode |
| `Super + Shift + D` | Open Discord |
| `Super + Shift + N` | Open Neovim in a plain Ghostty terminal |
| `Super + Shift + S` | Open Steam |
| `Super + Shift + /` | Open 1Password |
