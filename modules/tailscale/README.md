# Tailscale

`modules.nixos.tailscale` enables Tailscale. Supply enrollment and interface-specific firewall access rules separately through upstream options.

## Serve local HTTP over HTTPS

1. Enroll the node and enable HTTPS certificate provisioning in the tailnet.
2. Set `serveHostname` to the node's Tailscale-assigned DNS name. The module cannot register domains or provision arbitrary certificates.
3. Map each external HTTPS port to a local HTTP port:

```nix
services.tailscale = {
  serveHostname = "host.example.ts.net";
  httpsProxies = {
    "443" = 7317;
    "3000" = 3000;
  };
};
```

For example, `"443" = 7317;` sends requests for `/` on HTTPS port 443 to `http://127.0.0.1:7317`.

Hosts own routes and DNS names. Application modules own local listeners.

For more complex routes, add native `ServeConfig` settings as Nix attributes in `services.tailscale.serveConfig`.

## Replace or clear routes

**Applying a configuration replaces all Serve and Funnel settings.** Manual changes last until the next boot, Tailscale restart or configuration change.

| Goal | Configuration |
| --- | --- |
| Preserve existing routes without managing them | Remove all proxy declarations and leave `serveConfig = null` (default). |
| Clear all routes | Remove all proxy declarations, set `serveConfig = {};` and activate before removing management. |

Stopping or removing `tailscale-serve` leaves persisted settings intact.

The unit uses the undocumented `serve set-raw` command because `serve set-config` handles only named Tailscale Services.
