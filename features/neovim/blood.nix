{inputs, ...}: {
  flake.modules.homeManager.neovim = {pkgs, ...}: let
    system = pkgs.stdenv.hostPlatform.system;
    grammar = pkgs.tree-sitter.buildGrammar {
      language = "blood";
      version = "unstable-2026-12-22";
      src = pkgs.fetchFromGitHub {
        owner = "anomalyco";
        repo = "tree-sitter-blood";
        rev = "53868306130cb4039580b2d12bf9d57684f93ab8";
        hash = "sha256-5QUow1++wPsIuoDDuCIO/WQfLENPzgGqlgAFRE8BxIc=";
      };
    };
  in {
    programs.nixvim = {
      filetype.extension.blood = "blood";
      extraFiles."ftplugin/blood.lua".text = ''vim.bo.commentstring = "// %s"'';
      extraPlugins = [(pkgs.neovimUtils.grammarToPlugin grammar)];
      lsp.servers.blood = pkgs.lib.mkIf (inputs.blood.packages ? ${system}) {
        enable = true;
        package = inputs.blood.packages.${system}.default;
        config = {
          cmd = ["blood" "lsp"];
          filetypes = ["blood"];
          root_markers = ["workspace.blood" "package.blood" ".git"];
        };
      };
    };
  };
}
