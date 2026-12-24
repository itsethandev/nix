{
  flake.modules.homeManager.neovim.programs.nixvim.lsp.luaConfig.content = ''
    do
      local group = vim.api.nvim_create_augroup("ReferenceHighlights", { clear = true })
      local method = "textDocument/documentHighlight"
      local default = true
      local pending

      local function clear()
        if not pending then return end
        if not pending:is_closing() then pending:close() end
        pending = nil
        vim.lsp.buf.clear_references()
      end

      local function refresh()
        clear()
        if vim.api.nvim_get_mode().mode ~= "n" or not vim.F.if_nil(vim.b.highlight_references, default) then
          return
        end
        local buf = vim.api.nvim_get_current_buf()
        if not next(vim.lsp.get_clients({ bufnr = buf, method = method })) then
          return
        end

        -- Ignore late replies after the cursor moves or the user changes modes.
        local timer
        timer = vim.defer_fn(function()
          if pending ~= timer then return end
          vim.lsp.buf_request(buf, method, function(client)
            return vim.lsp.util.make_position_params(0, client.offset_encoding)
          end, function(err, result, ctx)
            if pending == timer and not err then
              vim.lsp.handlers[method](err, result, ctx)
            end
          end)
        end, 300)
        pending = timer
      end

      vim.api.nvim_create_autocmd({ "CursorMoved", "ModeChanged", "BufEnter", "WinEnter" }, {
        group = group, callback = refresh,
      })
      vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave" }, { group = group, callback = clear })
      vim.api.nvim_create_autocmd("LspAttach", {
        group = group,
        callback = function(event)
          if event.buf == vim.api.nvim_get_current_buf() then refresh() end
        end,
      })

      vim.keymap.set("n", "<leader>ur", function()
        vim.b.highlight_references = not vim.F.if_nil(vim.b.highlight_references, default)
        refresh()
      end, { desc = "Toggle reference highlighting" })
      vim.keymap.set("n", "<leader>uR", function()
        default = not default
        for _, buf in ipairs(vim.api.nvim_list_bufs()) do
          vim.b[buf].highlight_references = nil
        end
        refresh()
      end, { desc = "Toggle reference highlighting globally" })
    end
  '';
}
