# Neovim

The Home Manager module sets Neovim as the default editor with `vi` and `vim` aliases, language servers, formatting, folding, file navigation, and WhichKey hints.

Git reviews compare tracked files with `HEAD`, combining staged and unstaged changes. Use `Space gd` for the current file, `Space gD` for the project, and `Space gp` to preview a hunk inline. Move between hunks with `[h` and `]h`, or between files in the explorer with `[f` and `]f`.

The tabline is hidden. The statusline shows `DIFF` in CodeDiff tabs. Diffs and inline previews show additions in green and deletions in red. Stronger shades mark the changed text within a line.

In CodeDiff, `t` switches layouts, `gc` toggles compact mode, and `q` closes the review. Staging, unstaging, discarding changes, and transferring hunks have no CodeDiff shortcuts.
