{
  perSystem = {pkgs, ...}: {
    packages.ovis = pkgs.callPackage ./ovis.pkg.nix {};
  };
  flake.modules.homeManager.ovis = {
    config,
    lib,
    pkgs,
    ...
  }: let
    ovis = pkgs.callPackage ./ovis.pkg.nix {};
  in {
    home.packages = [ovis];
    xdg.configFile."herdr/plugins/config/devswha.ovis/env".text = ''
      HOST=127.0.0.1
      PORT=7317
      OVIS_STATE_DIR=${config.xdg.configHome}/ovis
    '';
    home.activation.ovisPlugin = lib.hm.dag.entryAfter ["linkGeneration"] ''
      run ${lib.getExe config.programs.herdr.package} plugin link ${ovis}/lib/ovis --enabled
    '';
    assertions = [
      {
        assertion = config.programs.herdr.enable && config.programs.herdr.package != null;
        message = "The Ovis module requires programs.herdr.enable and a Herdr package.";
      }
    ];
  };
}
