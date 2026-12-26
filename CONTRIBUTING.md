# Maintaining the Nix configuration

## Before editing

Read the Nix that controls the behavior you want to change.

## Place a change

Put every Nix file except `flake.nix` under one of these roots. The flake automatically imports all except `*.pkg.nix` as flake-parts modules.

- [Features](features/CONTRIBUTING.md) own reusable behavior.
- [Hosts](hosts/CONTRIBUTING.md) select features and supply deployment settings.
- [Development shells](shells/CONTRIBUTING.md) provide project environments.
- [Infrastructure](infrastructure/CONTRIBUTING.md) handles discovery, evaluation and checks.

## Name files and directories

Under `features/`, `hosts/` and `shells/`, each immediate Nix file or directory owns one feature, deployment or shell.

- Start with a file. Use a directory for multiple files, assets or local guidance.
- Match the export to the file stem or directory name: `shells/js.nix` exports `devShells.js`.
- Nest implementation details inside their owner. Keep independent units directly under their root. Group them by topic in the README.
- Name files by responsibility. No entry filename is required.
- Keep private assets with their owner. Reserve `static/` for shared assets.

## Compose through native modules

Follow the [dendritic pattern](https://github.com/mightyiam/dendritic). A feature owns how a capability works. A host decides which machines and users receive it.

- Keep a feature's system and user implementations together. Export each through a typed option.
- Use native imports and module merging first. Add custom composition only when these cannot express a concrete deployment need.
- Solve the underlying problem at the narrowest useful scope. For example, package a missing runtime dependency with the application that needs it.

For example, [appearance.nix](features/appearance.nix) exports `flake.modules.darwin.appearance`. The export sets the class (`darwin`) and name (`appearance`).

## Write Nix

- Use lowercase kebab-case for configuration paths: `steam-frame/steam-frame.nix`.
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

The [checks](infrastructure/checks.nix) cover layout, documentation links, formatting and output contracts. They evaluate package and shell derivations.

### What to verify separately

- Evaluate affected deployments. Test independent consumers as needed.
- Check runtime behavior where relevant. The checks skip dependency builds, shell hooks and deferred feature bodies.
- For refactors, check system and Home Manager derivations, generated files and activation behavior where relevant.
- Report platform limits and anything left unverified.

## Write architecture checks

- Automate rules that can be checked reliably. Leave judgments about cohesion and simplicity to review.
- Test documented interfaces, types, ownership boundaries and conventions.
- Discover directories dynamically. For example, check that each host exports a deployment without listing host names.
- Keep expectations independent of selected features, packages, identities, hardware and settings.
- Keep fixtures minimal and checks deterministic.
