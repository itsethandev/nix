{lib, ...}: {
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
    wayland.windowManager.hyprland.settings = lib.mkIf config.wayland.windowManager.hyprland.enable {
      bind = lib.mkAfter (map (binding: {
          _args = [binding.chord (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${lib.generators.toLua {} "${lib.getExe omasnap}${binding.arguments}"})")];
        }) [
          {
            chord = "SUPER + CTRL + P";
            arguments = " --capture-fullscreen";
          }
          {
            chord = "SUPER + CTRL + ALT + P";
            arguments = "";
          }
        ]);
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
