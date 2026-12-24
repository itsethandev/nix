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
            if vim.o.columns < 38 or vim.o.lines < 22 then return "NVIM" end
            return [[███╗   ██╗██╗   ██╗██╗███╗   ███╗
          ████╗  ██║██║   ██║██║████╗ ████║
          ██╔██╗ ██║██║   ██║██║██╔████╔██║
          ██║╚██╗██║╚██╗ ██╔╝██║██║╚██╔╝██║
          ██║ ╚████║ ╚████╔╝ ██║██║ ╚═╝ ██║
          ╚═╝  ╚═══╝  ╚═══╝  ╚═╝╚═╝     ╚═╝]]
          end
        '';
        content_hooks = [{__raw = ''require("mini.starter").gen_hook.aligning("center", "center")'';}];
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
            local count = 0
            for _, path in ipairs(vim.v.oldfiles) do
              local relative = vim.fs.relpath(root, path)
              if relative and vim.fn.filereadable(path) == 1 then
                count = count + 1
                table.insert(items, {
                  name = count .. "   " .. vim.fn.pathshorten(relative, 12),
                  action = function() vim.cmd.edit(vim.fn.fnameescape(path)) end,
                  section = "Recent files",
                })
                if count == 5 then break end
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
