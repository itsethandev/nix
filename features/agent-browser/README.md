# Agent browser

`modules.homeManager.agent-browser` installs [Browse](https://github.com/anomalyco/browse) and enables Chromium on x86_64 and aarch64 Linux.

- Nix manages CLI updates. Browse's automatic updater is disabled.
- You control the default browser, profiles, extensions and pairing.
- If enabled, OpenCode connects to `browse mcp` automatically. Browser access still requires permission.

## Pair Chromium after activation

1. Install the Browse extension from the Chrome Web Store.
2. Run `browse pair`.
3. Open the extension's options and enter the code under **Pair with a code**.
4. Keep Chromium open while using the MCP server.

Skip `browse install`. Nix already manages the package and OpenCode configuration.

The CLI is also available as `packages.<system>.agent-browser` on supported Linux systems.
