# Herdr

`modules.homeManager.herdr` enables Herdr on Linux and macOS with J/K workspace navigation, terminal colors, and background notification popups off. New panes use the server's `$SHELL` unless overridden through `programs.herdr`.

On Linux, a graphical-session user service maintains the server and leaves an already-running server alone. It does not require Ghostty. Select a graphical session separately for automatic startup. No startup job is added on macOS.

`modules.homeManager.herdr-core` installs `herdr-core` (`hc`), the separate runtime used by the Herdr mobile app over SSH. It does not share sessions with Herdr TUI.
