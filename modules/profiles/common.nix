# Every machine
{ self, ... }: {
  flake.nixosModules.common = { config, ... }: {
    imports = with self.nixosModules; [
      lix
      nix
      secrets
      shell
      tailscale
    ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    # Users exist only if declared here
    # All passwords from sops
    users.mutableUsers = false;
    sops.secrets.root-password.neededForUsers = true;
    users.users.root.hashedPasswordFile = config.sops.secrets.root-password.path;
  };
}
