{lib, ...}: {
  perSystem = {
    pkgs,
    system,
    ...
  }:
    lib.optionalAttrs (lib.hasSuffix "-linux" system) {
      packages.browse = pkgs.callPackage ./browse.pkg.nix {};
    };
  flake.modules.homeManager.agent-browser = {
    config,
    lib,
    pkgs,
    ...
  }: let
    browse = pkgs.callPackage ./browse.pkg.nix {};
  in {
    home.packages = [browse];
    programs.chromium.enable = lib.mkDefault true;
    programs.opencode.settings = lib.mkIf config.programs.opencode.enable {
      mcp.servers.agent-browser = {
        type = "local";
        command = lib.mkDefault [(lib.getExe browse) "mcp"];
      };
    };
  };
}
