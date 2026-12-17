{
  flake.modules.homeManager.bun = {
    config,
    lib,
    pkgs,
    ...
  }: let
    # Prefer the libsecret-enabled binary when other features also install Bun.
    bun =
      if pkgs.stdenv.hostPlatform.isLinux
      then
        lib.hiPrio (pkgs.symlinkJoin {
          name = pkgs.bun.name;
          paths = [pkgs.bun];
          nativeBuildInputs = [pkgs.makeWrapper];
          postBuild = ''
            wrapProgram "$out/bin/bun" \
              --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [pkgs.glib pkgs.libsecret]}
          '';
        })
      else pkgs.bun;
  in {
    home.packages = [bun];
    home.sessionPath = lib.optionals pkgs.stdenv.hostPlatform.isLinux ["${config.home.homeDirectory}/.cache/.bun/bin"];
  };
}
