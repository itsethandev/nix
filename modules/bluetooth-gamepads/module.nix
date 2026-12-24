{
  flake.modules.nixos.bluetooth-gamepads = {
    lib,
    pkgs,
    ...
  }: let
    gamepads = pkgs.stdenv.mkDerivation {
      name = "bluetooth-gamepads";
      src = ./package;
      nativeBuildInputs = [pkgs.rustc];
      buildInputs = [pkgs.bluez pkgs.systemd];
      buildPhase = ''
        $CC -Wall -Wextra -O2 -c linux.c
        compile() {
          rustc --edition=2024 -D warnings -C link-arg=linux.o \
            -C link-arg=-lbluetooth -C link-arg=-lsystemd main.rs "$@"
        }
        compile -O -o gamepadctl
      '';
      doCheck = true;
      checkPhase = ''
        $CC -Wall -Wextra -UNDEBUG check.c -lbluetooth -lsystemd -o check
        ./check
        compile --test -o tests
        ./tests
      '';
      installPhase = "install -Dm755 gamepadctl $out/bin/gamepadctl";
    };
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
        DeviceAllow = ["char-hidraw r"];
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
