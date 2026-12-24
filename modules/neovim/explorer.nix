{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.oil = {
      enable = true;
      settings = {
        default_file_explorer = false;
        lsp_file_methods.autosave_changes = "unmodified";
        keymaps.q = "actions.close";
        win_options = {
          number = false;
          relativenumber = false;
        };
        float = {
          border = "rounded";
          max_width = 0.8;
          max_height = 0.75;
          win_options.winhighlight = "SignColumn:NormalFloat,CursorLineSign:Visual,CursorLine:Visual";
        };
      };
    };

    plugins.oil-git-status = {
      enable = true;
      settings.show_ignored = true;
    };

    highlightOverride = {
      OilGitStatusIndexIgnored.link = "Comment";
      OilGitStatusWorkingTreeIgnored.link = "Comment";
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>e";
        action.__raw = ''
          function()
            local root = vim.api.nvim_buf_get_name(0) ~= "" and vim.fs.root(0, ".git") or nil
            require("oil").open_float(root)
          end
        '';
        options.desc = "Explore project";
      }
      {
        mode = "n";
        key = "<leader>E";
        action.__raw = ''
          function()
            require("oil").open_float()
          end
        '';
        options.desc = "Explore buffer directory";
      }
    ];
  };
}
