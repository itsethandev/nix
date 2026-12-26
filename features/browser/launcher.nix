{hyprland, ...}: {
  flake.modules.homeManager.browser = {
    config,
    lib,
    ...
  }: let
    launch = chord: args: hyprland.exec chord (lib.escapeShellArgs ([(lib.getExe config.programs.zen-browser.package)] ++ args));
  in {
    wayland.windowManager.hyprland.settings.bind = lib.mkIf (hyprland.isLua config) (lib.mkAfter [
      (launch "SUPER + SHIFT + B" ["--new-window"])
      (launch "SUPER + SHIFT + ALT + B" ["--private-window"])
    ]);
  };
}
