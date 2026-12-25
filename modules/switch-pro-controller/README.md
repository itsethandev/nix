# Switch Pro Controller

`modules.nixos.switch-pro-controller` enables Bluetooth by default and retries connections for trusted, bonded original Nintendo Switch Pro Controllers (`057e:2009`).

- **Pair:** hold SYNC and select **Pro Controller** in Bluetooth settings.
- **Reconnect:** press Home.
- **Check retries:** run `journalctl -u switch-pro-controller`.

The service checks after pairing, trust changes, authentication failures or timeouts. If disconnected, it retries twice at most, waiting three seconds before each attempt.

Use Bluetooth settings to manage pairing and trust. Retries cannot repair a missing bond.
