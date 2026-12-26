{
  flake.modules.nixos.ssh = {lib, ...}: {
    services.openssh = {
      enable = lib.mkDefault true;
      openFirewall = lib.mkDefault false;
      settings.KbdInteractiveAuthentication = lib.mkDefault false;
      settings.PasswordAuthentication = lib.mkDefault false;
    };
  };
}
