# Neovim

`modules.homeManager.neovim` makes Neovim the default editor and aliases `vi` and `vim`. Start `nvim` for the home screen or `nvim .` for Oil. Press `Space` and pause for key hints.

## Files and buffers

| Keys | Action |
| --- | --- |
| `Space e` / `Space E` | Open the project root / buffer directory in Oil |
| `[b` / `]b` / `Space fb` | Previous / next / choose buffer |
| `Space bd` / `Space bo` | Close this buffer / other unmodified file buffers |
| `Space fs` / `Space fS` | Find file / workspace symbols |
| `Space fd` / `Space fD` | Find file / project diagnostics |

Oil can update imports when the language server supports file renames. It saves changes to previously clean files automatically. Save buffers with pending edits yourself. External changes also reload only in unmodified buffers.

## Editing

- `Alt-j/k` moves lines or selections. `Alt-h/l` changes indentation or moves character and block selections horizontally.
- In Visual mode, `p` preserves the clipboard; `P` copies the replaced text.
- `diq` deletes inside quotes; `daq` includes the quotes. Use `b`, `a`, `f` or `t` for brackets, arguments, calls or tags.
- `saiw"` quotes a word, `sdq` removes quotes and `srq'` changes them to single quotes. `sfq` / `sFq` jump between quotes; `shq` highlights the pair. Use `cl` for the original substitute action.
- Folds start open. `za` toggles, `zM` closes all, `zR` opens all and `zK` previews a closed fold.
- `Ctrl-Space` requests completion immediately. Select with `Ctrl-N/P`, accept with `Ctrl-Y` or dismiss with `Ctrl-E`. `Tab` and `Shift-Tab` navigate snippet placeholders.

## Language tools

Press `Space cd` twice to focus line diagnostics. Scroll diagnostics or completion documentation with `Ctrl-D/U`. Use `Space cr` to preview a rename, then `Enter` to apply or `Esc` to cancel.

Toggle references, inlay hints and CodeLens with `Space ur`, `Space uh` and `Space ul`. Capitalize the final letter for global changes. `Space uR` also clears buffer overrides.

ESLint, Oxlint and Biome use project configuration. Install ESLint in the project. Linting leaves fixes unapplied on save. Blood files support `gc` comments; `blood lsp` is available on `x86_64-linux`.

## Review changes

`Space gd` reviews the file and `Space gD` reviews the project. Both compare tracked files with `HEAD`, combining staged and unstaged edits. `Space gp` previews a hunk inline. Navigate hunks with `[h` / `]h` and explorer files with `[f` / `]f`.

In CodeDiff, `t` switches layouts, `gc` toggles compact mode and `q` exits. Narrow panes revert to inline view. CodeLens hides during review. Use a separate Git tool to stage or discard changes.
