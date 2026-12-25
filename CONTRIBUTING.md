# Maintaining the Nix configuration

## Before editing

- Read the Nix that controls the behavior you want to change.
- Keep input pins unless an update is requested.
- For refactors, capture a baseline. Keep verification files outside the repository.

## Place a change

Put every Nix file except `flake.nix` under one of these roots. The flake imports each file automatically as a flake-parts module.

- [Features](modules/CONTRIBUTING.md) own reusable behavior.
- [Hosts](hosts/CONTRIBUTING.md) select features and supply deployment settings.
- [Development shells](shells/CONTRIBUTING.md) provide project environments.

## Organize modules

Follow the [dendritic pattern](https://github.com/mightyiam/dendritic):

- Group related settings, dependencies, shortcuts and package sources together.
- Split files by responsibility when that makes changes easier to find.
- Export modules through typed options. Check outputs across the whole directory.

For example, [appearance-macos](modules/appearance-macos/module.nix) exports `flake.modules.darwin.appearance`. The export sets the class (`darwin`) and name (`appearance`).

## Write Nix

- Use lowercase kebab-case for configuration paths: `steam-frame/module.nix`.
- Use lower camelCase for options: `steamFrame.countryCode`.
- Derive managed state from repository files and locked inputs. Avoid undeclared files, host detection and evaluation-time side effects.
- Keep plaintext secrets outside the repository.
- Comment on non-obvious constraints.
- Simplify the code you touch. Add an abstraction only when it coordinates related behavior or hides a decision callers shouldn't have to make.

## Maintain the documentation tree

Guidance applies to all descendants. Give each rule or procedure one home.

| File | What belongs here | Link to siblings when present |
| --- | --- | --- |
| `README.md` | Usage, prerequisites and surprising side effects | `CONTRIBUTING.md` |
| `CONTRIBUTING.md` | Rules for changing and verifying this directory | As needed |
| `AGENTS.md` | Required reading before edits or reviews, plus agent-specific rules | Both other files |

### Write for quick reading

- Add a file only for local guidance, explicit exceptions or useful navigation.
- Skip facts readers can easily find in the module. Update guidance when behavior changes.
- Use short, direct statements. Break dense paragraphs into focused sections or lists.
- Show an example when it explains a rule faster than prose.
- Use numbered steps for procedures and tables for lookups.

### Connect the files

Start each tree at the repository root. Link to the nearest file of the same name in each branch. Skip directories without one.

| Example | Links |
| --- | --- |
| Today | `AGENTS.md` → `static/ai/AGENTS.md` |
| After adding `static/AGENTS.md` | `AGENTS.md` → `static/AGENTS.md` → `static/ai/AGENTS.md` |

Use inline relative links with explicit filenames. When a file moves, appears or disappears, update its nearest ancestor and affected siblings.

## Verify a change

| Task | Command |
| --- | --- |
| Format changed Nix files with Alejandra | `alejandra <files>` |
| Run checks on the current system | `nix flake check` |
| Evaluate all platforms without building | `nix flake check --all-systems --no-build` |

The [checks](modules/checks.nix) cover layout, documentation links, formatting and output contracts. They evaluate package and shell derivations.

### What to verify separately

- Evaluate affected deployments. Test independent consumers as needed.
- Check runtime behavior where relevant. The checks skip dependency builds, shell hooks and deferred feature bodies.
- For refactors, compare system and Home Manager derivations against the baseline. Check generated files and activation behavior where relevant.
- Report platform limits and anything left unverified.

## Write architecture checks

- Test documented interfaces, types, ownership boundaries and conventions.
- Discover directories dynamically. For example, check that each host exports a deployment without listing host names.
- Keep expectations independent of selected features, packages, identities, hardware and settings.
- Keep fixtures minimal and checks deterministic.
