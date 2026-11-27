{ inputs, self, config, ... }:
let
  h = config.constants.hosts.laptop;
in {
  # Named after the hostname, so `nh os switch` / `nixos-rebuild --flake .` find it
  flake.nixosConfigurations.${h.hostName} = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      # Profiles
      common
      desktop

      # Disk
      diskoLaptop
      impermanence

      # Users
      user-jrrom
      user-gamer

      laptopModule
    ];
  };

  flake.nixosModules.laptopModule = { ... }: {
    imports = [ ./_hardware/hardwareLaptop.nix ];

    networking.hostName = h.hostName;
    networking.hostId   = h.hostId;

    time.timeZone = h.timeZone;
    i18n = {
      defaultLocale = h.defaultLocale;
      extraLocales  = h.extraLocales;
    };

    system.stateVersion = "25.05";
  };
}
