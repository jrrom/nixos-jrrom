{ config, lib, ... }:
let
  inherit (config.constants.selfhosted) ports urls websites;
  port = name: toString ports.${name};

  admin = "jrrom";
  topic = "alerts";

  check = name: url: interval: condition: {
    inherit name url interval;
    conditions = [ condition ];
    alerts = [
      {
        type = "ntfy";
        failure-threshold = 2;
      }
    ];
  };
  up = "[STATUS] == 200";

  watch = name: url: [
    (check name url "2m" up)
    (check "${name}-domain" url "24h" "[DOMAIN_EXPIRATION] > 720h")
    (check "${name}-certificate" url "24h" "[CERTIFICATE_EXPIRATION] > 240h")
  ];
in
{
  flake.nixosModules.server =
    { config, pkgs, ... }:
    let
      host = config.networking.hostName;
      services = lib.attrNames (removeAttrs ports [ "gatus" ]); # everything except Gatus itself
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
            buttons =
              lib.mapAttrsToList (name: link: { inherit name link; }) websites
              ++ map (name: {
                inherit name;
                link = urls.${name};
              }) services;
          };

          alerting.ntfy = {
            url = urls.ntfy;
            inherit topic;
            token = "\${NTFY_TOKEN}";
            click = urls.gatus;
            default-alert.send-on-resolved = true;
          };

          endpoints =
            lib.concatLists (lib.mapAttrsToList watch websites)
            ++ map (name: check name urls.${name} "2m" up) services;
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
          base-url = urls.ntfy;
          listen-http = ":${port "ntfy"}";
          auth-default-access = "deny-all";
          enable-login = true;
        };
      };

      # Subscribes ntfy account to `topic`
      systemd.services.ntfy-subscribe = {
        after = [ "ntfy-sh.service" ];
        requires = [ "ntfy-sh.service" ];
        wantedBy = [ "multi-user.target" ];
        serviceConfig.Type = "oneshot";
        path = [ pkgs.curl ];
        script = ''
          curl -s --retry 10 --retry-connrefused \
            -H "Authorization: Bearer $(cat ${config.sops.secrets.ntfy-token.path})" \
            -d '{"base_url": "${urls.ntfy}", "topic": "${topic}"}' \
            http://localhost:${port "ntfy"}/v1/account/subscription
        '';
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
        address = "0.0.0.0";
        port = ports.linkding;
        environmentFile = templates."linkding.env".path;
      };

      # --- pdf ---
      services.bentopdf = {
        enable = true;
        domain = host;
        nginx.enable = true;
        nginx.virtualHost.listen = [
          {
            addr = "0.0.0.0";
            port = ports.pdf;
          }
        ];
      };

      # --- it-tools ---
      services.nginx.virtualHosts.it-tools = {
        listen = [
          {
            addr = "0.0.0.0";
            port = ports.tools;
          }
        ];
        root = "${pkgs.it-tools}/lib";
        locations."/".tryFiles = "$uri $uri/ /index.html";
      };

      # --- CyberChef ---
      services.nginx.virtualHosts.cyberchef = {
        listen = [
          {
            addr = "0.0.0.0";
            port = ports.cyberchef;
          }
        ];
        root = "${pkgs.cyberchef}/share/cyberchef";
      };
    };
}
