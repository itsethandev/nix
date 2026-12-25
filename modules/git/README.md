# Git

`modules.homeManager.git` enables Git, Git LFS, lazygit, and Fish abbreviations for common Git operations.

Set your commit identity:

```nix
programs.git.settings.user = {
  name = "Alex Example";
  email = "alex@example.org";
};
```

New repositories start on `main`. Pulls rebase with autostash. Pushes set the upstream automatically.
