{
  flake.modules.homeManager.retroarch = {
    programs.retroarch.cores.mesen.enable = true;

    xdg.configFile."retroarch/config/Mesen/Mesen.cfg".text = ''
      # 22 is RetroArch's Core Provided aspect ratio.
      aspect_ratio_index = "22"
      video_scale_integer = "true"
      video_smooth = "false"
      video_shader_enable = "false"
      rewind_enable = "true"
      run_ahead_enabled = "true"
      run_ahead_frames = "1"
      auto_remaps_enable = "true"
      remap_save_on_exit = "false"
    '';

    xdg.configFile."retroarch/config/remaps/Mesen/Mesen.rmp".text = ''
      # RetroPad B (south) -> NES A; RetroPad Y (west) -> NES B.
      input_player1_btn_b = "8"
      input_player1_btn_y = "0"
      # Move Turbo B to the east button instead of giving NES A two buttons.
      input_player1_btn_a = "1"
    '';
  };
}
