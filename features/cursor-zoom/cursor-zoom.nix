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
      packages.hyprzoom = pkgs.callPackage ./hyprzoom.pkg.nix {};
    };
  flake.modules.homeManager.cursor-zoom = {
    config,
    lib,
    pkgs,
    ...
  }: let
    hyprzoom = pkgs.callPackage ./hyprzoom.pkg.nix {};
  in {
    wayland.windowManager.hyprland.settings.bind = lib.mkIf (hyprland.isLua config) (lib.mkOrder 1501 [
      (hyprland.exec "SUPER + mouse_down" "${lib.getExe hyprzoom} 0.8")
      (hyprland.exec "SUPER + mouse_up" "${lib.getExe hyprzoom} 1.25")
      (hyprland.exec "SUPER + mouse:274" "${lib.getExe hyprzoom} 0")
    ]);
  };
}
