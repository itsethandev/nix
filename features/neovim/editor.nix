{inputs, ...}: {
  flake.modules.homeManager.neovim = {
    config,
    lib,
    options,
    ...
  }: let
    minWrapWidth = 10;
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
          breakindentopt = "min:${toString minWrapWidth}";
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
          showmode = false;
          showtabline = 0;
          timeoutlen = 300;
        };
        highlightOverride = {
          MiniIndentscopeSymbol.link = "Comment";
          "@markup.link.label.javascript".link = "Normal";
          "@markup.link.label.tsx".link = "Normal";
        };
        plugins = {
          mini-ai.enable = true;
          mini-icons.enable = true;
          mini-move.enable = true;
          mini-pairs.enable = true;
          mini-surround.enable = true;
          mini-indentscope = {
            enable = true;
            settings = {
              symbol = "│";
              options.indent_at_cursor = false;
              draw = {
                animation.__raw = ''require("mini.indentscope").gen_animation.none()'';
                predicate.__raw = ''
                  function(scope)
                    if vim.bo.buftype ~= "" or scope.body.is_incomplete then return false end
                    -- The guide is shared by all splits. Neovim reduces the wrap
                    -- indent to keep room for text, so check every wrapped split.
                    local col = scope.border.indent or (scope.body.indent - 1)
                    for _, win in ipairs(vim.fn.win_findbuf(scope.buf_id)) do
                      if vim.wo[win].wrap then
                        local info = vim.fn.getwininfo(win)[1]
                        if col >= info.width - info.textoff - ${toString minWrapWidth} then return false end
                      end
                    end
                    return true
                  end
                '';
              };
              mappings = {
                goto_top = "";
                goto_bottom = "";
                object_scope = "";
                object_scope_with_border = "";
              };
            };
          };
          treesitter = {
            enable = true;
            highlight.enable = true;
            indent.enable = true;
          };
          ts-autotag = {
            enable = true;
            settings = {
              opts = {
                enable_close = false;
                enable_rename = false;
              };
              per_filetype = lib.genAttrs ["html" "javascriptreact" "typescriptreact"] (_: {
                enable_close = true;
              });
            };
          };
        };
        extraConfigLuaPost = ''
          local default_wrap = vim.o.wrap
          local wrap_all

          local function editing_window(win)
            return vim.api.nvim_win_get_config(win).relative == ""
              and vim.bo[vim.api.nvim_win_get_buf(win)].buftype == ""
          end

          local function apply_wrap(win)
            if editing_window(win) then
              local buf = vim.api.nvim_win_get_buf(win)
              local wrap = vim.F.if_nil(vim.b[buf].visual_wrap, wrap_all)
              if wrap ~= nil then
                vim.wo[win][0].wrap = wrap
              end
            end
          end

          vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
            group = vim.api.nvim_create_augroup("VisualWrap", { clear = true }),
            callback = function()
              apply_wrap(vim.api.nvim_get_current_win())
            end,
          })
          vim.keymap.set("n", "<leader>uw", function()
            local win = vim.api.nvim_get_current_win()
            if not editing_window(win) then return end
            local buf = vim.api.nvim_get_current_buf()
            vim.b[buf].visual_wrap = not vim.wo[win].wrap
            for _, view in ipairs(vim.fn.win_findbuf(buf)) do
              apply_wrap(view)
            end
          end, { desc = "Toggle visual wrap" })
          vim.keymap.set("n", "<leader>uW", function()
            wrap_all = not vim.F.if_nil(wrap_all, default_wrap)
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
              vim.b[buf].visual_wrap = nil
            end
            for _, win in ipairs(vim.api.nvim_list_wins()) do
              apply_wrap(win)
            end
          end, { desc = "Toggle visual wrap globally" })

          local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
          local canvas = {
            "Normal",
            "NormalNC",
            "LineNr",
            "LineNrAbove",
            "LineNrBelow",
            "SignColumn",
            "FoldColumn",
            "Folded",
          }

          local function update_highlight(group, changes)
            local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
            hl.default = nil
            vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", hl, changes))
          end

          local yellow = "${yellow}"
          for _, group in ipairs({ "DiagnosticWarn", "DiagnosticFloatingWarn" }) do
            update_highlight(group, { fg = yellow, ctermfg = 11 })
          end

          local function rgb(r, g, b)
            return r * 65536 + g * 256 + b
          end

          local function map_rgb(color, fn)
            return fn(math.floor(color / 65536)), fn(math.floor(color / 256) % 256), fn(color % 256)
          end

          local function tint(color, amount)
            return rgb(map_rgb(color, function(value)
              return math.floor(value + (255 - value) * amount + 0.5)
            end))
          end

          -- Relative luminance with the contrast ratio's black-level offset.
          local function luminance(color)
            local r, g, b = map_rgb(color, function(value)
              local v = value / 255
              return v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
            end)
            return 0.05 + 0.2126 * r + 0.7152 * g + 0.0722 * b
          end

          local function readable(fg, bg, ratio)
            local target = luminance(bg) * ratio
            for step = 0, 20 do
              local color = tint(fg, step / 20)
              if luminance(color) >= target then return color end
            end
            return 0xffffff
          end

          local base = normal.bg or 0x2d2d2d
          local text = normal.fg or 0xcccccc
          local muted = vim.api.nvim_get_hl(0, { name = "Comment", link = false }).fg or text
          local accents = {}
          for _, severity in ipairs({ "Error", "Warn", "Info", "Hint", "Ok" }) do
            accents[severity] = vim.api.nvim_get_hl(0, { name = "Diagnostic" .. severity, link = false }).fg
          end
          local modes = {
            Normal = accents.Info, Command = accents.Warn, Replace = accents.Error, Other = text,
            Insert = vim.api.nvim_get_hl(0, { name = "MiniIconsGreen", link = false }).fg,
            Visual = vim.api.nvim_get_hl(0, { name = "MiniIconsPurple", link = false }).fg,
          }

          local function apply_palette(background)
            -- Without an OSC 11 reply, let the terminal paint the surfaces.
            local opaque = background and luminance(text) < 4.5 * luminance(background)
            local bg = opaque and base or background or base
            local cursor = background and tint(bg, 0.04) or "NONE"
            local surface = background and tint(bg, 0.05) or "NONE"
            local contrast_bg = background and surface or base
            local selection = tint(bg, 0.18)
            for _, group in ipairs(canvas) do
              update_highlight(group, { bg = opaque and base or "NONE", ctermbg = "NONE" })
            end
            update_highlight("CursorLineNr", { fg = text, bg = cursor, bold = true })
            for _, group in ipairs({ "CursorLine", "CursorLineFold", "CursorLineSign" }) do
              update_highlight(group, { bg = cursor })
            end
            for _, group in ipairs({ "NormalFloat", "StatusLineNC", "Pmenu", "WhichKeySeparator" }) do
              update_highlight(group, { bg = surface })
            end
            for _, group in ipairs({ "LineNr", "LineNrAbove", "LineNrBelow", "Comment" }) do
              update_highlight(group, { fg = readable(muted, contrast_bg, 4.5) })
            end
            for severity, color in pairs(accents) do
              update_highlight("DiagnosticFloating" .. severity, { fg = readable(color, contrast_bg, 4.5), bg = surface })
            end
            for mode, color in pairs(modes) do
              vim.api.nvim_set_hl(0, "MiniStatuslineMode" .. mode, {
                fg = readable(color, contrast_bg, 4.5), bg = surface, bold = true,
              })
            end
            local border = readable(bg, contrast_bg, 1.8)
            update_highlight("FloatBorder", { fg = border, bg = surface })
            update_highlight("FloatTitle", { fg = text, bg = surface, bold = true })
            update_highlight("WinSeparator", { fg = border, bg = opaque and base or "NONE" })
            local selected_text = readable(text, selection, 4.5)
            update_highlight("Visual", { bg = selection, fg = selected_text == text and "NONE" or selected_text })
            update_highlight("PmenuSel", { fg = selected_text, bg = selection, reverse = false })
          end
          apply_palette()

          -- Neovim's initial OSC 11 query runs before user config and only sets 'background'.
          vim.api.nvim_create_autocmd({ "VimEnter", "VimResume", "FocusGained" }, {
            callback = function() vim.api.nvim_ui_send("\027]11;?\007") end,
          })
          vim.api.nvim_create_autocmd("TermResponse", {
            callback = function(event)
              local r, g, b = event.data.sequence:match("^\027%]11;rgba?:(%x+)/(%x+)/(%x+)")
              if not r or #r > 4 or #g > 4 or #b > 4 then return end

              local function channel(hex)
                return math.floor(255 * tonumber(hex, 16) / (16 ^ #hex - 1) + 0.5)
              end
              apply_palette(rgb(channel(r), channel(g), channel(b)))
            end,
          })

          for _, severity in ipairs({ "Error", "Warn", "Info", "Hint" }) do
            local color = vim.api.nvim_get_hl(0, { name = "Diagnostic" .. severity, link = false })
            vim.api.nvim_set_hl(0, "DiagnosticSign" .. severity, { fg = color.fg, ctermfg = color.ctermfg })
            vim.api.nvim_set_hl(0, "DiagnosticUnderline" .. severity, { undercurl = true, sp = color.fg })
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
