{
  flake.modules.homeManager.neovim.programs.nixvim.autoCmd = [
    {
      event = ["FocusGained" "TermClose"];
      command = "checktime";
    }
    {
      event = ["BufEnter" "CursorHold"];
      callback.__raw = ''
        function(event)
          if vim.bo[event.buf].buftype == "" and not vim.bo[event.buf].modified then
            vim.cmd.checktime(event.buf)
          end
        end
      '';
    }
    {
      event = "BufReadPost";
      callback.__raw = ''
        function(event)
          local buf = event.buf
          local opts = vim.bo[buf]
          if buf ~= vim.api.nvim_get_current_buf() or opts.buftype ~= ""
            or opts.filetype == "gitcommit" or opts.filetype == "gitrebase" then
            return
          end
          local pos = vim.api.nvim_buf_get_mark(buf, '"')
          if pos[1] > 0 and pos[1] <= vim.api.nvim_buf_line_count(buf) then
            vim.api.nvim_win_set_cursor(0, pos)
          end
        end
      '';
    }
  ];

  flake.modules.homeManager.neovim.programs.nixvim.keymaps = [
    {
      mode = "n";
      key = "<leader>bd";
      action = "<cmd>confirm bdelete<cr>";
      options.desc = "Close buffer";
    }
    {
      mode = "n";
      key = "<leader>bo";
      action.__raw = ''
        function()
          local current = vim.api.nvim_get_current_buf()
          for _, buf in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
            if buf.bufnr ~= current and buf.changed == 0 and vim.bo[buf.bufnr].buftype == "" then
              vim.cmd.bdelete(buf.bufnr)
            end
          end
        end
      '';
      options.desc = "Close other buffers";
    }
  ];
}
