{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.lspconfig.enable = true;
    lsp.codelens.enable = true;
    lsp.inlayHints.enable = true;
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

      for _, map in ipairs({
        { "]w", "WARN", 1, "Next warning" },
        { "[w", "WARN", -1, "Previous warning" },
        { "]e", "ERROR", 1, "Next error" },
        { "[e", "ERROR", -1, "Previous error" },
      }) do
        local key, severity, direction, desc = unpack(map)
        vim.keymap.set("n", key, function()
          vim.diagnostic.jump({ count = direction * vim.v.count1, severity = vim.diagnostic.severity[severity] })
        end, { desc = desc })
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          local maps = {
            { "gd", "definition", vim.lsp.buf.definition, "Go to definition" },
            { "gD", "declaration", vim.lsp.buf.declaration, "Go to declaration" },
            { "gy", "typeDefinition", vim.lsp.buf.type_definition, "Go to type definition" },
            { "gI", "implementation", vim.lsp.buf.implementation, "Go to implementation" },
            { "gr", "references", vim.lsp.buf.references, "Find references" },
            { "gK", "signatureHelp", vim.lsp.buf.signature_help, "Signature help" },
            { "<leader>ca", "codeAction", vim.lsp.buf.code_action, "Code action", { "n", "x" } },
            { "<leader>cc", "codeLens", vim.lsp.codelens.run, "Run CodeLens" },
            { "<leader>cr", "rename", vim.lsp.buf.rename, "Rename symbol" },
            { "<leader>uh", "inlayHint", function()
              local filter = { bufnr = event.buf }
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
            end, "Toggle inlay hints" },
            { "<leader>ul", "codeLens", function()
              local filter = { bufnr = event.buf }
              vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled(filter), filter)
            end, "Toggle CodeLens" },
          }

          for _, map in ipairs(maps) do
            local key, method, action, desc, mode = unpack(map)
            if client:supports_method("textDocument/" .. method, event.buf) then
              vim.keymap.set(mode or "n", key, action, {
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
