{
  flake.modules.homeManager.neovim.programs.nixvim.plugins.which-key = let
    builtinHints = {
      "[b" = "Previous buffer";
      "]b" = "Next buffer";
      za = "Toggle fold";
      zA = "Toggle fold recursively";
      zo = "Open fold";
      zO = "Open fold recursively";
      zc = "Close fold";
      zC = "Close fold recursively";
      zv = "Reveal cursor line";
    };
    icons = icon: color: map (pattern: {inherit pattern icon color;});
  in {
    enable = true;
    luaConfig.post = ''
      local function fit_hints()
        local options = require("which-key.config").options
        options.show_help = vim.o.columns >= 60
        options.show_keys = options.show_help
        options.win.padding = vim.o.lines < 18 and { 0, 1 } or { 1, 2 }
      end
      vim.api.nvim_create_autocmd({ "VimEnter", "VimResized" }, { callback = vim.schedule_wrap(fit_hints) })
    '';
    settings = {
      triggers = map (key: {
        __unkeyed-1 = key;
        mode = "n";
      }) ["<leader>b" "<leader>c" "<leader>f" "<leader>g" "<leader>u" "g" "s" "[" "]" "z"];

      plugins = {
        marks = false;
        registers = false;
        spelling.enabled = false;
        presets = false;
      };

      # Match the feature before WhichKey falls back to the buffer type or words like "toggle".
      icons.rules =
        (map (pattern: {
          inherit pattern;
          cat = "filetype";
          name = "git";
        }) ["%f[%a]git" "hunk" "^next file$" "^previous file$" "^toggle compact mode$"])
        ++ icons "󰈔" "cyan" ["^buffer$" "^close .*buffer" "^previous buffer$" "^next buffer$"]
        ++ icons "󱖫" "green" ["diagnostic"]
        ++ icons "" "yellow" ["warning"]
        ++ icons "" "red" ["error"]
        ++ icons "" "cyan" ["format"]
        ++ icons "󰍉" "blue" ["codelens"]
        ++ icons "󰌵" "yellow" ["inlay hints"]
        ++ icons "󰖶" "cyan" ["visual wrap"]
        ++ icons "" "purple" ["fold" "reveal cursor line"]
        ++ icons "󰅪" "cyan" ["surrounding"]
        ++ icons "" "green" ["^find" "^grep" "reference highlighting"]
        ++ icons "" "orange" ["^code" "^go to" "^lsp" "^rename" "^signature"]
        ++ icons "" "yellow" ["^toggle$"];

      spec =
        [
          {
            __unkeyed-1 = "<leader>b";
            group = "Buffer";
          }
          {
            __unkeyed-1 = "<leader>c";
            group = "Code";
          }
          {
            __unkeyed-1 = "<leader>f";
            group = "Find";
          }
          {
            __unkeyed-1 = "<leader>g";
            group = "Git";
          }
          {
            __unkeyed-1 = "<leader>u";
            group = "Toggle";
          }
        ]
        ++ builtins.attrValues (builtins.mapAttrs (key: desc: {
            __unkeyed-1 = key;
            inherit desc;
          })
          builtinHints);

      filter.__raw = ''
        function(mapping)
          local key = vim.keycode(mapping.lhs)
          local leader = vim.g.mapleader or "\\"
          local buffer = leader .. "b"
          local code = leader .. "c"
          local find = leader .. "f"
          local git = leader .. "g"
          local toggle = leader .. "u"
          return vim.list_contains({
            buffer, buffer .. "d", buffer .. "o",
            code, code .. "a", code .. "c", code .. "d", code .. "f", code .. "l", code .. "r",
            find, find .. "f", find .. "F", find .. "g", find .. "r", find .. "b", find .. "h", leader .. "/",
            find .. "s", find .. "S", find .. "d", find .. "D",
            git, git .. "d", git .. "D", git .. "p",
            toggle, toggle .. "d", toggle .. "f", toggle .. "h", toggle .. "l", toggle .. "r", toggle .. "w",
            toggle .. "D", toggle .. "F", toggle .. "H", toggle .. "L", toggle .. "R", toggle .. "W",
            "gd", "gD", "gy", "gI", "gr", "gK",
            "sa", "sd", "sr", "sf", "sF", "sh",
            "[d", "]d", "[w", "]w", "[e", "]e", "[h", "]h", "[f", "]f",
            "zK", "zR", "zM",
            ${builtins.concatStringsSep ", " (map builtins.toJSON (builtins.attrNames builtinHints))},
          }, key) or (key == "gc" and mapping.desc == "Toggle compact mode")
        end
      '';
    };
  };
}
