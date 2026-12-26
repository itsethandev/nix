{
  flake.modules.nixos.bluetooth-gamepads = {
    lib,
    pkgs,
    ...
  }: let
    gamepads = pkgs.callPackage ./gamepadctl.pkg.nix {};
  in {
    hardware.bluetooth.enable = lib.mkDefault true;
    environment.systemPackages = [gamepads];
    systemd.services.bluetooth-gamepads = {
      description = "Monitor and balance Bluetooth gamepad report timing";
      wantedBy = ["bluetooth.service"];
      after = ["bluetooth.service"];
      partOf = ["bluetooth.service"];
      serviceConfig = {
        ExecStart = "${gamepads}/bin/gamepadctl daemon";
        RuntimeDirectory = "bluetooth-gamepads";
        Restart = "on-failure";
        RestartSec = 5;
        CapabilityBoundingSet = ["CAP_NET_RAW" "CAP_NET_ADMIN"];
        DevicePolicy = "closed";
        RestrictAddressFamilies = ["AF_BLUETOOTH" "AF_UNIX" "AF_NETLINK"];
        NoNewPrivileges = true;
        ProtectSystem = "strict";
        ProtectHome = true;
        ProtectKernelTunables = true;
        PrivateTmp = true;
      };
    };
  };
}
