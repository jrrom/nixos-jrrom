{ inputs, config, ... }:
let
  c = config.constants;
in {
  flake.nixosModules.n8n = { config, ... }: {
    sops.secrets.n8n-encryption-key.restartUnits = [ "n8n.service" ];

    services.n8n = {
      enable = true;
      environment = {
        N8N_PORT = c.ports.n8n;
        N8N_SECURE_COOKIE = "false";
        N8N_ENCRYPTION_KEY_FILE = config.sops.secrets.n8n-encryption-key.path;
      };
    };
  };
}
