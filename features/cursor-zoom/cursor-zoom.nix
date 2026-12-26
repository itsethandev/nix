{lib, ...}: {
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
    wayland.windowManager.hyprland.settings.bind = lib.mkIf config.wayland.windowManager.hyprland.enable (lib.mkOrder 1501 (map (binding: {
        _args = [binding.chord (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${lib.generators.toLua {} "${lib.getExe hyprzoom} ${binding.factor}"})")];
      }) [
        {
          chord = "SUPER + mouse_down";
          factor = "0.8";
        }
        {
          chord = "SUPER + mouse_up";
          factor = "1.25";
        }
        {
          chord = "SUPER + mouse:274";
          factor = "0";
        }
      ]));
  };
}
