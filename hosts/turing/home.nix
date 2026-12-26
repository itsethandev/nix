{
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
      {
        _args = [
          chord
          (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${lib.generators.toLua {} "${hex} dictation stop"})")
          {release = true;}
        ];
      }
      {_args = [chord (lib.generators.mkLuaInline "hl.dsp.global(\"discord:discord-push-to-mute\")")];}
      {_args = [chord (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${lib.generators.toLua {} "${hex} dictation start"})")];}
    ];
    stylix.targets.rofi.enable = false;
    programs.git.settings.user = {
      email = "turing@itsEthan.dev";
      name = "Ethan Brady";
    };
    programs.fish.shellAbbrs.pic = "pi -e npm:@agent-sh/computer-use-linux";
  };
}
