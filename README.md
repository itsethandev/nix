# Ethan's Nix configuration

This flake provides NixOS and macOS [deployments](hosts/README.md), reusable [modules](features/README.md) and [development shells](shells/README.md).

Enable `flakes` and `nix-command` in Nix. From the repository root, run `nix flake show` to inspect outputs or `nix develop .#js` to enter the JavaScript shell.

## Deploy

Review the host prerequisites first. Run the matching command on the target machine with its rebuild tool:

```sh
sudo nixos-rebuild switch --flake .#turing
darwin-rebuild switch --flake .#newton
```

Home Manager is integrated into each system. System and home generations switch and roll back together.

See [system hotkeys](docs/hotkeys.md) for desktop controls and [contributing](CONTRIBUTING.md) for architecture, maintenance and checks.
