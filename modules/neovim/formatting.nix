{
  flake.modules.homeManager.neovim = {pkgs, ...}: {
    programs.nixvim = {
      extraPackages = [pkgs.alejandra pkgs.oxfmt];

      plugins.conform-nvim = {
        enable = true;
        settings = {
          default_format_opts = {
            lsp_format = "never";
            timeout_ms = 2000;
          };
          format_on_save.__raw = ''
            function(bufnr)
              if not vim.F.if_nil(vim.b[bufnr].autoformat_disabled, vim.g.autoformat_disabled) then
                return {}
              end
            end
          '';
          formatters_by_ft.nix = ["alejandra"];
          formatters.alejandra.cwd.__raw = ''
            require("conform.util").root_file("alejandra.toml")
          '';
        };

        luaConfig.post = ''
          local conform = require("conform")
          local oxfmt_config = require("conform.util").root_file({
            ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts", "oxfmt.config.mts",
          })
          conform.formatters.oxfmt = {
            cwd = function(self, ctx)
              return oxfmt_config(self, ctx) or vim.fs.root(ctx.dirname, ".git") or ctx.dirname
            end,
          }

          local prettier_config = require("conform.formatters.prettier").cwd
          local biome_config = require("conform.formatters.biome").cwd

          local function web_formatters(bufnr, use_prettier, use_biome)
            local path = vim.api.nvim_buf_get_name(bufnr)
            if path == "" or vim.bo[bufnr].buftype ~= "" then
              return {}
            end

            local ctx = { dirname = vim.fs.dirname(path), filename = path, buf = bufnr }
            local formatter, root = "oxfmt", oxfmt_config(nil, ctx) or ""
            -- The closest config wins. In the same directory, prefer Oxfmt, then Prettier.
            local prettier = use_prettier and prettier_config(nil, ctx)
            if prettier and #prettier > #root then
              formatter, root = "prettier", prettier
            end
            local biome = use_biome and biome_config(nil, ctx)
            if biome and #biome > #root then
              formatter = "biome"
            end
            -- Select only one formatter, even if its executable is missing.
            return { formatter }
          end

          for _, ft in ipairs({
            "javascript", "javascriptreact", "typescript", "typescriptreact", "json", "jsonc",
            "css", "graphql",
          }) do
            conform.formatters_by_ft[ft] = function(bufnr)
              return web_formatters(bufnr, true, true)
            end
          end
          for _, ft in ipairs({
            "astro", "handlebars", "html", "json5", "less", "markdown", "mdx", "scss",
            "svelte", "vue", "yaml",
          }) do
            conform.formatters_by_ft[ft] = function(bufnr)
              return web_formatters(bufnr, true, false)
            end
          end
          conform.formatters_by_ft.toml = function(bufnr)
            return web_formatters(bufnr, false, false)
          end
          -- Neovim may not assign a filetype to these extensions.
          conform.formatters_by_ft._ = function(bufnr)
            local ext = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":e")
            if vim.list_contains({ "mdx", "mjml", "pcss", "postcss" }, ext) then
              return web_formatters(bufnr, ext == "mdx", false)
            end
            return {}
          end

          vim.keymap.set("n", "<leader>cf", function()
            conform.format({ async = true })
          end, { desc = "Format buffer" })
          vim.keymap.set("n", "<leader>uf", function()
            vim.b.autoformat_disabled = not vim.F.if_nil(vim.b.autoformat_disabled, vim.g.autoformat_disabled)
            vim.notify("Format on save " .. (vim.b.autoformat_disabled and "off" or "on") .. " for this buffer")
          end, { desc = "Toggle format on save" })
          vim.keymap.set("n", "<leader>uF", function()
            vim.g.autoformat_disabled = not vim.g.autoformat_disabled
            for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
              vim.b[bufnr].autoformat_disabled = nil
            end
            vim.notify("Format on save " .. (vim.g.autoformat_disabled and "off" or "on") .. " globally")
          end, { desc = "Toggle format on save globally" })
        '';
      };
    };
  };
}
