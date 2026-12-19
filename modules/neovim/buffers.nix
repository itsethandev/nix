{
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
