{
  flake.modules.homeManager.neovim.programs.nixvim = let
    diffColors = {
      line_insert = "#213f30";
      line_delete = "#50292e";
      char_insert = "#296442";
      char_delete = "#853841";
    };
  in {
    highlightOverride = {
      GitSignsAddPreview.bg = diffColors.line_insert;
      GitSignsDeleteVirtLn.bg = diffColors.line_delete;
      GitSignsAddInline.bg = diffColors.char_insert;
      GitSignsChangeInline.bg = diffColors.char_insert;
      GitSignsDeleteVirtLnInline.bg = diffColors.char_delete;
    };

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
        base = "HEAD";
        inherit signs;
        signs_staged_enable = false;
        on_attach.__raw = ''
          function(bufnr)
            local gitsigns = require("gitsigns")
            vim.keymap.set("n", "[h", function()
              gitsigns.nav_hunk("prev")
            end, { buffer = bufnr, desc = "Previous Git hunk" })
            vim.keymap.set("n", "]h", function()
              gitsigns.nav_hunk("next")
            end, { buffer = bufnr, desc = "Next Git hunk" })
            vim.keymap.set("n", "<leader>gp", gitsigns.preview_hunk_inline, {
              buffer = bufnr, desc = "Preview Git hunk inline",
            })
          end
        '';
      };
    };

    plugins.codediff = {
      enable = true;
      settings.highlights = diffColors;
      settings.keymaps = {
        view = {
          prev_hunk = "[h";
          next_hunk = "]h";
          diff_get = false;
          diff_put = false;
          toggle_stage = false;
          stage_hunk = false;
          unstage_hunk = false;
          discard_hunk = false;
        };
        explorer = {
          stage_all = false;
          unstage_all = false;
          restore = false;
        };
        conflict = {
          discard = false;
          discard_all = false;
          diffget_incoming = false;
          diffget_current = false;
        };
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
        options.desc = "Toggle file Git diff";
      }
      {
        mode = "n";
        key = "<leader>gD";
        action = "<cmd>CodeDiff --inline HEAD<cr>";
        options.desc = "Open project Git diff";
      }
    ];
  };
}
