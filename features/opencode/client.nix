{inputs, ...}: let
  overlay = final: prev: let
    upstream = inputs.opencode.overlays.default final prev;
    # Keep the release version without the flake's commit suffix.
    opencode = upstream.opencode.overrideAttrs (old: {
      version = final.lib.head (final.lib.splitString "+" old.version);
      __intentionallyOverridingVersion = true;
    });
    desktop = upstream.opencode-desktop.override {
      inherit opencode;
      # The release's hashes.json still points to an older Rune revision.
      desktopHashes = final.lib.recursiveUpdate (final.lib.importJSON "${inputs.opencode}/nix/hashes.json").desktop {
        cargoGit."https://github.com/anomalyco/rune#be9106a4ece0e1b6c0dcfface706f5f8272f8732" = "sha256-1910Zrc6xcPbNe8SadENjexA6NdXeo3gdGVJWoLD9oo=";
      };
    };
  in {
    inherit opencode;
    opencode-desktop = desktop.overrideAttrs (old: {
      # Ghostty's Darwin build calls xcrun nmedit; upstream only adds libtool.
      nativeBuildInputs =
        old.nativeBuildInputs
        ++ final.lib.optionals final.stdenv.hostPlatform.isDarwin [final.buildPackages.cctools];
      # Linux release builds require both browser engine revision 71 archive pins.
      env =
        old.env
        // final.lib.optionalAttrs (final.stdenv.hostPlatform.system == "x86_64-linux") {
          OPENCODE_BROWSER_ENGINE_TRUST = "sha256:d73f93f74dfbd2cd3c46975eb06091d4580b5ef5410a0695c491d7d8c0df6122";
          OPENCODE_BROWSER_CEF_TRUST = "sha256:ee19d19d4f5c6d23def5fd7f10172f4717e8cbbd84196ebdc5eaba1ddf1af5b1";
        };
    });
  };
in {
  flake.overlays.opencode = overlay;

  flake.modules.nixos.opencode = {pkgs, ...}: {
    programs.nix-ld = {
      enable = true;
      libraries = (pkgs.extend overlay).opencode-desktop.nixLdLibraries ++ [pkgs.glib pkgs.expat];
    };
  };

  flake.modules.homeManager.opencode = {
    config,
    lib,
    options,
    pkgs,
    ...
  }: let
    opencodePkgs = pkgs.extend overlay;
  in {
    home.packages = [
      (
        if pkgs.stdenv.hostPlatform.isLinux
        then
          pkgs.symlinkJoin {
            name = opencodePkgs.opencode-desktop.name;
            paths = [opencodePkgs.opencode-desktop];
            nativeBuildInputs = [pkgs.makeWrapper];
            # The downloaded Chromium engine uses its own Vulkan loader.
            postBuild = ''
              wrapProgram "$out/bin/opencode-desktop" \
                --prefix XDG_DATA_DIRS : /run/opengl-driver/share
            '';
          }
        else opencodePkgs.opencode-desktop
      )
    ];

    programs.opencode = {
      enable = lib.mkDefault true;
      package = opencodePkgs.opencode;
      mutableSettings = true;
      # Pinned Stylix still selects its theme through the obsolete V1 setting.
      tui = lib.mkIf (options ? stylix.enable && config.stylix.enable) (lib.mkForce {});
      cli = {
        attention.notifications = lib.mkDefault true;
        prompt.image_preview = lib.mkDefault true;
        prompt.paste = lib.mkDefault "full";
        session.image_preview = lib.mkDefault true;
        plugins = lib.mkIf config.programs.herdr.enable [
          "${config.xdg.configHome}/opencode/herdr-opencode"
        ];
        theme.name = lib.mkIf (options ? stylix.enable && config.stylix.enable) (lib.mkDefault "stylix");
      };
      context = ../../static/ai/AGENTS.md;
      commands = ../../static/ai/prompts;
      skills = inputs.its-skills + "/skills";
      settings.plugins = ["opencode-mobile-notifications@0.1.2"];
      settings.permissions = lib.mkDefault [
        {
          action = "question";
          resource = "*";
          effect = "deny";
        }
        {
          action = "websearch";
          resource = "*";
          effect = "allow";
        }
        {
          action = "webfetch";
          resource = "*";
          effect = "allow";
        }
      ];
    };
  };
}
