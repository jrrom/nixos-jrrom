{ inputs, self, ... }:
{
  flake.systemConfigs.phone = inputs.system-manager.lib.makeSystemConfig {
    modules = [
      inputs.home-manager.nixosModules.home-manager
      inputs.sops-nix.nixosModules.sops
      ./_tailscale.nix

      {
        nixpkgs.hostPlatform = "aarch64-linux";
        sops.age.keyFile = "/var/lib/sops-nix/key.txt";
        nix.enable = true; # home-manager needs nix during activation

        system.autoUpgrade = {
          enable = true;
          flake = "github:jrrom/nixos-jrrom#phone";
        };

        users.users.droid = {
          isNormalUser = true;
          home = "/home/droid";
        };

        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          backupFileExtension = "bak";
          users.droid.imports = [ self.homeModules.base ];
        };
      }
    ];
  };
}
