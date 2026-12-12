{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.lspconfig.enable = true;
    lsp.servers = {
      cssls.enable = true;
      html.enable = true;
      jsonls.enable = true;
      marksman.enable = true;
      nixd.enable = true;
      rust_analyzer.enable = true;
      tombi.enable = true;
      tsc = {
        enable = true;
        packageFallback = true;
      };
      ty.enable = true;
    };
    lsp.luaConfig.content = ''
      vim.keymap.set("n", "<leader>cd", function()
        vim.diagnostic.open_float({ scope = "line" })
      end, { desc = "Line diagnostics" })
      vim.keymap.set("n", "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP info" })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          local maps = {
            { "gd", "definition", "definition", "Go to definition" },
            { "gD", "declaration", "declaration", "Go to declaration" },
            { "gy", "typeDefinition", "type_definition", "Go to type definition" },
            { "gI", "implementation", "implementation", "Go to implementation" },
            { "gr", "references", "references", "Find references" },
            { "gK", "signatureHelp", "signature_help", "Signature help" },
            { "<leader>ca", "codeAction", "code_action", "Code action", { "n", "x" } },
            { "<leader>cr", "rename", "rename", "Rename symbol" },
          }

          for _, map in ipairs(maps) do
            local key, method, action, desc, mode = unpack(map)
            if client:supports_method("textDocument/" .. method, event.buf) then
              vim.keymap.set(mode or "n", key, vim.lsp.buf[action], {
                buffer = event.buf,
                desc = desc,
                -- Use gr immediately instead of waiting for Neovim's longer gr mappings.
                nowait = key == "gr",
              })
            end
          end
        end,
      })
    '';
  };
}
