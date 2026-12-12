{ config, ... }:
let
  c = config.constants;
in
{
  flake.nixosModules.aristillus = { config, ... }: {
    sops.secrets.aristillus-password.neededForUsers = true;

    users.users.aristillus = {
      isNormalUser = true;
      hashedPasswordFile = config.sops.secrets.aristillus-password.path;
      extraGroups = [ "wheel" ];
      openssh.authorizedKeys.keys = c.sshKeys;
    };
  };
}
