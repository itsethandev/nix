{inputs, ...}: {
  flake.modules.homeManager.neovim = {lib, ...}: {
    imports = [inputs.nixvim.homeModules.nixvim];
    config = {
      programs.nixvim = {
        enable = lib.mkDefault true;
      };
    };
  };
}
