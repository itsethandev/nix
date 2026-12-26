{hyprland, ...}: {
  flake.modules.homeManager.neovim = {
    config,
    lib,
    ...
  }: {
    wayland.windowManager.hyprland.settings.bind =
      lib.mkIf config.programs.nixvim.enable
      (hyprland.inGhostty config "SUPER + SHIFT + N" (lib.getExe' config.programs.nixvim.build.package "nvim"));
  };
}
