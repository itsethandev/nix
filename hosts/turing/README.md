# Turing

`nixosConfigurations.turing` targets an x86_64 Linux desktop.

Before reusing this configuration:

- Check the filesystem UUIDs, fixed dual-monitor layout and Steam Frame adapter.
- Review [authorized keys](ssh/). Every `.pub` file there authorizes SSH access to `ethan`.

## Access and backups

- Hyprland logs in automatically. Wheel members have passwordless sudo. Unlock the password-protected GNOME keyring on first use.
- Fish is the login shell, including over SSH.
- SSH and Samba have Tailscale interface rules. LocalSend and Steam also open firewall ports.
- Provision [Samba credentials](../../features/file-sharing/README.md) separately.
- Sign in to Codex separately. Obsidian vaults and settings remain user-managed.
- Restic backs up Documents, screenshots and RetroArch saves and states to R2. Supply `/etc/restic/r2.env` and `/etc/restic/password`.

## Tailnet services

[Tailscale Serve](../../features/tailscale/README.md) replaces all existing Serve and Funnel settings on `turing.tailnet.ethanbrady.xyz`.

| HTTPS port | Local HTTP destination |
| --- | --- |
| 443 | [Ovis](../../features/ovis/README.md) on port 7317 |
| 8443 | Development server on port 3000 |
| 8444 | Development server on port 5173 |

Separate HTTPS ports let development servers bind to all interfaces on their usual ports.

## Dictate during calls

Set up [Discord push-to-mute](../../features/discord/README.md), then hold [Hyper + F13](../../docs/hotkeys.md#keyboard-macro-hotkeys) to dictate while muted.
