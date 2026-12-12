{
  flake.modules.homeManager.neovim.programs.nixvim = {
    plugins.lspconfig.enable = true;
    lsp.servers = {
      cssls.enable = true;
      html.enable = true;
      jsonls.enable = true;
      marksman.enable = true;
      nixd.enable = true;
      rust_analyzer.enable = true;
      tombi.enable = true;
      tsc = {
        enable = true;
        packageFallback = true;
      };
      ty.enable = true;
    };
  };
}
