# Change a deployment

Start each host in `configuration.nix`. Export at least one deployment.

| Deployment | Matching system fragment | Optional home fragment |
| --- | --- | --- |
| `flake.nixosConfigurations.turing` | `nixos.turing` | `home.turing` |
| `flake.darwinConfigurations.newton` | `darwin.newton` | `home.newton` |

- Match fragment names to deployments in the same directory.
- Export no reusable features, packages, overlays or shells.

## Select features for the system and each user

Import system modules into NixOS or nix-darwin. Import Home Manager modules separately for the users who need them.

For example, [Turing](turing/configuration.nix) makes two decisions about recording:

| Import | Effect |
| --- | --- |
| `config.flake.modules.nixos.recording` | Install OBS with virtual-camera support on the machine. |
| `config.flake.modules.homeManager.recording` | Give the selected user Hyprland projector controls. |

## Keep deployment decisions local

- Supply identities, hardware settings, destinations and exceptions. Choose access rules and network exposure explicitly.
- Combine features here and document host-specific workflows alongside them.
- Install a package directly when the host only needs the package. Extract a feature when there is reusable behavior to own.
- Keep repeated values local when hosts could change them independently. Two hosts sharing a Git identity today can choose different identities tomorrow.
