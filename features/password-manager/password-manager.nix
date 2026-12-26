{hyprland, ...}: {
  flake.modules.nixos.password-manager.programs = {
    _1password.enable = true;
    _1password-gui.enable = true;
  };
  flake.modules.homeManager.password-manager = {
    config,
    lib,
    pkgs,
    ...
  }: {
    home.packages = [pkgs._1password-gui];
    wayland.windowManager.hyprland.settings.bind = lib.mkIf (hyprland.isLua config) (lib.mkAfter [
      (hyprland.exec "SUPER + SHIFT + slash" (lib.getExe pkgs._1password-gui))
    ]);
  };
}
