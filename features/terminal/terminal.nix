{
  flake.modules.homeManager.terminal = {
    config,
    lib,
    options,
    pkgs,
    ...
  }: let
    copyCommand =
      if pkgs.stdenv.hostPlatform.isLinux
      then lib.getExe' pkgs.wl-clipboard "wl-copy"
      else "pbcopy";
    shellAliases = {
      cat = "bat";
      cd = "z";
      l = "eza -lah";
      ll = "eza -lh";
      ls = "eza --icons=always";
      tree = "eza -T";
    };
  in {
    config = lib.mkMerge [
      {
        home.packages = [pkgs.bat];
        xdg.configFile."bat/config".text = ''
          --theme="base16"
        '';

        programs = {
          eza = {
            enable = lib.mkDefault true;
            enableFishIntegration = lib.mkDefault true;
            git = lib.mkDefault true;
            icons = lib.mkDefault "auto";
          };

          fish = {
            enable = lib.mkDefault true;
            binds."\\cy" = {
              command = lib.mkDefault "accept-autosuggestion";
              mode = lib.mkDefault "insert";
            };
            interactiveShellInit = ''
              fish_vi_key_bindings
              set fish_greeting

              function last_history_item
                echo $history[1]
              end
              abbr -a !! --position anywhere --function last_history_item

              function __list_directory_on_change --on-variable PWD
                status is-interactive; and ls
              end
            '';
            shellAbbrs."C" = {
              position = lib.mkDefault "anywhere";
              expansion = lib.mkDefault copyCommand;
            };
            inherit shellAliases;
          };

          fzf = {
            enable = lib.mkDefault true;
            enableFishIntegration = lib.mkDefault true;
            fileWidget.options = [
              "-i"
              "-e"
            ];
            historyWidget.options = [
              "-i"
              "-e"
            ];
          };

          starship = {
            enable = lib.mkDefault true;
            enableFishIntegration = lib.mkDefault true;
            enableTransience = lib.mkDefault true;
            settings = {
              bun.disabled = lib.mkDefault true;
              cmd_duration.disabled = lib.mkDefault true;
              gcloud.disabled = lib.mkDefault true;
              git_branch.format = lib.mkDefault "[$branch(:$remote_branch)]($style) ";
              hostname.ssh_symbol = lib.mkDefault "";
              nodejs.disabled = lib.mkDefault true;
              package.disabled = lib.mkDefault true;
              rust.disabled = lib.mkDefault true;
              username.disabled = lib.mkDefault true;
            };
          };

          zoxide = {
            enable = lib.mkDefault true;
            enableFishIntegration = lib.mkDefault true;
          };
        };
      }
      (lib.optionalAttrs (options ? stylix.enable) (lib.mkIf config.stylix.enable {
        stylix.targets.bat.enable = false;
        # Fish loads conf.d before Stylix runs Base16 in both system and user config.fish.
        xdg.configFile."fish/conf.d/base16-background.fish".text = ''
          status is-interactive; and set -gx BASE16_SHELL_SET_BACKGROUND false
        '';
      }))
    ];
  };
  flake.modules.darwin.terminal = {config, ...}: {
    environment.shells = [config.programs.fish.package];
    programs.fish.enable = true;
  };
}
