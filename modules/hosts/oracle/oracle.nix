{ inputs, self, ... }:
{
  flake.nixosConfigurations.oracle = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      base
      server

      aristillus

      ({ lib, ... }: {
        imports = [
          inputs.disko.nixosModules.default
          ./_hardware.nix
          ./_disk.nix
        ];

        networking.hostName = "oracle"; # = constants.selfhosted.host
        networking.useDHCP = lib.mkDefault true;
        time.timeZone = "Asia/Kolkata";

        system.stateVersion = "25.05";
      })
    ];
  };
}
