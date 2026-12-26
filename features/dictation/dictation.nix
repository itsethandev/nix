{
  hyprland,
  inputs,
  ...
}: {
  flake.modules.homeManager.dictation = {
    config,
    lib,
    ...
  }: let
    hex = lib.getExe config.programs.hex.package;
    bind = chord: command: flags: hyprland.execWith flags chord "${hex} ${command}";
  in {
    imports = [inputs.hex.homeManagerModules.hex];

    programs.hex = {
      enable = lib.mkDefault true;
      autostart = lib.mkDefault true;
      model = lib.mkDefault "parakeet_unified_en";
      language = lib.mkDefault "en";
      installModel = lib.mkDefault true;
      settings.paste_with_shift = lib.mkDefault true;
      settings = {
        "labs.live_text" = true;
        "labs.spoken_formatting" = true;
        "labs.spoken_symbols" = true;
        "labs.filler_words" = true;
      };
    };

    wayland.windowManager.hyprland.settings.bind = lib.mkIf (hyprland.isLua config) (lib.mkOrder 1100 [
      (bind "SUPER + CTRL + D" "dictation start" {})
      (bind "SUPER + CTRL + ALT + D" "dictation toggle" {})
      (bind "SUPER + CTRL + D" "dictation stop" {release = true;})
      (bind "SUPER + CTRL + R" "annotate toggle" {})
      (bind "SUPER + CTRL + ALT + R" "annotate draw" {})
    ]);
  };
}
