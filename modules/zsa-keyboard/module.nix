{inputs, ...}: {
  flake.modules.nixos.zsa-keyboard = {
    lib,
    pkgs,
    ...
  }: {
    imports = [
      inputs.zapp.nixosModules.default
    ];

    hardware.keyboard.zsa.enable = lib.mkDefault true;
    programs.zapp = {
      enable = lib.mkDefault true;
      # Upstream's source fileset omits members of the Cargo workspace.
      package = lib.mkOverride 900 (inputs.zapp.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
        src = inputs.zapp.outPath;
        # The localhost tests initialize reqwest's TLS client even over HTTP.
        preCheck =
          (old.preCheck or "")
          + ''
            export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
          '';
      }));
    };
  };
}
