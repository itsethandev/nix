{inputs, ...}: {
  flake.modules.homeManager.desktop = {
    config,
    lib,
    options,
    pkgs,
    ...
  }: {
    gtk.enable = true;
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      x11.enable = true;
      hyprcursor.enable = true;
      name = "Banana";
      package = pkgs.banana-cursor;
      size = 24;
    };
    programs.noctalia.settings.shell.font_family = lib.mkIf (options ? stylix.enable && config.stylix.enable) (lib.mkDefault config.stylix.fonts.sansSerif.name);
  };
  flake.modules.nixos.desktop = {
    config,
    pkgs,
    ...
  }: let
    colors = config.lib.stylix.colors;
    mandelbrust = inputs.mandelbrust.packages.${pkgs.stdenv.hostPlatform.system}.default;
    wallpaper = pkgs.runCommand "mandelbrust-spirals-wallpaper.png" {} ''
      ${mandelbrust}/bin/mandelbrust render \
        --preset spirals \
        --size 3840x2160 \
        --outside-color ${colors.base05} \
        --inside-color ${colors.base01} \
        --output "$out" \
        --quiet
    '';
  in {
    stylix = {
      enable = true;
      polarity = "dark";
      base16Scheme = "${pkgs.base16-schemes}/share/themes/espresso.yaml";
      fonts = {
        monospace = {
          package = pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
            pname = "openmono-nerd";
            version = "1.002";
            src = pkgs.fetchurl {
              url = "https://github.com/anomalyco/openmono/releases/download/v${finalAttrs.version}/OpenMonoNerd-${finalAttrs.version}.zip";
              hash = "sha256-d+y+P6KSSFQ7Z5+KnbsWcHB0ND3+BvtCvSM/tdEVSeo=";
            };
            nativeBuildInputs = [pkgs.unzip];
            installPhase = ''
              install -Dm644 -t "$out/share/fonts/truetype" ttf/*.ttf
              mkdir -p "$out/share/doc/openmono-nerd"
              cp -r OFL.txt NERD-FONTS.md licenses "$out/share/doc/openmono-nerd/"
            '';
          });
          name = "OpenMono Nerd";
        };
        sizes.terminal = 16;
      };
      icons = {
        enable = true;
        package = pkgs.papirus-icon-theme;
        light = "Papirus-Light";
        dark = "Papirus-Dark";
      };
      image = wallpaper;
    };
  };
}
