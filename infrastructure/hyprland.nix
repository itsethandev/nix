{lib, ...}: let
  bindWith = flags: chord: dispatcher: {
    _args = [chord (lib.generators.mkLuaInline dispatcher)] ++ lib.optional (flags != {}) flags;
  };
  execWith = flags: chord: command:
    bindWith flags chord "hl.dsp.exec_cmd(${lib.generators.toLua {} command})";
in {
  _module.args.hyprland = rec {
    isLua = config: let
      wm = config.wayland.windowManager.hyprland;
    in
      wm.enable && wm.configType == "lua";
    inherit bindWith execWith;
    bind = bindWith {};
    exec = execWith {};
    inGhostty = config: chord: command: let
      terminal = config.programs.ghostty;
    in
      lib.mkIf (isLua config && terminal.enable && terminal.package != null) (lib.mkAfter [
        (exec chord (lib.escapeShellArgs [(lib.getExe terminal.package) "-e" command]))
      ]);
  };
}
