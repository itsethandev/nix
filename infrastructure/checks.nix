{
  config,
  configurationTree,
  inputs,
  hyprland,
  lib,
  roots,
  withSystem,
  ...
}: let
  inherit (lib) mkOption types;
  root = ../.;
  owner = path: lib.removeSuffix ".nix" (baseNameOf path);
  units = directory: let
    entries = lib.filterAttrs (name: type:
      if type == "directory"
      then lib.filesystem.listFilesRecursive (directory + "/${name}") != []
      else lib.hasSuffix ".nix" name) (builtins.readDir directory);
    paths = map (name: directory + "/${name}") (builtins.attrNames entries);
  in
    assert require (lib.allUnique (map owner paths)) "${label directory} contains duplicate file and directory names"; paths;
  features = units ../features;
  hosts = units ../hosts;
  shells = units ../shells;
  label = path: lib.removePrefix "${toString root}/" (toString path);
  require = condition: message:
    if condition
    then true
    else throw "Architecture check: ${message}";
  all = lib.all (result: result);
  forceValues = attrs: lib.all (value: builtins.seq value true) (builtins.attrValues attrs);
  attrsOption = type:
    mkOption {
      type = types.lazyAttrsOf type;
      default = {};
    };

  # Use the same deferred-module declarations as the deployment plumbing.
  deploymentOptions = (import ./configurations.nix {inherit inputs lib;}).options;
  perSystemOption = mkOption {
    type = types.deferredModule;
    default = {};
  };
  featureOptions = {
    flake = mkOption {
      default = {};
      type = types.submodule {
        options = {
          modules = attrsOption (types.lazyAttrsOf types.deferredModule);
          overlays = attrsOption (types.functionTo (types.functionTo (types.lazyAttrsOf types.unspecified)));
        };
      };
    };
    perSystem = perSystemOption;
  };
  hostOptions =
    deploymentOptions
    // {
      flake = mkOption {
        default = {};
        type = types.submodule {
          options = {
            nixosConfigurations = attrsOption types.raw;
            darwinConfigurations = attrsOption types.raw;
          };
        };
      };
    };
  shellOptions.perSystem = perSystemOption;

  evaluate = options: path: let
    evaluated =
      (lib.evalModules {
        class = "flake";
        specialArgs = {
          inherit inputs withSystem hyprland;
          self = inputs.self;
        };
        modules = [
          {inherit options;}
          (configurationTree path)
        ];
      }).config;
  in
    assert require (lib.all (name: builtins.hasAttr name options) (builtins.attrNames evaluated))
    "${label path} declares an output outside its allowed namespaces"; evaluated;
  evaluateSystem = namespace: module: system: let
    evaluated =
      (lib.evalModules {
        class = "perSystem";
        specialArgs = {
          inherit system;
          pkgs = withSystem system ({pkgs, ...}: pkgs);
        };
        modules = [
          {options.${namespace} = attrsOption types.package;}
          module
        ];
      }).config;
  in
    assert require (builtins.attrNames evaluated == [namespace])
    "perSystem.${system} declares an output outside ${namespace}";
      evaluated.${namespace};
  forceDerivations = attrs:
    lib.all (value: builtins.isString value.drvPath) (builtins.attrValues attrs);

  checkFeature = path: let
    evaluated = evaluate featureOptions path;
    exports = evaluated.flake.modules;
    classes = builtins.attrNames exports;
    packages = map (evaluateSystem "packages" evaluated.perSystem) config.systems;
  in
    builtins.addErrorContext "while checking feature ${label path}" (all [
      (require (lib.all (name: builtins.elem name ["modules" "overlays"]) (builtins.attrNames evaluated.flake))
        "${label path} declares a flake output outside modules and overlays")
      (require (lib.all (class: builtins.elem class ["nixos" "darwin" "homeManager"]) classes)
        "${label path} exports an unsupported module class")
      (require (classes != [] && lib.all (modules: builtins.attrNames modules == [(owner path)]) (builtins.attrValues exports))
        "${label path} must export only flake.modules.<class>.${owner path} in at least one class")
      (lib.all forceValues (builtins.attrValues exports))
      (forceValues evaluated.flake.overlays)
      (lib.all forceDerivations packages)
    ]);
  checkHost = path: let
    evaluated = evaluate hostOptions path;
    nixos = builtins.attrNames evaluated.flake.nixosConfigurations;
    darwin = builtins.attrNames evaluated.flake.darwinConfigurations;
    deployments = nixos ++ darwin;
    isDeployment = value: builtins.isAttrs value && value ? config && value ? options;
  in
    builtins.addErrorContext "while checking host ${label path}" (all [
      (require (lib.all (name: builtins.elem name ["nixosConfigurations" "darwinConfigurations"]) (builtins.attrNames evaluated.flake))
        "${label path} declares a flake output outside deployment configurations")
      (require (deployments == [(owner path)]) "${label path} must export one deployment named ${owner path}")
      (require (nixos == builtins.attrNames evaluated.nixos)
        "${label path} must pair its nixos fragments with its NixOS deployments")
      (require (darwin == builtins.attrNames evaluated.darwin)
        "${label path} must pair its darwin fragments with its Darwin deployments")
      (require (lib.all (name: builtins.elem name deployments) (builtins.attrNames evaluated.home))
        "${label path} has a home fragment without a deployment in this folder")
      (require (lib.all isDeployment (builtins.attrValues evaluated.flake.nixosConfigurations ++ builtins.attrValues evaluated.flake.darwinConfigurations))
        "${label path} deployment outputs must be evaluated system module results")
      (lib.all forceValues [evaluated.nixos evaluated.darwin evaluated.home])
    ]);
  checkShell = path: let
    evaluated = evaluate shellOptions path;
    outputs = map (evaluateSystem "devShells" evaluated.perSystem) config.systems;
  in
    builtins.addErrorContext "while checking shell ${label path}" (all [
      (require (lib.unique (lib.concatMap builtins.attrNames outputs) == [(owner path)])
        "${label path} must define only perSystem.devShells.${owner path} on at least one system")
      (lib.all forceDerivations outputs)
    ]);

  files = lib.filesystem.listFilesRecursive root;
  nixFiles = builtins.filter (path: lib.hasSuffix ".nix" (toString path)) files;
  importedFiles = configurationTree.leaves roots;
  checkImport = path:
    if lib.hasSuffix ".pkg.nix" (toString path)
    then
      require (lib.any (unit: lib.hasPrefix "${toString unit}/" (toString path)) (features ++ hosts ++ shells) && !(builtins.elem path importedFiles))
      "${label path} must be a package expression inside its owner"
    else
      require (path == ../flake.nix || builtins.elem path importedFiles)
      "${label path} is not automatically imported";
  configurationNames = lib.unique (lib.concatMap
    (lib.splitString "/")
    (map (path: lib.removeSuffix ".pkg" (lib.removeSuffix ".nix" (label path))) nixFiles));
  checkLayout = all (
    map (name:
      require (builtins.match "[a-z0-9]+(-[a-z0-9]+)*" name != null)
      "configuration path component '${name}' must use lowercase kebab-case")
    configurationNames
    ++ map checkImport nixFiles
  );
  siblings = {
    "AGENTS.md" = ["README.md" "CONTRIBUTING.md"];
    "README.md" = ["CONTRIBUTING.md"];
    "CONTRIBUTING.md" = [];
  };
  documents =
    builtins.filter (path: builtins.hasAttr (baseNameOf path) siblings)
    files;
  checkDocument = path: let
    name = baseNameOf path;
    directory = dirOf path;
    linked = source: target: let
      relative = lib.removePrefix "${toString (dirOf source)}/" (toString target);
    in
      require (lib.hasInfix "](${relative})" (builtins.readFile source))
      "${label source} must link to ${relative}";
    checkParent = dir: let
      parent = dir + "/${name}";
    in
      if builtins.pathExists parent
      then linked parent path
      else if dir == root
      then throw "Architecture check: ${label path} needs a root ${name}"
      else checkParent (dirOf dir);
    peers = map (file: directory + "/${file}") siblings.${name};
  in
    (directory == root || checkParent (dirOf directory))
    && lib.all (linked path) (builtins.filter builtins.pathExists peers);
  formattingSource = lib.fileset.toSource {
    inherit root;
    fileset = lib.fileset.unions nixFiles;
  };
  checkHyprland = pkgs: let
    legacyBind = "SUPER, F2, exec, example";
    render = configType: let
      home = inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          {wayland.windowManager.hyprland.settings.bind = lib.mkIf (configType == "hyprlang") [legacyBind];}
          ({config, ...}: {
            home = {
              username = "tester";
              homeDirectory = "/home/tester";
              stateVersion = "25.11";
            };
            programs.ghostty.enable = true;
            wayland.windowManager.hyprland = {
              inherit configType;
              enable = true;
              systemd.enable = false;
              settings.bind = hyprland.inGhostty config "SUPER + F1" "example";
            };
          })
        ];
      };
    in
      home.config;
  in
    require ((render "hyprlang").wayland.windowManager.hyprland.settings.bind == [legacyBind]) "Lua launcher changed legacy Hyprland bindings"
    && require (lib.hasInfix ''hl.bind("SUPER + F1"'' (render "lua").xdg.configFile."hypr/hyprland.lua".text) "Missing Hyprland Lua launcher";
in {
  perSystem = {pkgs, ...}: let
    check = name: result:
      assert result;
        pkgs.runCommand name {} ''
          touch "$out"
        '';
  in {
    checks =
      {
        architecture-features = check "architecture-features" (lib.all checkFeature features);
        architecture-hosts = check "architecture-hosts" (lib.all checkHost hosts);
        architecture-shells = check "architecture-shells" (lib.all checkShell shells);
        architecture-layout = check "architecture-layout" checkLayout;
        documentation = check "documentation" (lib.all checkDocument documents);
        formatting = pkgs.runCommand "nix-formatting" {nativeBuildInputs = [pkgs.alejandra];} ''
          alejandra --check ${formattingSource}
          touch "$out"
        '';
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        hyprland-launcher = check "hyprland-launcher" (checkHyprland pkgs);
      };
  };
}
