# Ovis

`modules.homeManager.ovis` requires `programs.herdr.enable` and a Herdr package on Linux or Apple Silicon macOS. Herdr starts Ovis automatically. Use the plugin actions or `ovis` to start, stop, check status or set up a phone. Nix manages updates.

Non-secret defaults live in `$XDG_CONFIG_HOME/herdr/plugins/config/devswha.ovis/env`: localhost port 7317 and state under `$XDG_CONFIG_HOME/ovis`. Override that file through `xdg.configFile`. Keep tokens and other private overrides in the adjacent writable `.env`, which takes precedence. Pairings, keys, preferences, and other runtime state remain writable and unmanaged.

Activation replaces the plugin registration without deleting the old installation or restarting a running Ovis process. When migrating, use the Stop Ovis action before activation and Start Ovis afterward, or restart Herdr after stopping Ovis.
