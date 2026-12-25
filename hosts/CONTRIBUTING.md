# Change a deployment

Start each host in `configuration.nix`. Export at least one `flake.nixosConfigurations` or `flake.darwinConfigurations` deployment. Match `nixos` and `darwin` fragments to their respective deployment names. Each `home` fragment must belong to a deployment in the same directory.

Keep identities, access rules, destinations, hardware settings and combinations of independently selected features here. Document host-specific workflows with the host. Export no reusable features, packages, overlays or shells.
