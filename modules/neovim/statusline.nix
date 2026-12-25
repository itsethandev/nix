{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.mini-statusline = {
      enable = true;
      settings = {
        use_icons = false;
        content.active.__raw = ''
          function()
            if vim.bo.filetype == "ministarter" then return "" end
            if vim.bo.filetype == "oil" then
              local dir = require("oil").get_current_dir()
              return dir and ("  󰙅  " .. vim.fs.basename(vim.fs.normalize(dir)):gsub("%%", "%%%%")) or ""
            end
            local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
            local picking = vim.bo.filetype == "TelescopePrompt"
            if picking then
              local picker = require("telescope.actions.state").get_current_picker(buf)
              if not picker or not vim.api.nvim_win_is_valid(picker.original_win_id) then return "" end
              buf, win = picker.original_bufnr, picker.original_win_id
              if vim.bo[buf].buftype ~= "" then return "" end
            end
            local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 60 })
            if picking then
              mode, mode_hl = vim.o.columns < 60 and "N" or "NORMAL", "MiniStatuslineModeNormal"
            end
            local diff = require("codediff.ui.lifecycle").get_session(vim.api.nvim_get_current_tabpage())
            local git = vim.b[buf].gitsigns_status_dict or {}
            local branch = (vim.b[buf].gitsigns_head or ""):gsub("%%", "%%%%")
            local name = vim.api.nvim_buf_get_name(buf)
            local path = git.root and vim.fs.relpath(git.root, name)
            if picking and not path then path = name == "" and "[No Name]" or vim.fn.fnamemodify(name, ":~:.") end
            local filename = "%<" .. (path and path:gsub("%%", "%%%%") or "%f")
            if vim.bo[buf].buftype == "" and name ~= "" then
              local icon, icon_hl = MiniIcons.get("file", vim.fs.basename(name))
              filename = ("%%#%s#%s %%#StatusLine#%s"):format(icon_hl, icon, filename)
            end
            local modified = vim.bo[buf].modified and " [+]" or ""
            local counts = vim.diagnostic.is_enabled({ bufnr = buf }) and vim.diagnostic.count(buf) or {}
            local pos = vim.api.nvim_win_get_cursor(win)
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
              { hl = "StatusLine", strings = { picking and (pos[1] .. ":" .. (pos[2] + 1)) or "%l:%v" } },
            })
          end
        '';
      };
    };

    highlightOverride.StatusLine.link = "NormalFloat";
  };
}
