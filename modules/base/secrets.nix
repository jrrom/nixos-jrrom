{ inputs, ... }:
{
  flake.nixosModules.base =
    { config, ... }:
    let
      persist = config.environment.persistence."/persistence".enable or false;
    in
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      sops = {
        defaultSopsFile = ../../secrets/${config.networking.hostName}.yaml;
        age.keyFile = (if persist then "/persistence" else "") + "/var/lib/sops-nix/key.txt";
        age.generateKey = false;
        age.sshKeyPaths = [ ]; # no ssh
        gnupg.sshKeyPaths = [ ];
      };

      # Users exist only if declared (modules/users), passwords from sops
      users.mutableUsers = false;
      sops.secrets.root-password.neededForUsers = true;
      users.users.root.hashedPasswordFile = config.sops.secrets.root-password.path;
    };
}
