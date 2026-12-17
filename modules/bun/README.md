# Bun

`modules.homeManager.bun` installs Bun from nixpkgs. On Linux it adds `~/.cache/.bun/bin` to the session path and makes libsecret available to `Bun.secrets`. The desktop session must provide an unlocked Secret Service collection to store credentials. Supported systems are x86_64 Linux, aarch64 Linux, and aarch64 macOS.
