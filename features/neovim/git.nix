{
  flake.modules.homeManager.neovim = {
    config,
    lib,
    options,
    ...
  }: let
    colors = config.lib.stylix.colors;
    tint = accent: fallback:
      if options ? stylix.enable && config.stylix.enable
      then
        "#"
        + lib.concatMapStrings (channel: let
          value = base: lib.toInt colors."${base}-rgb-${channel}";
          mixed = builtins.div (4 * value "base00" + value accent) 5;
        in
          lib.fixedWidthString 2 "0" (lib.toHexString mixed)) ["r" "g" "b"]
      else fallback;
    added = tint "base0B" "#454a37";
    removed = tint "base08" "#4e3434";
  in {
    programs.nixvim = {
      highlightOverride = {
        GitSignsAddPreview.bg = added;
        GitSignsDeleteVirtLn.bg = removed;
        GitSignsAddInline.bg = added;
        GitSignsChangeInline.bg = added;
        GitSignsDeleteVirtLnInline.bg = removed;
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
        luaConfig.post = ''
          -- Keep both panes aligned: return to inline mode instead of wrapping one side.
          vim.api.nvim_create_autocmd({ "VimResized", "TabEnter" }, {
            callback = function()
              local tab = vim.api.nvim_get_current_tabpage()
              local session = require("codediff.ui.lifecycle").get_session(tab)
              if session and session.layout == "side-by-side" and not session.result_win
                and vim.api.nvim_win_is_valid(session.modified_win)
                and vim.api.nvim_win_get_width(session.modified_win) < 48 then
                require("codediff.ui.view").toggle_layout(tab)
              end
            end,
          })
        '';
        settings.highlights = {
          line_insert = added;
          line_delete = removed;
          char_insert = added;
          char_delete = removed;
        };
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
  };
}
