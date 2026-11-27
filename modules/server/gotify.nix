{ inputs, config, ... }:
let
  c = config.constants;
in {
  flake.nixosModules.gotify = { config, ... }: {
    sops.secrets.gotify-admin-password = { };

    # Only read on first start, when gotify creates its admin account
    sops.templates."gotify.env" = {
      content = ''
        GOTIFY_DEFAULTUSER_PASS=${config.sops.placeholder.gotify-admin-password}
      '';
      restartUnits = [ "gotify-server.service" ];
    };

    services.gotify = {
      enable = true;
      environment = {
        GOTIFY_DATABASE_DIALECT = "sqlite3";
        GOTIFY_SERVER_PORT = c.ports.gotify;
      };
      environmentFiles = [ config.sops.templates."gotify.env".path ];
    };
  };
}
