{
  autoPatchelfHook,
  fetchurl,
  lib,
  makeWrapper,
  stdenvNoCC,
  xdg-utils,
}: let
  releases = {
    x86_64-linux = {
      target = "linux-x64-baseline";
      sha256 = "3188ffbdc16db06365b228b9d9bf189e7cabed6b165acb545e7c0063c4011f68";
    };
    aarch64-linux = {
      target = "linux-arm64";
      sha256 = "62098dc6f314701db4ad1670697270463e24cc7642e87c34f66be2727c641764";
    };
  };
  release = releases.${stdenvNoCC.hostPlatform.system};
in
  stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "opencode-browse";
    version = "0.5.2";
    src = fetchurl {
      url = "https://anoma.ly/release/browse/files/${release.sha256}/opencode-browse-${release.target}-${finalAttrs.version}.tgz";
      inherit (release) sha256;
    };
    nativeBuildInputs = [autoPatchelfHook makeWrapper];
    installPhase = ''
      runHook preInstall
      install -Dm755 bin/browse "$out/libexec/browse"
      install -Dm644 LICENSE "$out/share/doc/opencode-browse/LICENSE"
      makeWrapper "$out/libexec/browse" "$out/bin/browse" \
        --set OPENCODE_BROWSER_AUTO_UPDATE off \
        --prefix PATH : ${lib.makeBinPath [xdg-utils]}
      runHook postInstall
    '';
    meta = {
      description = "MCP server connecting AI agents to your Chromium browser";
      homepage = "https://github.com/anomalyco/browse";
      license = lib.licenses.mit;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainProgram = "browse";
      platforms = builtins.attrNames releases;
    };
  })
