# Change a feature

## Choose a feature boundary

Group behavior people realistically select, use and maintain together. Split only when a concrete use case warrants independent selection.

- Keep settings, shortcuts, dependencies and package sources together.
- Split files by responsibility. Merge related contributions under one export per class.

For example, [audio](desktop/audio.nix) and the [greeter](desktop/greeter.nix) both define `flake.modules.nixos.desktop`. One `desktop` import selects both.

## Export native modules

- Export at least one module under `flake.modules.nixos`, `flake.modules.darwin` or `flake.modules.homeManager`.
- Support each applicable class independently. State platform limits. Keep host names, identities and machine-specific resources out of the feature.
- The only other allowed outputs are feature-owned `flake.overlays` and `perSystem.packages`.

## Keep the interface small

- Registration must leave deployments unchanged. Make importing the module sufficient whenever possible. Avoid extra enable switches.
- Leave firewall openings to the host. Use `lib.mkDefault false` when upstream opens ports by default.
- Choose opinionated defaults. Let callers override preferences through upstream options. Add an option only for a caller decision those interfaces cannot express.
- Validate requirements explicitly. Report incompatible settings instead of relying on import order or forcing a winner.

## Handle dependencies

| Relationship | Responsibility |
| --- | --- |
| Implementation dependency | Supply it directly from the caller's package set or the feature's package sources. |
| Required capability | Check its public interface and explain missing prerequisites. For example, Ovis requires an enabled Herdr with a package. |
| Optional integration | Extend the owning feature automatically when both capabilities are selected. For example, Ghostty adds a Herdr launcher when Herdr is enabled. |

- Capture shared inputs in flake-parts instead of passing them through `specialArgs`.
- Let callers select other features independently. Never import them to satisfy a dependency.
- Keep each integration with the feature it extends. Document prerequisites and integrations.

## Package software

- Keep custom packages with their consumer. Reconsider ownership when independent consumers need the same package.
- Put conventional package functions in `*.pkg.nix` files. Load them with `pkgs.callPackage ./omasnap.pkg.nix {}`.
- Export independently useful tools under their software names, such as `packages.omasnap` in `perSystem`. Keep internal helpers private.
- Use an overlay only when the package set itself needs to change. Consumers opt in explicitly. Never compose all overlays automatically.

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
