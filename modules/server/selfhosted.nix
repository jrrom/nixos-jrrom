{ config, lib, ... }:
let
  inherit (config.constants.selfhosted) ports;
  port = name: toString ports.${name};

  admin = "jrrom";
  website = "https://jrrom.com";
in
{
  flake.nixosModules.server =
    { config, ... }:
    let
      host = config.networking.hostName;
      url = name: "http://${host}:${port name}";
      others = removeAttrs ports [ "gatus" ]; # every service except Gatus itself
      inherit (config.sops) placeholder templates;
    in
    {
      # --- Shared secrets (secrets/oracle.yaml) ---
      sops.secrets = {
        selfhosted-password = { };
        selfhosted-password-hash = { };
        ntfy-token = { };
      };

      # --- Gatus ---
      sops.templates."gatus.env" = {
        content = "NTFY_TOKEN=${placeholder.ntfy-token}";
        restartUnits = [ "gatus.service" ];
      };
      services.gatus = {
        enable = true;
        environmentFile = templates."gatus.env".path;
        settings = {
          web.port = ports.gatus;
          ui = {
            title = host;
            header = host;
            buttons = [
              {
                name = "website";
                link = website;
              }
            ]
            ++ lib.mapAttrsToList (name: _: {
              inherit name;
              link = url name;
            }) others;
          };
          alerting.ntfy = {
            url = url "ntfy";
            topic = "alerts";
            token = "\${NTFY_TOKEN}"; # Gatus fills this in from environmentFile
            click = url "gatus";
            default-alert = {
              failure-threshold = 3;
              send-on-resolved = true;
            };
          };
          endpoints =
            let
              check = name: target: {
                inherit name;
                url = target;
                interval = "2m";
                conditions = [ "[STATUS] == 200" ];
                alerts = [ { type = "ntfy"; } ];
              };
            in
            [ (check "website" website) ] ++ lib.mapAttrsToList (name: _: check name (url name)) others;
        };
      };

      # --- ntfy ---
      sops.templates."ntfy.env" = {
        content = ''
          NTFY_AUTH_USERS=${admin}:${placeholder.selfhosted-password-hash}:admin
          NTFY_AUTH_TOKENS=${admin}:${placeholder.ntfy-token}:gatus
        '';
        restartUnits = [ "ntfy-sh.service" ];
      };
      services.ntfy-sh = {
        enable = true;
        environmentFile = templates."ntfy.env".path;
        settings = {
          base-url = url "ntfy";
          listen-http = ":${port "ntfy"}";
          auth-default-access = "deny-all"; # nothing without logging in
          enable-login = true;
        };
      };

      # --- linkding ---
      sops.templates."linkding.env" = {
        content = ''
          LD_SUPERUSER_NAME=${admin}
          LD_SUPERUSER_PASSWORD=${placeholder.selfhosted-password}
        '';
        restartUnits = [ "linkding.service" ];
      };
      services.linkding = {
        enable = true;
        address = "0.0.0.0"; # default is localhost only
        port = ports.linkding;
        environmentFile = templates."linkding.env".path;
      };

      # --- stirling-pdf ---
      sops.templates."stirling-pdf.env" = {
        content = ''
          SECURITY_INITIALLOGIN_USERNAME=${admin}
          SECURITY_INITIALLOGIN_PASSWORD=${placeholder.selfhosted-password}
        '';
        restartUnits = [ "stirling-pdf.service" ];
      };
      services.stirling-pdf = {
        enable = true;
        environment = {
          SERVER_PORT = port "stirling-pdf";
          SECURITY_ENABLELOGIN = "true";
        };
        environmentFiles = [ templates."stirling-pdf.env".path ];
      };
    };
}
