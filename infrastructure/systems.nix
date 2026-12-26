{inputs, ...}: {
  systems = ["aarch64-linux" "aarch64-darwin" "x86_64-linux"];

  # The flake-parts legacyPackages transposition is disabled.
  perSystem = {system, ...}: {
    _module.args.pkgs = inputs.nixpkgs.legacyPackages.${system};
  };
}
