{
  flake.modules.homeManager.neovim = {lib, ...}: {
    programs.nixvim = {
      enable = lib.mkDefault true;
    };
  };
}
