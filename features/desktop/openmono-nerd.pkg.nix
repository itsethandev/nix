{
  stdenvNoCC,
  fetchurl,
  unzip,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openmono-nerd";
  version = "1.002";
  src = fetchurl {
    url = "https://github.com/anomalyco/openmono/releases/download/v${finalAttrs.version}/OpenMonoNerd-${finalAttrs.version}.zip";
    hash = "sha256-d+y+P6KSSFQ7Z5+KnbsWcHB0ND3+BvtCvSM/tdEVSeo=";
  };
  nativeBuildInputs = [unzip];
  installPhase = ''
    install -Dm644 -t "$out/share/fonts/truetype" ttf/*.ttf
    mkdir -p "$out/share/doc/openmono-nerd"
    cp -r OFL.txt NERD-FONTS.md licenses "$out/share/doc/openmono-nerd/"
  '';
})
