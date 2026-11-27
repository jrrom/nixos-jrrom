{ inputs, self, config, ... }:
let
  h = config.constants.hosts.oracle;
in {
  flake.nixosConfigurations.${h.hostName} = inputs.nixpkgs.lib.nixosSystem {
    modules = with self.nixosModules; [
      # Profiles
      common
      server

      # Disk
      diskoOracle

      # Services
      gotify
      homepage-dashboard
      karakeep
      n8n
      stirling-pdf
      uptime-kuma

      # Users
      user-aristillus

      oracleModule
    ];
  };

  flake.nixosModules.oracleModule = { lib, ... }: {
    imports = [ ./_hardware/hardwareOracle.nix ];

    networking.hostName = h.hostName;
    networking.useDHCP  = lib.mkDefault true;

    time.timeZone = h.timeZone;
    i18n = {
      defaultLocale = h.defaultLocale;
      extraLocales  = h.extraLocales;
    };

    users.users.root.openssh.authorizedKeys.keys = h.authorizedKeys;

    networking.firewall = {
      trustedInterfaces = [ "tailscale0" ];
      checkReversePath  = "loose";
      allowedTCPPorts   = h.allowedPorts;
    };

    services.tailscale.useRoutingFeatures = "server";

    system.stateVersion = "25.05";
  };
}

