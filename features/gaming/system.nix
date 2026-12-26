{
  flake.modules.nixos.gaming = {
    lib,
    pkgs,
    ...
  }: {
    environment.systemPackages = [
      pkgs.gamescope
      pkgs.usbutils
    ];

    hardware = {
      steam-hardware.enable = lib.mkDefault true;
      uinput.enable = lib.mkDefault true;
      xone.enable = lib.mkDefault true;
    };

    programs = {
      gamemode.enable = lib.mkDefault true;
      steam = {
        enable = lib.mkDefault true;
        extest.enable = lib.mkDefault false;
        extraPackages = [pkgs.hidapi];
        # The upstream extest option preloads the 32-bit library, but SteamRT3 is 64-bit.
        package = lib.mkDefault (pkgs.steam.override {
          extraEnv.LD_PRELOAD = "${pkgs.extest}/lib/libextest.so";
        });
      };
    };

    services = {
      joycond.enable = lib.mkDefault true;
      udev.packages = [pkgs.game-devices-udev-rules];
    };
  };
}
