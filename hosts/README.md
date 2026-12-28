# Deployments

- [Turing](turing/README.md) — x86_64 NixOS desktop
- [Newton](newton/README.md) — Apple Silicon Mac

[Change a deployment](CONTRIBUTING.md)

## SSH access

Each host authorizes every key in [static/ssh](../static/ssh/) to log in as `ethan`. To add a computer, save its public key there as `<name>.pub` and rebuild the hosts.
