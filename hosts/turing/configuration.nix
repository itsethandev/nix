{
  config,
  inputs,
  ...
}: {
  flake.nixosConfigurations.turing = inputs.nixpkgs.lib.nixosSystem {
    modules = [config.nixos.turing];
  };

  nixos.turing = {
    lib,
    pkgs,
    ...
  } @ system: {
    imports =
      [inputs.home-manager.nixosModules.home-manager]
      ++ (with config.flake.modules.nixos; [
        backups
        bluetooth-gamepads
        containers
        desktop
        file-sharing
        gaming
        linux-app-compatibility
        localsend
        networking
        nix
        opencode
        password-manager
        phone-camera
        recording
        ssh
        steam-frame
        switch-pro-controller
        tailscale
        zsa-keyboard
      ]);
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.ethan = config.home.turing;
    };

    boot = {
      consoleLogLevel = 3;
      kernelPackages = pkgs.linuxPackages_latest;
      kernelParams = ["quiet" "rd.udev.log_level=3" "rd.systemd.show_status=auto"];
      loader = {
        efi.canTouchEfiVariables = true;
        limine = {
          enable = true;
          maxGenerations = 20;
        };
        timeout = 0;
      };
      plymouth.enable = true;
    };
    environment.systemPackages = [inputs.blood.packages.${pkgs.stdenv.hostPlatform.system}.default];
    hardware.bluetooth.enable = true;
    i18n.defaultLocale = "en_US.UTF-8";
    networking.hostName = "turing";
    nixpkgs = {
      config.allowUnfree = true;
      overlays = [config.flake.overlays.default];
    };
    fileSharing.user = "ethan";
    steamFrame = {
      countryCode = "US";
      adapterMacAddress = "9C:04:B6:88:D5:B9";
    };
    services.tailscale = {
      serveHostname = "turing.tailnet.ethanbrady.xyz";
      httpsProxies = {
        "443" = 7317;
        "8443" = 3000;
        "8444" = 5173;
      };
    };
    networking.firewall.interfaces.tailscale0 = {
      allowedTCPPorts = [22 3000 5173 5520 6419 8521 25565 38281 445];
      allowedUDPPorts = [22 3000 5173 5520 6419 25565 38281];
    };
    services.gnome.gnome-keyring.enable = true;
    services.greetd.settings.initial_session = {
      user = "ethan";
      command = "${pkgs.uwsm}/bin/uwsm start -e -D Hyprland hyprland.desktop";
    };
    services.restic.backups.r2 = {
      repository = "s3:https://7be572932f308ef922603015d775fdd2.r2.cloudflarestorage.com/backup/turing";
      environmentFile = "/etc/restic/r2.env";
      passwordFile = "/etc/restic/password";
      paths = [
        "/home/ethan/Pictures/Screenshots"
        "/home/ethan/Documents"
        "/home/ethan/Games/saves"
        "/home/ethan/Games/states"
      ];
      exclude = [];
      extraOptions = ["s3.bucket-lookup=path"];
    };
    programs.fish.enable = true;
    programs.zsh.enable = true;
    security.sudo.wheelNeedsPassword = false;
    system.stateVersion = "25.11";
    time.timeZone = "America/Denver";
    users.users.ethan = {
      isNormalUser = true;
      extraGroups = ["networkmanager" "gamemode" "docker" "wheel" "input"];
      shell = system.config.programs.fish.package;
      openssh.authorizedKeys.keyFiles = let
        directory = ../../static/ssh;
        entries = builtins.readDir directory;
      in
        map (file: "${directory}/${file}") (builtins.filter
          (file: entries.${file} == "regular" && lib.hasSuffix ".pub" file)
          (builtins.attrNames entries));
    };
  };

  home.turing = {
    pkgs,
    lib,
    ...
  } @ home: {
    imports = with config.flake.modules.homeManager; [
      agent-browser
      agent-tools
      browser
      bun
      claude-desktop
      coding-tools
      color-picker
      cursor-zoom
      desktop
      development-tools
      dictation
      diff-review
      direnv
      discord
      file-manager
      file-viewers
      gaming
      ghostty
      git
      herdr
      herdr-core
      javascript-toolchain
      music
      neovim
      obsidian
      opencode
      ovis
      password-manager
      pi
      recording
      retroarch
      rust-toolchain
      screenshots
      system-monitor
      terminal
      vite-plus
    ];
    home = {
      packages = with pkgs; [
        cogfly
        dolphin-emu
        gcc
        inputs.helium.packages.${stdenv.hostPlatform.system}.helium
        javaPackages.compiler.temurin-bin.jre-25
        pkg-config
        playwright-test
      ];
      username = "ethan";
      homeDirectory = "/home/ethan";
      stateVersion = "25.11";
    };
    programs.home-manager.enable = true;
    wayland.windowManager.hyprland.settings.bind = let
      # XKB maps the keyboard's F13 to XF86Tools; match its keycode instead.
      chord = "SUPER + CTRL + ALT + SHIFT + code:191";
      hex = lib.getExe home.config.programs.hex.package;
    in [
      {
        _args = [
          chord
          (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${lib.generators.toLua {} "${hex} dictation stop"})")
          {release = true;}
        ];
      }
      {_args = [chord (lib.generators.mkLuaInline "hl.dsp.global(\"discord:discord-push-to-mute\")")];}
      {_args = [chord (lib.generators.mkLuaInline "hl.dsp.exec_cmd(${lib.generators.toLua {} "${hex} dictation start"})")];}
    ];
    stylix.targets.rofi.enable = false;
    programs.git.settings.user = {
      email = "turing@itsEthan.dev";
      name = "Ethan Brady";
    };
    programs.fish.shellAbbrs.pic = "pi -e npm:@agent-sh/computer-use-linux";
  };
}
