{hyprland, ...}: {
  flake.modules.homeManager.opencode = {
    config,
    lib,
    ...
  }: {
    wayland.windowManager.hyprland.settings.bind =
      lib.mkIf (config.programs.opencode.enable && config.programs.opencode.package != null)
      (hyprland.inGhostty config "SUPER + SHIFT + A" (lib.getExe config.programs.opencode.package));
  };
}
