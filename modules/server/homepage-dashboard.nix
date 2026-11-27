{ inputs, config, lib, ... }: {
  flake.nixosModules.homepage-dashboard = { pkgs, ... }: {
    services.homepage-dashboard = {
      enable = true;
      listenPort = toString config.constants.dashboardPort;
      allowedHosts = "${config.constants.hosts.oracle.hostName}:${toString config.constants.dashboardPort}";
      services = [
        {
          "Services" = [
            { "website" = { description = "Website"; href = config.constants.website; }; }
          ] 
          ++ lib.mapAttrsToList (name: value: {
            "${name}" = { href = "http://${config.constants.hosts.oracle.hostName}:${toString value}"; icon = "${name}"; };
          }) config.constants.ports;
        }
      ];
      
      widgets = [
        {
          resources = {
            cpu = true;
            memory = true;
            disk = "/";
            uptime = true;
          };
        }
      ];
    };
  };
}
