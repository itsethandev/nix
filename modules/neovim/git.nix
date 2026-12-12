{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.gitsigns = {
      enable = true;
      settings = let
        signs = {
          add.text = "+";
          change.text = "~";
          delete.text = "-";
          topdelete.text = "-";
        };
      in {
        inherit signs;
        signs_staged = signs;
        on_attach.__raw = ''
          function(bufnr)
            local gitsigns = require("gitsigns")
            vim.keymap.set("n", "[h", function()
              gitsigns.nav_hunk("prev", { target = "all" })
            end, { buffer = bufnr, desc = "Previous Git hunk" })
            vim.keymap.set("n", "]h", function()
              gitsigns.nav_hunk("next", { target = "all" })
            end, { buffer = bufnr, desc = "Next Git hunk" })
          end
        '';
      };
    };

    plugins.codediff = {
      enable = true;
      settings.keymaps.view = {
        prev_hunk = "[h";
        next_hunk = "]h";
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>gd";
        action.__raw = ''
          function()
            local diff = require("codediff.ui.lifecycle")
            if diff.get_session(vim.api.nvim_get_current_tabpage()) then
              local previous = vim.api.nvim_list_tabpages()[vim.fn.tabpagenr("#")]
              if diff.close() and previous and vim.api.nvim_tabpage_is_valid(previous) then
                vim.api.nvim_set_current_tabpage(previous)
              end
            else
              vim.cmd.CodeDiff({ args = { "--inline", "file", "HEAD" } })
            end
          end
        '';
        options.desc = "Toggle unified Git diff";
      }
    ];
  };
}
