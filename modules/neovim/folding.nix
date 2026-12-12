{
  flake.modules.homeManager.neovim = {lib, ...}: {
    programs.nixvim = {
      opts = lib.mapAttrs (_: lib.mkDefault) {
        fillchars = {
          fold = " ";
          foldopen = "";
          foldclose = "";
          foldsep = " ";
          foldinner = " ";
        };
        foldcolumn = "auto:1";
        foldenable = true;
        foldlevel = 99;
        foldlevelstart = 99;
      };

      plugins.nvim-ufo = {
        enable = true;
        settings.provider_selector = ''
          function()
            return { "treesitter", "indent" }
          end
        '';
        settings.close_fold_kinds_for_ft = let
          react = [
            "jsx_element"
            "arguments"
            "arrow_function"
            "array"
            "function_declaration"
          ];
        in {
          nix = ["indented_string_expression"];
          javascriptreact = react;
          typescriptreact = react;
        };
        luaConfig.post = ''
          local ufo = require("ufo")
          vim.keymap.set("n", "zR", ufo.openAllFolds, { desc = "Open all folds" })
          vim.keymap.set("n", "zM", ufo.closeAllFolds, { desc = "Close all folds" })
          vim.keymap.set("n", "zK", ufo.peekFoldedLinesUnderCursor, { desc = "Preview folded lines" })
        '';
      };

      extraConfigLuaPost = ''
        vim.cmd.highlight("FoldColumn guibg=bg")
        vim.cmd.highlight("Folded guibg=NONE ctermbg=NONE")
      '';
    };
  };
}
