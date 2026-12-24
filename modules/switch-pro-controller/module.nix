{
  flake.modules.nixos.switch-pro-controller = {
    lib,
    pkgs,
    ...
  }: let
    python = pkgs.python3.withPackages (p: [p.dbus-python p.pygobject3]);
  in {
    hardware.bluetooth.enable = lib.mkDefault true;
    systemd.services.switch-pro-controller = {
      description = "Retry Bluetooth connections to Nintendo Switch Pro Controllers";
      wantedBy = ["bluetooth.service"];
      after = ["bluetooth.service"];
      partOf = ["bluetooth.service"];
      serviceConfig = {
        ExecStart = "${python}/bin/python3 -u ${./reconnect.py}";
        DynamicUser = true;
        Restart = "on-failure";
      };
    };
  };
}
