{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.mini-starter = {
      enable = true;
      settings = {
        evaluate_single = true;
        query_updaters = "fn/req12345";
        silent = true;
        footer = "";
        header.__raw = ''
          function()
            if vim.o.lines < 12 then return "" end
            if vim.o.columns < 38 or vim.o.lines < 23 then return "NVIM" end
            return [[███╗   ██╗██╗   ██╗██╗███╗   ███╗
          ████╗  ██║██║   ██║██║████╗ ████║
          ██╔██╗ ██║██║   ██║██║██╔████╔██║
          ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║
          ██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║
          ╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝]]
          end
        '';
        content_hooks = [
          {
            __raw = ''
              function(content, buf)
                local win = vim.fn.bufwinid(buf)
                if win < 0 then return content end
                local width = vim.api.nvim_win_get_width(win)
                local height = vim.api.nvim_win_get_height(win)
                for _, line in ipairs(content) do
                  local unit = line[1]
                  local size = unit.type == "header" and vim.fn.strdisplaywidth(unit.string) or 52
                  local pad = math.max(0, math.floor((width - size) / 2))
                  table.insert(line, 1, { type = "empty", string = string.rep(" ", pad) })
                end
                return MiniStarter.gen_hook.padding(0, math.max(0, math.floor((height - #content) / 2)))(content)
              end
            '';
          }
        ];
        items.__raw = ''
          { function()
            local root = vim.fs.root(vim.fn.getcwd(), ".git") or vim.fn.getcwd()
            local items = {
              { name = "f     Find files", action = vim.fn.maparg("<leader>ff", "n", false, true).callback, section = "Actions" },
              { name = "n     New file", action = "enew", section = "Actions" },
              { name = "/   󰈞  Find text", action = vim.fn.maparg("<leader>/", "n", false, true).callback, section = "Actions" },
              { name = "r     Recent files", action = function()
                require("telescope.builtin").oldfiles({ cwd = root })
              end, section = "Actions" },
              { name = "e   󰙅  File explorer", action = function()
                require("oil").open_float(root)
              end, section = "Actions" },
              { name = "q     Quit", action = "quit", section = "Actions" },
            }
            local height = vim.api.nvim_win_get_height(0)
            local header = MiniStarter.config.header()
            local header_rows = header == "" and 0 or #vim.split(header, "\n") + 1
            -- Reserve both section headings and the gap between them.
            local limit = math.min(5, height - header_rows - #items - 3)
            if limit < 1 then return items end
            local width = math.min(52, vim.api.nvim_win_get_width(0)) - 4
            local count = 0
            for _, path in ipairs(vim.v.oldfiles) do
              local relative = vim.fs.relpath(root, path)
              if relative and vim.fn.filereadable(path) == 1 then
                count = count + 1
                table.insert(items, {
                  name = count .. "   " .. require("plenary.strings").truncate(relative, width, "…", -1),
                  action = function() vim.cmd.edit(vim.fn.fnameescape(path)) end,
                  section = "Recent files",
                })
                if count == limit then break end
              end
            end
            return items
          end }
        '';
      };
    };
    highlightOverride = {
      MiniStarterHeader.link = "String";
      MiniStarterSection.link = "Title";
      MiniStarterItemPrefix.link = "Special";
      MiniStarterCurrent.link = "Visual";
    };
  };
}
