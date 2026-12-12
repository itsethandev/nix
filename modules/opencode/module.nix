{inputs, ...}: let
  overlay = final: prev: {
    opencode = prev.opencode.overrideAttrs (finalAttrs: old: {
      version = "2.5.1";
      src = final.fetchFromGitHub {
        owner = "anomalyco";
        repo = "opencode";
        tag = "v${finalAttrs.version}";
        hash = "sha256-X+eH+8sXI22E69d5zDWLtISmPag/T/32Q8qt7euEM2c=";
      };
      # The release's dependency hashes do not match the tagged lockfile with our pinned Bun.
      node_modules = let
        hashes = {
          x86_64-linux = "sha256-DnYqeOBQPbAoC2X6xAHTzvKLSrX3ns3y6Asi9fpJAu8=";
          aarch64-linux = "sha256-kMJT+JS4PHtnV42JpjNrNETRMwcJhG7f2U4n7jb0Nyc=";
          aarch64-darwin = "sha256-TuLM+ptqNDqsEwFsybaNqzfyIjcTiGVkdumGLA4rLB8=";
        };
      in
        final.callPackage (finalAttrs.src + "/nix/node_modules.nix") {
          hash = hashes.${final.stdenv.hostPlatform.system};
        };
      # The Nix wrapper already puts ripgrep on PATH.
      buildPhase =
        builtins.replaceStrings
        ["--single --skip-install"]
        ["--single --skip-install --skip-ripgrep"]
        old.buildPhase;
    });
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
