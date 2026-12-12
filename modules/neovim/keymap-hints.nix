{
  flake.modules.homeManager.neovim.programs.nixvim.plugins.which-key = {
    enable = true;
    settings = {
      triggers = map (key: {
        __unkeyed-1 = key;
        mode = "n";
      }) ["<leader>c" "g" "[" "]"];

      plugins = {
        marks = false;
        registers = false;
        spelling.enabled = false;
        presets = false;
      };

      spec = [
        {
          __unkeyed-1 = "<leader>c";
          group = "Code";
        }
      ];

      filter.__raw = ''
        function(mapping)
          local key = vim.keycode(mapping.lhs)
          local code = (vim.g.mapleader or "\\") .. "c"
          return vim.list_contains({
            code, code .. "a", code .. "c", code .. "d", code .. "l", code .. "r",
            "gd", "gD", "gy", "gI", "gr", "gK",
            "[d", "]d",
          }, key)
        end
      '';
    };
  };
}
