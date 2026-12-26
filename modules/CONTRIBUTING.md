# Change a feature

## Choose a feature boundary

Create a feature when a caller could reasonably select the capability on its own. Keep its settings, shortcuts, dependencies and package sources together.

- Start in `module.nix`. Reserve top-level Nix files in `modules/` for shared infrastructure.
- Split files by responsibility. Merge related contributions under one export per class.
- Give a separate export to behavior that callers need to select independently.

For example, [audio](desktop/audio.nix) and the [greeter](desktop/greeter.nix) both define `flake.modules.nixos.desktop`. One `desktop` import selects both.

## Export native modules

- Across the directory, export at least one module under `flake.modules.nixos`, `flake.modules.darwin` or `flake.modules.homeManager`.
- Support each applicable class independently. State platform limits. Keep host names, identities and machine-specific resources out of the feature.
- The only other allowed outputs are feature-owned `flake.overlays` and `perSystem.packages`.

## Keep the interface small

- Registration must leave deployments unchanged. Make importing the module sufficient whenever possible. Avoid extra enable switches.
- Choose opinionated defaults. Let callers override preferences through upstream options. Add an option only for a caller decision those interfaces cannot express.
- Validate requirements explicitly. Report incompatible settings instead of relying on import order or forcing a winner.

## Handle dependencies

| Relationship | Responsibility |
| --- | --- |
| Implementation dependency | Supply it directly, even without the default overlay. |
| Required capability | Check its public interface and explain missing prerequisites. For example, Ovis requires an enabled Herdr with a package. |
| Optional integration | Extend the owning feature automatically when both capabilities are selected. For example, Ghostty adds a Herdr launcher when Herdr is enabled. |

- Capture shared inputs in flake-parts instead of passing them through `specialArgs`.
- Let callers select other features independently. Never import them to satisfy a dependency.
- Keep each integration with the feature it extends. Document prerequisites and integrations.

## Stay invisible by design

- Preserve familiar workflows. Leave existing behavior intact when an optional integration is unavailable.
- Recover automatically when safe. Keep diagnostics accessible and surface failures that need action.
- Make repeated activation safe. Preserve user data across upgrades and removal. Require explicit consent for destructive changes.
- Make interactive controls easy to find. Follow the [system hotkeys](../docs/hotkeys.md) for desktop bindings.

## Verify independence

- Test each export with only its stated prerequisites.
- Check optional integrations with and without their peers. Reversing import order should preserve behavior.
- Removing a feature and its explicit references, including caller settings, must leave unrelated features working.

For controller scheduling, follow the [Bluetooth gamepad safeguards and tests](bluetooth-gamepads/CONTRIBUTING.md).
