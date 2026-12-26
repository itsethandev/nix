# Neovim

`modules.homeManager.neovim` makes Neovim the default editor and aliases `vi` and `vim`.

Start `nvim` for the home screen or `nvim .` for Oil. Press `Space` and pause for key hints.

With Hyprland Lua and Ghostty enabled, `Super+Shift+N` opens Neovim in a plain terminal.

## Files and buffers

| Keys | Action |
| --- | --- |
| `Space e` / `Space E` | Open the project root / buffer directory in Oil |
| `[b` / `]b` / `Space fb` | Previous / next / choose buffer |
| `Space bd` / `Space bo` | Close this buffer / other unmodified file buffers |
| `Space fs` / `Space fS` | Find file / workspace symbols |
| `Space fd` / `Space fD` | Find file / project diagnostics |

Oil can update imports when the language server supports file renames.

- **Unmodified buffers:** Oil saves import updates automatically. Neovim also reloads external changes.
- **Buffers with pending edits:** save them yourself. Neovim preserves your edits when files change externally.

## Editing

- `Alt-j/k` moves lines or selections. `Alt-h/l` changes indentation or moves character and block selections horizontally.
- In Visual mode, `p` preserves the clipboard; `P` copies the replaced text.
- `diq` deletes inside quotes; `daq` includes the quotes. Use `b`, `a`, `f` or `t` for brackets, arguments, calls or tags.
- `saiw"` quotes a word, `sdq` removes quotes and `srq'` changes them to single quotes.
- `sfq` / `sFq` jump between quotes. `shq` highlights the pair. Use `cl` for the original substitute action.
- Folds start open. `za` toggles, `zM` closes all, `zR` opens all and `zK` previews a closed fold.
- `Ctrl-Space` requests completion immediately. Select with `Ctrl-N/P`, accept with `Ctrl-Y` or dismiss with `Ctrl-E`. `Tab` and `Shift-Tab` navigate snippet placeholders.

## Language tools

| Keys | Action |
| --- | --- |
| `Space cd` | Show line diagnostics. Press again to focus. |
| `Ctrl-D/U` | Scroll diagnostics or completion documentation |
| `Space cr` | Preview a rename. `Enter` applies it and `Esc` cancels. |
| `Space ur` / `Space uh` / `Space ul` | Toggle references / inlay hints / CodeLens |

Capitalize the final letter of a toggle for global changes. `Space uR` also clears buffer overrides.

- ESLint, Oxlint and Biome use project configuration. Install ESLint in the project. Linting leaves fixes unapplied on save.
- Blood files support `gc` comments. `blood lsp` is available on `x86_64-linux`.

## Review changes

Reviews compare tracked files with `HEAD`, combining staged and unstaged edits.

| Keys | Action |
| --- | --- |
| `Space gd` / `Space gD` | Review file / project |
| `Space gp` | Preview a hunk inline |
| `[h` / `]h` | Previous / next hunk |
| `[f` / `]f` | Previous / next file in the explorer |
| `t` / `gc` / `q` | Switch layout / toggle compact mode / exit CodeDiff |

Narrow panes revert to inline view. CodeLens hides during review. Use a separate Git tool to stage or discard changes.
