{ self, ... }:
let
  name = "gamer";
in {
  flake.nixosModules.user-gamer = { config, ... }: {
    sops.secrets."${name}-password".neededForUsers = true;

    users.users.${name} = {
      isNormalUser = true;
      hashedPasswordFile = config.sops.secrets."${name}-password".path;
      extraGroups = [ "networkmanager" ];
    };

    home-manager.users.${name} = {
      imports = with self.homeModules; [
        desktop
      ];
    };
  };
}
