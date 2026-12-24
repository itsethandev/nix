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
        views = {
          cmdline_popup.position.row.__raw = "math.floor(vim.o.lines / 3)";
          cmdline_popupmenu = {
            position.row.__raw = "math.floor(vim.o.lines / 3) + 3";
            size.max_height = 8;
            win_options.winhighlight.Normal = "NormalFloat";
          };
        };
      };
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
