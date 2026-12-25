# Change a feature

Start each feature in `module.nix`. Reserve top-level Nix files in `modules/` for shared infrastructure.

- Keep system and Home Manager behavior, packages and optional integrations in one feature directory.
- Export at least one module under `flake.modules.nixos`, `flake.modules.darwin` or `flake.modules.homeManager`.
- The only other allowed outputs are feature-owned `flake.overlays` and `perSystem.packages`.
- Never name hosts, users or machine-specific resources in a feature.

## Keep features independent

- Registering a module must leave deployments unchanged. Importing it selects the behavior. Avoid extra enable switches.
- Own package dependencies directly. Support callers without the default overlay. Capture shared inputs at the flake-parts level instead of passing them through `specialArgs`.
- Prefer overridable upstream options. Add options only for caller inputs that upstream interfaces cannot express clearly.
- Apply optional integrations only when the other capability is independently selected. Document prerequisites and integrations the feature implements.
- Verify the feature works with just its stated prerequisites. Removing it and its explicit references, including caller settings, must leave unrelated features working.

## Preserve the user's workflow

- Make selection sufficient whenever possible.
- Preserve existing behavior when a feature is unnecessary, unsupported or unavailable.
- Prefer automatic recovery and optional diagnostics.
- Make interactive controls easy to find. Follow the [system hotkeys](../docs/hotkeys.md) for desktop bindings.

For controller scheduling, follow the [Bluetooth gamepad safeguards and tests](bluetooth-gamepads/CONTRIBUTING.md).
