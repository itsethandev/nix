{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.telescope = {
      enable = true;
      settings.defaults = {
        border = true;
        borderchars = ["─" "│" "─" "│" "╭" "╮" "╯" "╰"];
        winblend = 0;
      };
    };

    highlightOverride = {
      TelescopeNormal.link = "NormalFloat";
      TelescopeBorder.link = "FloatBorder";
      TelescopeTitle.link = "FloatTitle";
      TelescopeSelection.link = "Visual";
    };
  };
}
