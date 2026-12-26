{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.blink-cmp = {
      enable = true;
      settings = {
        cmdline.enabled = false;
        keymap = {
          preset = "none";
          "<C-Space>" = ["show"];
          "<C-n>" = ["select_next" "fallback"];
          "<C-p>" = ["select_prev" "fallback"];
          "<C-y>" = ["accept" "fallback"];
          "<C-e>" = ["hide" "fallback"];
          "<C-d>" = ["scroll_documentation_down" "fallback"];
          "<C-u>" = ["scroll_documentation_up" "fallback"];
          "<Tab>" = ["snippet_forward" "fallback"];
          "<S-Tab>" = ["snippet_backward" "fallback"];
        };
        sources = {
          min_keyword_length = 2;
          providers = {
            lsp.score_offset = 5;
            snippets.score_offset = 4;
            path.score_offset = 0;
            buffer.opts.get_bufnrs.__raw = ''
              function()
                return vim.tbl_map(function(buf) return buf.bufnr end,
                  vim.fn.getbufinfo({ buflisted = 1, bufloaded = 1 }))
              end
            '';
          };
        };
        completion = {
          list.selection = {
            preselect = false;
            auto_insert = false;
          };
          menu = {
            border = "rounded";
            max_height = 8;
            auto_show_delay_ms.__raw = ''
              function(ctx)
                if ctx.trigger.initial_kind ~= "keyword" or require("blink.cmp").is_menu_visible() then
                  return 0
                end
                return 250
              end
            '';
          };
          documentation = {
            auto_show = true;
            auto_show_delay_ms = 400;
            update_delay_ms = 400;
            window = {
              border = "rounded";
              desired_min_width = 26;
              desired_min_height = 3;
              max_height = 12;
            };
          };
        };
      };
    };

    highlightOverride = {
      BlinkCmpMenu.link = "NormalFloat";
      BlinkCmpMenuBorder.link = "FloatBorder";
      BlinkCmpMenuSelection.link = "Visual";
      BlinkCmpLabelMatch.link = "Special";
    };
  };
}
