{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.mini-statusline = {
      enable = true;
      settings = {
        use_icons = false;
        content.active.__raw = ''
          function()
            local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 60 })
            local diff = require("codediff.ui.lifecycle").get_session(vim.api.nvim_get_current_tabpage())
            local git = vim.b.gitsigns_status_dict or {}
            local branch = (vim.b.gitsigns_head or ""):gsub("%%", "%%%%")
            local name = vim.api.nvim_buf_get_name(0)
            local path = git.root and vim.fs.relpath(git.root, name)
            local filename = "%<" .. (path and path:gsub("%%", "%%%%") or "%f")
            if vim.bo.buftype == "" and name ~= "" then
              local icon, icon_hl = MiniIcons.get("file", vim.fs.basename(name))
              filename = ("%%#%s#%s %%#StatusLine#%s"):format(icon_hl, icon, filename)
            end
            local modified = vim.bo.modified and " [+]" or ""
            local counts = vim.diagnostic.is_enabled({ bufnr = 0 }) and vim.diagnostic.count(0) or {}
            local errors = counts[vim.diagnostic.severity.ERROR]
            local warnings = counts[vim.diagnostic.severity.WARN]

            return MiniStatusline.combine_groups({
              { hl = mode_hl, strings = { mode:upper() } },
              { hl = "DiagnosticInfo", strings = { diff and "DIFF" or "" } },
              { hl = "StatusLine", strings = { branch } },
              { hl = "StatusLine", strings = { filename .. modified } },
              "%=",
              { hl = "DiagnosticError", strings = { errors and "E:" .. errors or "" } },
              { hl = "DiagnosticWarn", strings = { warnings and "W:" .. warnings or "" } },
              { hl = "StatusLine", strings = { "%l:%v" } },
            })
          end
        '';
      };
    };

    highlightOverride.StatusLine.link = "NormalFloat";
  };
}
