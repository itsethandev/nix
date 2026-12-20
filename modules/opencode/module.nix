{inputs, ...}: let
  overlay = final: _: let
    version = "2.6.6";
    src = final.fetchFromGitHub {
      owner = "anomalyco";
      repo = "opencode";
      tag = "v${version}";
      hash = "sha256-auOGbFQFl1APLnj6zF1GBdrsuwi7ee1/k46HgS/+O/4=";
    };
  in {
    opencode = (final.callPackage (src + "/nix/opencode.nix") {}).overrideAttrs {
      # Upstream appends "+dirty" when building outside its flake.
      inherit version;
      __intentionallyOverridingVersion = true;
    };
    opencode-desktop = final.callPackage (src + "/nix/desktop.nix") {
      # The release's hashes.json still points to an older Rune revision.
      desktopHashes = final.lib.recursiveUpdate (final.lib.importJSON (src + "/nix/hashes.json")).desktop {
        cargoGit."https://github.com/anomalyco/rune#be9106a4ece0e1b6c0dcfface706f5f8272f8732" = "sha256-1910Zrc6xcPbNe8SadENjexA6NdXeo3gdGVJWoLD9oo=";
      };
    };
  };
in {
  flake.overlays.opencode = overlay;

  flake.modules.homeManager.opencode = {
    config,
    lib,
    options,
    pkgs,
    ...
  }: let
    opencodePkgs = pkgs.extend overlay;
  in {
    home.packages = [opencodePkgs.opencode-desktop];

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
