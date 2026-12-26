{hyprland, ...}: {
  flake.modules.darwin.ghostty = {
    config,
    lib,
    ...
  }: {
    homebrew = {
      casks = ["ghostty"];
      enable = true;
      enableBashIntegration = true;
      enableFishIntegration = true;
      enableZshIntegration = true;
    };
    services.aerospace.settings.on-window-detected = lib.mkIf config.services.aerospace.enable [
      {
        "if".app-id = "com.mitchellh.ghostty";
        run = ["layout tiling"];
      }
    ];
    services.aerospace.settings.mode.main.binding."cmd-shift-enter" = lib.mkIf config.services.aerospace.enable (lib.mkDefault "exec-and-forget /usr/bin/open -na Ghostty");
  };
  flake.modules.homeManager.ghostty = {
    config,
    lib,
    ...
  }: {
    programs.ghostty = {
      clearDefaultKeybinds = true;
      enable = true;
      enableFishIntegration = true;
      installBatSyntax = false;
      settings = {
        confirm-close-surface = false;
        copy-on-select = true;
        keybind = [
          "super+q=quit"
          "super+n=new_window"
          "ctrl+shift+,=reload_config"
          "shift+insert=paste_from_clipboard"
          "ctrl+shift+v=paste_from_clipboard"
          "ctrl+insert=copy_to_clipboard"
          "ctrl+shift+-=decrease_font_size:1"
          "ctrl+shift+==increase_font_size:1"
          "ctrl+shift+0=reset_font_size"
        ];
        quick-terminal-position = "center";
        quick-terminal-size = "90%,90%";
        selection-clear-on-copy = true;
        window-padding-color = "extend";
        window-padding-x = 4;
        window-save-state = "always";
      };
    };

    wayland.windowManager.hyprland.settings = lib.mkIf (hyprland.isLua config && config.programs.ghostty.package != null) {
      bind = lib.mkAfter (
        let
          ghostty = lib.getExe config.programs.ghostty.package;
        in
          [(hyprland.exec "SUPER + SHIFT + Return" ghostty)]
          ++ lib.optional (config.programs.herdr.enable && config.programs.herdr.package != null)
          (hyprland.exec "SUPER + SHIFT + ALT + Return" (lib.escapeShellArgs [ghostty "-e" (lib.getExe config.programs.herdr.package)]))
      );
      window_rule = lib.mkAfter [
        {
          name = "ghostty-opacity";
          match.class = "com.mitchellh.ghostty";
          opacity = 0.875;
        }
      ];
    };
  };
}
