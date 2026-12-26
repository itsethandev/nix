{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.noice = {
      enable = true;
      settings = {
        messages.enabled = false;
        notify.enabled = false;
        lsp = {
          progress.enabled = false;
          hover.enabled = false;
          signature.enabled = false;
          message.enabled = false;
        };
        cmdline.format = {
          cmdline = {
            icon = "";
            title = "Command";
          };
          IncRename = {
            pattern = "^:%s*IncRename%s+";
            icon = "";
            title = "Rename";
          };
        };
        presets.command_palette = true;
        views.cmdline_popupmenu.win_options.winhighlight.Normal = "NormalFloat";
      };
      luaConfig.post = ''
        -- Noice copies the popup options into each command format during setup.
        local function layout()
          local config = require("noice.config").options
          if not config.cmdline then return end
          local width = math.max(1, math.min(60, vim.o.columns - 6))
          local row = math.max(1, math.min(math.floor(vim.o.lines / 3), vim.o.lines - 10))
          for _, format in pairs(config.cmdline.format) do
            if format.view == "cmdline_popup" then
              format.opts.position = { row = row }
              format.opts.size = { min_width = width }
            end
          end
          local menu = config.views.cmdline_popupmenu
          menu.position.row = row + 3
          menu.size.width = width
          menu.size.max_height = math.max(1, math.min(8, vim.o.lines - row - 6))
          if vim.fn.getcmdtype() ~= "" then
            require("noice.ui.cmdline").update()
            local popup = require("noice.ui.popupmenu")
            if popup.state.visible then popup.backend.on_show(popup.state) end
          end
        end
        vim.api.nvim_create_autocmd({ "VimEnter", "VimResized" }, { callback = layout })
      '';
    };
    highlightOverride = {
      NoiceCmdlinePopup.link = "NormalFloat";
      NoiceCmdlinePopupBorder.link = "FloatBorder";
      NoicePopupmenu.link = "NormalFloat";
      NoicePopupmenuSelected.link = "Visual";
    };
    opts.wildmode = "noselect:lastused,full";
    autoCmd = [
      {
        event = "CmdlineChanged";
        pattern = ":";
        callback.__raw = "function() vim.fn.wildtrigger() end";
      }
    ];
  };
}
