{lib, ...}: {
  perSystem = {
    pkgs,
    system,
    ...
  }:
    lib.optionalAttrs (lib.hasSuffix "-linux" system) {packages.vite-plus = pkgs.callPackage ./vite-plus.pkg.nix {};};
  flake.modules.homeManager.vite-plus = {pkgs, ...}: {
    home.packages = [(pkgs.callPackage ./vite-plus.pkg.nix {})];
    xdg.configFile."vite-plus/config.json".text = builtins.toJSON {
      nodeShimMode = "system_first";
      packageManagerShimModes = {
        npm = "system_first";
        pnpm = "system_first";
        yarn = "system_first";
        bun = "system_first";
      };
    };
  };
}
