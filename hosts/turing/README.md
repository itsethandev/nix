# Turing

`nixosConfigurations.turing` targets an x86_64 Linux desktop. Before reusing it, review the filesystem UUIDs, fixed dual-monitor layout, Steam Frame adapter and authorized keys. Every `.pub` file in [static/ssh](../../static/ssh/) grants SSH access to `ethan`.

## Access and backups

- Hyprland logs in automatically. Wheel members have passwordless sudo. Unlock the password-protected GNOME keyring on first use.
- Fish is the login shell, including over SSH. SSH and Samba have Tailscale interface rules. Provision [Samba credentials](../../modules/file-sharing/README.md) separately. LocalSend and Steam also open firewall ports.
- Restic backs up Documents, screenshots and RetroArch saves and states to R2. Supply `/etc/restic/r2.env` and `/etc/restic/password`.

## Tailnet services

[Tailscale Serve](../../modules/tailscale/README.md) replaces all existing Serve and Funnel settings. At `turing.tailnet.ethanbrady.xyz`, HTTPS port 443 serves [Ovis](../../modules/ovis/README.md) on local port 7317. Ports 8443 and 8444 serve local HTTP development servers on 3000 and 5173, leaving those local ports free for wildcard binds.

## Dictate during calls

Set up [Discord push-to-mute](../../modules/discord/README.md), then hold [Hyper + F13](../../docs/hotkeys.md#keyboard-macro-hotkeys) to dictate while muted.
