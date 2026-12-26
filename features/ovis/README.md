# Ovis

`modules.homeManager.ovis` requires `programs.herdr.enable` and a Herdr package on Linux or Apple Silicon macOS.

Herdr starts Ovis automatically. Use the plugin actions or `ovis` to start, stop, check status or set up a phone. Nix manages updates.

## Settings

Under `$XDG_CONFIG_HOME/herdr/plugins/config/devswha.ovis/`:

- `env` sets localhost port 7317 and the state directory `$XDG_CONFIG_HOME/ovis`. Override non-secret defaults through `xdg.configFile`.
- `.env` takes precedence. Store tokens and private overrides in this writable file.

Pairings, keys and preferences stay writable outside Nix management.

## Migrate an existing installation

1. Select **Stop Ovis**.
2. Activate the configuration. This replaces the plugin registration but leaves the old installation and any running process alone.
3. Select **Start Ovis** or restart Herdr.
