{inputs, ...}: {
  flake.modules.homeManager.neovim = {
    config,
    lib,
    options,
    ...
  }: let
    yellow =
      if options ? stylix.enable && config.stylix.enable
      then config.lib.stylix.colors.withHashtag.base0A
      else "#e5c07b";
  in {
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
          fillchars.eob = " ";
          list = true;
          listchars = lib.mapAttrs (_: lib.mkDefault) {
            tab = "» ";
            trail = "·";
            nbsp = "␣";
          };

          # Search
          ignorecase = true;
          smartcase = true;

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
          mini-icons.enable = true;
          treesitter = {
            enable = true;
            highlight.enable = true;
            indent.enable = true;
          };
        };
        extraConfigLuaPost = ''
          for _, group in ipairs({
            "LineNr",
            "LineNrAbove",
            "LineNrBelow",
            "SignColumn",
          }) do
            vim.cmd.highlight(group .. " guibg=bg")
          end

          local function update_highlight(group, changes)
            local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
            hl.default = nil
            vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", hl, changes))
          end

          local panel = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false })
          local muted = vim.api.nvim_get_hl(0, { name = "Comment", link = false })
          update_highlight("FloatBorder", { fg = muted.fg, bg = panel.bg })
          update_highlight("FloatTitle", { fg = panel.fg, bg = panel.bg, bold = true })

          local yellow = "${yellow}"
          for _, group in ipairs({ "DiagnosticWarn", "DiagnosticFloatingWarn" }) do
            update_highlight(group, { fg = yellow, ctermfg = 11 })
          end
          update_highlight("DiagnosticUnderlineWarn", { sp = yellow })

          for _, severity in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
            local changes = { bg = "NONE", ctermbg = "NONE" }
            if severity == "Warn" then
              changes.fg = yellow
              changes.ctermfg = 11
            end
            update_highlight("DiagnosticSign" .. severity, changes)
          end

          for _, stage in ipairs({ "", "Staged" }) do
            for _, kind in ipairs({ "Add", "Change", "Delete", "Topdelete", "Changedelete", "Untracked" }) do
              local changes = { bg = "NONE", ctermbg = "NONE" }
              if kind == "Change" or kind == "Changedelete" then
                changes.fg = yellow
                changes.ctermfg = 11
              end
              local group = "GitSigns" .. stage .. kind
              update_highlight(group, changes)
              update_highlight(group .. "Cul", changes)
            end
          end
        '';
      };
    };
  };
}
