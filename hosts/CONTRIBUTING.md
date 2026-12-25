# Change a deployment

Start each host in `configuration.nix`. Export at least one deployment.

| Deployment | Matching system fragment | Optional home fragment |
| --- | --- | --- |
| `flake.nixosConfigurations.turing` | `nixos.turing` | `home.turing` |
| `flake.darwinConfigurations.newton` | `darwin.newton` | `home.newton` |

- Match fragment names to deployments in the same directory.
- Keep identities, access rules, destinations and hardware settings here.
- Combine features here and document host-specific workflows alongside them.
- Export no reusable features, packages, overlays or shells.
