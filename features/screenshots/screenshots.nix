{
  hyprland,
  lib,
  ...
}: {
  perSystem = {
    pkgs,
    system,
    ...
  }:
    lib.optionalAttrs (lib.hasSuffix "-linux" system) {
      packages.omasnap = pkgs.callPackage ./omasnap.pkg.nix {};
    };

  flake.modules.homeManager.screenshots = {
    config,
    lib,
    pkgs,
    ...
  }: let
    omasnap = pkgs.callPackage ./omasnap.pkg.nix {};
  in {
    home.packages = [omasnap];
    wayland.windowManager.hyprland.settings = lib.mkIf (hyprland.isLua config) {
      bind = lib.mkAfter [
        (hyprland.exec "SUPER + CTRL + P" "${lib.getExe omasnap} --capture-fullscreen")
        (hyprland.exec "SUPER + CTRL + ALT + P" (lib.getExe omasnap))
      ];
      layer_rule = lib.mkAfter [
        {
          name = "omasnap";
          match.namespace = "^omasnap$";
          no_anim = true;
          animation = "none";
        }
      ];
    };
  };
}
