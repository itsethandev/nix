{
  inputs,
  lib,
  ...
}: {
  perSystem = {system, ...}:
    lib.optionalAttrs (system == "x86_64-linux") {
      packages.claude-desktop = let
        pkgs = import inputs.nixpkgs {
          inherit system;
          config.allowUnfreePredicate = pkg: lib.getName pkg == "claude-desktop";
        };
      in
        pkgs.callPackage ./claude-desktop.pkg.nix {};
    };

  flake.modules.homeManager.claude-desktop = {pkgs, ...}: {home.packages = [(pkgs.callPackage ./claude-desktop.pkg.nix {})];};
}
