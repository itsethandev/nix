{inputs, ...}: {
  flake.modules.homeManager.neovim = {lib, ...}: {
    imports = [inputs.nixvim.homeModules.nixvim];
    config = {
      programs.nixvim = {
        enable = lib.mkDefault true;
        globals = {
          mapleader = lib.mkDefault " ";
          maplocalleader = lib.mkDefault "\\";
        };
        defaultEditor = lib.mkDefault true;
        nixpkgs.useGlobalPackages = lib.mkDefault true;
        viAlias = lib.mkDefault true;
        vimAlias = lib.mkDefault true;
        opts = lib.mapAttrs (_: lib.mkDefault) {
          # Indentation and wrapping
          expandtab = true;
          tabstop = 2;
          softtabstop = 2;
          shiftwidth = 2;
          shiftround = true;
          smartindent = true;
          linebreak = true;
          breakindent = true;
          textwidth = 80;

          # Line numbers
          number = true;
          relativenumber = true;
          numberwidth = 2;
          signcolumn = "yes";

          # Whitespace
          list = true;
          listchars = lib.mapAttrs (_: lib.mkDefault) {
            tab = "» ";
            trail = "·";
            nbsp = "␣";
          };

          # Search
          ignorecase = true;
          smartcase = true;

          # Folding
          fillchars = {
            eob = " ";
            fold = " ";
            foldopen = "";
            foldclose = "";
            foldsep = " ";
            foldinner = " ";
          };
          foldcolumn = "auto:1";
          foldenable = true;
          foldlevelstart = 1;

          # Misc
          scrolloff = 8;
          termguicolors = true;
          clipboard = "unnamedplus";
          exrc = true;
          undofile = true;
          splitbelow = true;
          splitright = true;
          splitkeep = "screen";
          inccommand = "split";
          confirm = true;
          cursorline = true;
          virtualedit = "block";
          laststatus = 3;
          timeoutlen = 300;
        };
        plugins = {
          treesitter = {
            enable = true;
            highlight.enable = true;
            indent.enable = true;
          };
          nvim-ufo = {
            enable = true;
            settings.provider_selector = ''
              function()
                return { "treesitter", "indent" }
              end
            '';
            luaConfig.post = ''
              local ufo = require("ufo")
              vim.keymap.set("n", "zR", ufo.openAllFolds, { desc = "Open all folds" })
              vim.keymap.set("n", "zM", ufo.closeAllFolds, { desc = "Close all folds" })
              vim.keymap.set("n", "zK", ufo.peekFoldedLinesUnderCursor, { desc = "Preview folded lines" })
            '';
          };
        };
        extraConfigLuaPost = ''
          for _, group in ipairs({
            "LineNr",
            "LineNrAbove",
            "LineNrBelow",
            "SignColumn",
            "FoldColumn",
          }) do
            vim.cmd.highlight(group .. " guibg=bg")
          end
        '';
      };
    };
  };
}
