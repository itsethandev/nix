{
  flake.modules.homeManager.neovim = {...}: {
    programs.nixvim = {
      enable = true;
    };
  };
}
