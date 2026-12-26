# Steam Frame

`modules.nixos.steam-frame` dedicates a wireless adapter to the Steam Frame connection profile. Supply your regulatory country and adapter MAC address:

```nix
steamFrame = {
  countryCode = "US";
  adapterMacAddress = "02:00:00:00:00:01";
};
```

- NetworkManager uses wpa_supplicant. Both the kernel and supplicant use the selected country.
- Steam hardware support is enabled. Set `programs.steam.remotePlay.openFirewall = true;` on the host to allow Remote Play.
- Hotplugging the adapter leaves the shared supplicant running to preserve other Wi-Fi connections.
