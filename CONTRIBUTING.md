# Maintaining the Nix configuration

Read the relevant Nix before editing. Keep input pins unless an update is requested. Derive managed state from the repository and locked inputs. Avoid ambient machine identity, undeclared files and evaluation-time side effects. Keep plaintext secrets outside the repository.

## Place a change

Follow the [dendritic pattern](https://github.com/mightyiam/dendritic). Every Nix file except `flake.nix` is an automatically imported flake-parts module under one of these roots:

- [Features](modules/CONTRIBUTING.md) own reusable behavior.
- [Hosts](hosts/CONTRIBUTING.md) select features and supply deployment settings.
- [Development shells](shells/CONTRIBUTING.md) provide project environments.

## Organize modules

- **Group by behavior.** Keep settings, dependencies, shortcuts and package sources together. Split files by responsibility when it makes changes easier to find.
- **Export modules through typed options.** The export sets the class and name: [appearance-macos](modules/appearance-macos/module.nix) exports `flake.modules.darwin.appearance`. Check outputs across the whole directory.

## Write Nix

- Use lowercase kebab-case for paths (`steam-frame/module.nix`) and lower camelCase for options (`steamFrame.countryCode`).
- Comment on non-obvious constraints.
- Simplify the code you touch. Add an abstraction only when it coordinates related behavior or hides a decision callers shouldn't have to make.

## Maintain the documentation tree

Give each rule or procedure one home. Guidance applies throughout its directory tree. Add a file only for local information, an explicit exception or useful navigation. Skip facts a reader can easily find in the module. Update affected guidance with the behavior.

- `README.md` helps people use the directory. Include prerequisites, side effects and workflows readers might miss. Link to the local `CONTRIBUTING.md` when present.
- `CONTRIBUTING.md` tells maintainers how to change and verify the directory.
- `AGENTS.md` directs agents to required reading before editing or reviewing. Link to both local files when present. Keep only agent-specific instructions inline.

Start each tree at the repository root. Link to the nearest files of the same name in every branch below, skipping directories without that file. Use inline relative Markdown links with explicit filenames. When adding, moving or removing a file, update its nearest ancestor and affected siblings.

## Verify a change

For refactors, capture a baseline first. Compare affected system and Home Manager derivations, generated files and activation behavior as appropriate. Keep verification artifacts outside the repository.

Format changed Nix with Alejandra and run `nix flake check`. Use `nix flake check --all-systems --no-build` to evaluate all platforms. The [checks](modules/checks.nix) inspect layout, documentation links, formatting and output contracts. They evaluate package and shell derivations without building their dependencies, running shell hooks or exercising deferred feature bodies.

Evaluate affected deployments and test independent consumers, builds or runtime behavior where needed. Report platform limits and anything left unverified.

Test documented interfaces, types, ownership boundaries and conventions. Discover directories dynamically. Changes to selected features, packages, identities, hardware or settings should leave expectations intact. Keep fixtures minimal and checks deterministic.
