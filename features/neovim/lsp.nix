{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.lspconfig.enable = true;
    plugins.inc-rename.enable = true;
    diagnostic.settings = {
      severity_sort = true;
      virtual_text = false;
      virtual_lines = false;
      signs.text = ["" "" "" "󰌵"];
      float = {
        border = "rounded";
        title = " Diagnostics ";
        header = false;
        prefix = "";
        suffix = "";
      };
    };
    lsp.servers = {
      biome = {
        enable = true;
        packageFallback = true;
      };
      cssls.enable = true;
      eslint = {
        enable = true;
        packageFallback = true;
      };
      html.enable = true;
      jsonls.enable = true;
      marksman.enable = true;
      nixd.enable = true;
      oxlint = {
        enable = true;
        packageFallback = true;
        config.workspace_required = true;
      };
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
        local separator = ""
        local _, win = vim.diagnostic.open_float({
          scope = "line",
          max_height = math.max(3, math.floor(vim.o.lines * 0.45)),
          max_width = math.min(80, vim.o.columns - 4),
          format = function(d)
            local labels = { "Error", "Warning", "Info", "Hint" }
            local source = d.source and " · " .. d.source or ""
            local code = d.code and " (" .. d.code .. ")" or ""
            local heading = separator .. labels[d.severity] .. source .. code
            separator = "\n"
            return heading .. "\n" .. d.message
          end,
        })
        if win and vim.api.nvim_win_text_height(win, {}).all > vim.api.nvim_win_get_height(win) then
          vim.api.nvim_win_set_config(win, { footer = " More ", footer_pos = "right" })
        end
      end, { desc = "Line diagnostics" })
      vim.keymap.set("n", "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP info" })

      vim.keymap.set("n", "<leader>ud", function()
        local filter = { bufnr = vim.api.nvim_get_current_buf() }
        vim.diagnostic.enable(not vim.diagnostic.is_enabled(filter), filter)
      end, { desc = "Toggle diagnostics" })

      vim.keymap.set("n", "<leader>uH", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
      end, { desc = "Toggle inlay hints globally" })

      -- A native global disable for diagnostics or CodeLens cannot be overridden in one buffer.
      local visibility = vim.api.nvim_create_augroup("BufferVisibilityDefaults", { clear = true })
      -- CodeLens is buffer-local, but the same buffer can be open in both tabs.
      local review_lenses = {}
      local function sync_review_lenses()
        local tab = vim.api.nvim_get_current_tabpage()
        local visible = {}
        if vim.t.reviewing_diff then
          for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.bo[buf].buftype == "" then
              visible[buf] = true
              if review_lenses[buf] == nil then
                local filter = { bufnr = buf }
                review_lenses[buf] = vim.lsp.codelens.is_enabled(filter)
                vim.lsp.codelens.enable(false, filter)
              end
            end
          end
        end
        for buf, enabled in pairs(review_lenses) do
          if not visible[buf] then
            if vim.api.nvim_buf_is_valid(buf) then
              vim.lsp.codelens.enable(enabled, { bufnr = buf })
            end
            review_lenses[buf] = nil
          end
        end
      end
      vim.api.nvim_create_autocmd({ "TabEnter", "BufWinEnter" }, {
        group = visibility,
        callback = sync_review_lenses,
      })
      vim.api.nvim_create_autocmd("User", {
        group = visibility,
        pattern = { "CodeDiffOpen", "CodeDiffClose" },
        callback = function(event)
          -- CodeDiffOpen can fire before the asynchronous session is ready.
          local tab = event.data.tabpage
          if vim.api.nvim_tabpage_is_valid(tab) then
            vim.t[tab].reviewing_diff = event.match == "CodeDiffOpen"
          end
          sync_review_lenses()
        end,
      })

      local function global_visibility(key, feature, desc)
        local default = feature.is_enabled()
        local enabled = default
        vim.keymap.set("n", key, function()
          enabled = not enabled
          for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
            if feature == vim.lsp.codelens and review_lenses[bufnr] ~= nil then
              review_lenses[bufnr] = enabled
            else
              feature.enable(enabled, { bufnr = bufnr })
            end
          end
        end, { desc = desc })
        vim.api.nvim_create_autocmd("BufNew", {
          group = visibility,
          callback = function(event)
            if enabled ~= default then
              feature.enable(enabled, { bufnr = event.buf })
            end
          end,
        })
      end
      global_visibility("<leader>uD", vim.diagnostic, "Toggle diagnostics globally")
      global_visibility("<leader>uL", vim.lsp.codelens, "Toggle CodeLens globally")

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
            { "<leader>cr", "rename", ":IncRename ", "Rename symbol" },
            { "<leader>uh", "inlayHint", function()
              local filter = { bufnr = event.buf }
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
            end, "Toggle inlay hints" },
            { "<leader>ul", "codeLens", function()
              if review_lenses[event.buf] ~= nil then
                review_lenses[event.buf] = not review_lenses[event.buf]
                return
              end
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
