{
  flake.modules.homeManager.neovim.programs.nixvim = {
    dependencies.git.enable = true;
    dependencies.ripgrep.enable = true;

    plugins.telescope = {
      enable = true;
      settings.pickers = builtins.listToAttrs (map (name: {
          inherit name;
          value.preview_title = "Preview";
        }) [
          "find_files"
          "live_grep"
          "buffers"
          "oldfiles"
          "git_status"
          "diagnostics"
          "lsp_document_symbols"
          "lsp_dynamic_workspace_symbols"
        ]);
      settings.defaults = {
        path_display = ["truncate"];
        border = true;
        borderchars = ["─" "│" "─" "│" "╭" "╮" "╯" "╰"];
        winblend = 0;
        layout_strategy = "horizontal";
        layout_config = {
          width = 0.9;
          height = 0.8;
          prompt_position = "bottom";
          horizontal = {
            preview_cutoff = 90;
            preview_width = 0.56;
          };
        };
      };

      luaConfig.post = ''
        local telescope = require("telescope.builtin")
        local make_entry = require("telescope.make_entry")
        local config = require("telescope.config").values

        local function buffer_directory()
          local name = vim.api.nvim_buf_get_name(0)
          if vim.bo.buftype == "" and name ~= "" then
            return vim.fs.dirname(name)
          end
          return vim.fn.getcwd()
        end

        local function project_directory()
          local directory = buffer_directory()
          return vim.fs.root(directory, ".git") or directory
        end

        local function files(directory, include_ignored)
          telescope.find_files({
            cwd = directory,
            find_command = { "rg", "--files", "--color=never", "--glob=!.git" },
            hidden = true,
            no_ignore = include_ignored,
          })
        end

        local visited = {}
        vim.api.nvim_create_autocmd("BufEnter", {
          group = vim.api.nvim_create_augroup("PickerRecentFiles", { clear = true }),
          callback = function(event)
            local path = vim.api.nvim_buf_get_name(event.buf)
            if vim.bo[event.buf].buftype == "" and path ~= "" then
              visited[path] = vim.uv.hrtime()
            end
          end,
        })

        vim.keymap.set("n", "<leader>ff", function()
          files(project_directory(), false)
        end, { desc = "Find project files" })
        vim.keymap.set("n", "<leader>fF", function()
          files(buffer_directory(), false)
        end, { desc = "Find files in buffer directory" })
        vim.keymap.set("n", "<leader>fg", function()
          files(project_directory(), true)
        end, { desc = "Find project files including ignored" })

        vim.keymap.set("n", "<leader>fs", telescope.lsp_document_symbols, { desc = "Find file symbols" })
        vim.keymap.set("n", "<leader>fS", telescope.lsp_dynamic_workspace_symbols, { desc = "Find workspace symbols" })
        vim.keymap.set("n", "<leader>fd", function()
          telescope.diagnostics({ bufnr = 0 })
        end, { desc = "Find file diagnostics" })
        vim.keymap.set("n", "<leader>fD", function()
          telescope.diagnostics({ root_dir = project_directory(), workspace = true })
        end, { desc = "Find workspace diagnostics" })

        vim.keymap.set("n", "<leader>fr", function()
          local paths = vim.tbl_keys(visited)
          table.sort(paths, function(a, b) return visited[a] > visited[b] end)
          local recent, seen = {}, {}
          for _, path in ipairs(vim.list_extend(paths, vim.v.oldfiles)) do
            local stat = not seen[path] and vim.uv.fs_stat(path)
            if stat and stat.type == "file" then
              table.insert(recent, path)
              seen[path] = true
            end
          end

          local opts = { sorting_strategy = "ascending", preview_title = "Preview" }
          require("telescope.pickers").new(opts, {
            prompt_title = "Recent files",
            finder = require("telescope.finders").new_table({
              results = recent,
              entry_maker = make_entry.gen_from_file(opts),
            }),
            sorter = config.file_sorter(opts),
            previewer = config.grep_previewer(opts),
          }):find()
        end, { desc = "Find recent files" })

        vim.keymap.set("n", "<leader>fb", function()
          local opts = {
            show_all_buffers = false,
            bufnr_width = #tostring(vim.fn.bufnr("$")),
          }
          local entry = make_entry.gen_from_buffer(opts)
          opts.entry_maker = function(buffer)
            local path = vim.api.nvim_buf_get_name(buffer.bufnr)
            if vim.bo[buffer.bufnr].buftype == "" and path ~= "" then
              return entry(buffer)
            end
          end
          telescope.buffers(opts)
        end, { desc = "Find open files" })

        vim.keymap.set("n", "<leader>fh", function()
          local root = vim.fs.root(buffer_directory(), ".git")
          if not root then
            vim.notify("Not inside a Git repository")
            return
          end
          local opts = { cwd = root, expand_dir = false, prompt_title = "Changed files" }
          local entry = make_entry.gen_from_git_status(opts)
          opts.entry_maker = function(line)
            if not vim.startswith(line, "?? ") then return entry(line) end
          end
          opts.attach_mappings = function(prompt)
            vim.keymap.del({ "i", "n" }, "<Tab>", { buffer = prompt })
            return true
          end
          telescope.git_status(opts)
        end, { desc = "Find changed Git files" })

        vim.keymap.set("n", "<leader>/", function()
          telescope.live_grep({
            cwd = project_directory(),
            hidden = true,
            additional_args = { "--glob=!.git" },
          })
        end, { desc = "Grep project" })
      '';
    };

    highlightOverride = {
      TelescopeNormal.link = "NormalFloat";
      TelescopeBorder.link = "FloatBorder";
      TelescopeTitle.link = "FloatTitle";
      TelescopeSelection.link = "Visual";
    };
  };
}
