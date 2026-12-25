# Neovim

Launch `nvim` without a file for the home screen. Use `f` to find files, `/` to search text, `n` for a new file, `r` for project history, `e` for Oil, or `q` to quit. Number keys open the listed recent files.

Commands (`:`) and searches (`/`, `?`) open in a floating bar. Use `Tab` to cycle through command suggestions.

The editor, gutter, panels, and statusline use the terminal's background. When the terminal reports its color via OSC 11, Neovim shades the panels and current line to match and adjusts text contrast. If the reported background is too light for the theme, Neovim uses an opaque dark background. A bold line number marks the current line, and the mode name changes color in the statusline.

The Home Manager module sets Neovim as the default editor with `vi` and `vim` aliases, language servers, formatting, folding, file navigation, and WhichKey hints.

A single vertical guide marks the current indentation block across wrapped lines. If a split is too narrow to fit the guide beside the text, the guide hides for that buffer.

Buffers open with all folds expanded. Only closed folds show a chevron in the gutter. Use `za` to toggle a fold, `zM` to close all folds, `zR` to open them, and `zK` to preview a closed fold.

Insert-mode suggestions appear after two characters and a 250 ms pause. `Ctrl-Space` and language server triggers such as `.` request suggestions immediately. Use `Ctrl-N` and `Ctrl-P` to select, `Ctrl-Y` to accept, and `Ctrl-E` to dismiss. Documentation appears after 400 ms; scroll it with `Ctrl-D` and `Ctrl-U`. `Tab` and `Shift-Tab` move between snippet placeholders.

Insert mode automatically pairs parentheses, square brackets, braces, single and double quotes, and backticks. In HTML, JSX, and TSX, typing `>` completes an opening tag and inserts its closing tag.

`mini.ai` adds text objects for quotes (`q`), brackets (`b`), arguments (`a`), function calls (`f`), and tags (`t`). For example, `diq` deletes the text inside quotes and `daq` also removes the quotes.

`mini.surround` uses `s` as a prefix. Use `saiw"` to quote a word, `sdq` to remove the quotes, and `srq'` to replace them with single quotes. `sfq` and `sFq` jump to the right and left quotes, and `shq` highlights the pair. Use `cl` for the original substitute command.

In Visual mode, `p` pastes without changing the clipboard and `P` copies the replaced text to the clipboard. Yanked text flashes in the selection color for 150 ms.

`Alt-j` and `Alt-k` move the current line or selection down and up. `Alt-h` and `Alt-l` shift indentation left and right, or move a character or block selection horizontally.

In JSX and TSX, link destinations are underlined and anchor labels use normal text.

Blood files (`.blood`) use Tree-sitter highlighting and indentation, with `gc` for line comments. On `x86_64-linux`, `blood lsp` provides hover information, go-to-definition, and symbol search.

In normal mode, moving onto a symbol immediately requests its references from the language server. Matches in the current buffer get a muted underline. `Space ur` toggles highlighting for the buffer. `Space uR` toggles it globally and resets buffer overrides.

Diagnostics use colored gutter icons and undercurls. `Space cd` shows the current line's diagnostics in severity order, with the source and code when available. Press it again to focus the popup and scroll with `Ctrl-D` and `Ctrl-U`.

ESLint, Oxlint, and Biome report diagnostics in projects that configure them. ESLint needs the project's ESLint installation. Linting does not apply fixes on save.

When the language server supports renaming, press `Space cr` on a symbol and type a new name to preview the changes. Press `Enter` to apply or `Esc` to cancel.

`nvim .` opens the current directory in Oil. `Space e` opens the project root and `Space E` opens the buffer's directory in a floating window. When you move or rename files in Oil, an active language server with file rename support can update imports. Oil saves those updates automatically in files that had no unsaved edits. Save already modified buffers yourself.

Inlay hints and CodeLens start off. Toggle them in the current buffer with `Space uh` and `Space ul`, or globally with `Space uH` and `Space uL`.

Use `[b` and `]b` to move between buffers and `Space fb` to pick one. `Space bd` closes the current buffer. `Space bo` closes other unmodified file buffers, keeping unsaved edits and terminals open.

Neovim restores the last cursor position when reopening a file. It checks for external edits when focus returns, a terminal closes, you enter a buffer, or the cursor rests in Normal mode. Only unmodified files reload automatically.

Use `Space fs` to find symbols and `Space fd` to find diagnostics in the current file. `Space fS` searches workspace symbols as you type. `Space fD` lists project diagnostics, including workspace results when the language server supports them.

Git reviews compare tracked files with `HEAD`, combining staged and unstaged changes. Use `Space gd` for the current file, `Space gD` for the project, and `Space gp` to preview a hunk inline. Move between hunks with `[h` and `]h`, or between files in the explorer with `[f` and `]f`.

The tabline is hidden. CodeDiff tabs show `DIFF` in the statusline and hide CodeLens until you return to editing. Diffs and inline previews tint added lines green and deleted lines red, using the terminal palette when Stylix is enabled.

In CodeDiff, `t` switches layouts, `gc` toggles compact mode, and `q` closes the review. When resizing leaves fewer than 48 columns for a diff pane, the review switches back to inline. Staging, unstaging, discarding changes, and transferring hunks have no CodeDiff shortcuts.
