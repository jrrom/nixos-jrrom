# Laptop. Attribute name = hostName, so `nh os switch` finds it.
{ inputs, self, ... }:
{
  flake.nixosConfigurations.jrrom = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      base
      desktop

      jrrom
      gamer

      ({ ... }: {
        imports = [
          inputs.disko.nixosModules.default
          inputs.impermanence.nixosModules.impermanence
          ./_hardware.nix
          ./_disk.nix
        ];

        networking.hostName = "jrrom";
        networking.hostId = "ede53986"; # ZFS
        time.timeZone = "Europe/Paris";

        nix.settings = {
          max-jobs = 8;
          cores = 2;
        };

        system.stateVersion = "25.05";
      })
    ];
  };
}
