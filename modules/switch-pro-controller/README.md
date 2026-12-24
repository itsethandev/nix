# Switch Pro Controller

`modules.nixos.switch-pro-controller` enables Bluetooth by default and retries connections for trusted, bonded original Nintendo Switch Pro Controllers (`057e:2009`).

Hold SYNC and select Pro Controller in Bluetooth settings. For a paired controller, press Home. The service checks the connection after pairing, trust changes, authentication failures, or timeouts. If disconnected, it tries up to twice, waiting three seconds before each attempt.

The service leaves pairing and trust decisions to Bluetooth settings. It cannot repair a missing bond. Check `journalctl -u switch-pro-controller` for retry results.
