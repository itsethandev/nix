{
  flake.modules.homeManager.neovim.programs.nixvim = {
    keymaps = [
      {
        mode = "x";
        key = "p";
        action = "P";
        options.desc = "Paste and preserve clipboard";
      }
      {
        mode = "x";
        key = "P";
        action = "p";
        options.desc = "Paste and copy replaced text";
      }
    ];
    autoCmd = [
      {
        event = "TextYankPost";
        callback.__raw = ''
          function()
            vim.hl.on_yank({ higroup = "Visual", timeout = 150 })
          end
        '';
      }
    ];
  };
}
