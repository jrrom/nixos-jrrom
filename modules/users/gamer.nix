{ ... }:
{
  flake.nixosModules.gamer = { config, ... }: {
    sops.secrets.gamer-password.neededForUsers = true;

    users.users.gamer = {
      isNormalUser = true;
      hashedPasswordFile = config.sops.secrets.gamer-password.path;
      extraGroups = [ "networkmanager" ];
    };

    # Declared so the user still gets every aspect's home half (sharedModules)
    home-manager.users.gamer = { };
  };
}
