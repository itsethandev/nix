{
  hyprland,
  config,
  inputs,
  ...
}: {
  home.turing = {
    pkgs,
    lib,
    ...
  } @ home: {
    imports = with config.flake.modules.homeManager; [
      agent-browser
      agent-tools
      browser
      bun
      claude-desktop
      color-picker
      cursor-zoom
      desktop
      development-tools
      dictation
      diff-review
      direnv
      discord
      file-manager
      file-viewers
      gaming
      ghostty
      git
      herdr
      javascript-toolchain
      music
      neovim
      opencode
      ovis
      password-manager
      pi
      recording
      retroarch
      rust-toolchain
      screenshots
      terminal
      vite-plus
    ];
    home = {
      packages = with pkgs; [
        # Opus 5.6 requires Claude Code 2.1.354 or newer.
        (claude-code.override (lib.optionalAttrs (lib.versionOlder claude-code.version "2.1.358") {
          manifest = {
            version = "2.1.358";
            platforms.linux-x64 = {
              binary = "claude.zst";
              checksum = "b6c7bb2d1f4e027908d26d995486368c4e28b394a9f2534d3dadfbc1660b3612";
            };
          };
        }))
        codex
        cogfly
        dolphin-emu
        gcc
        inputs.helium.packages.${stdenv.hostPlatform.system}.helium
        javaPackages.compiler.temurin-bin.jre-25
        obsidian
        pkg-config
        playwright-test
      ];
      username = "ethan";
      homeDirectory = "/home/ethan";
      stateVersion = "25.11";
    };
    programs.btop.enable = true;
    programs.home-manager.enable = true;
    wayland.windowManager.hyprland.settings.bind = let
      # XKB maps the keyboard's F13 to XF86Tools; match its keycode instead.
      chord = "SUPER + CTRL + ALT + SHIFT + code:191";
      hex = lib.getExe home.config.programs.hex.package;
    in [
      (hyprland.execWith {release = true;} chord "${hex} dictation stop")
      (hyprland.bind chord ''hl.dsp.global("discord:discord-push-to-mute")'')
      (hyprland.exec chord "${hex} dictation start")
    ];
    stylix.targets.rofi.enable = false;
    programs.git.settings.user = {
      email = "turing@itsEthan.dev";
      name = "Ethan Brady";
    };
    programs.fish.shellAbbrs.pic = "pi -e npm:@agent-sh/computer-use-linux";
  };
}
