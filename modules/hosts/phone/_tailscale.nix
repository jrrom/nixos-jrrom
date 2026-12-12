{
  nixosModulesPath,
  config,
  lib,
  ...
}:
let
  stub = lib.mkOption { type = lib.types.raw; };
in
{
  imports = [ (nixosModulesPath + "/services/networking/tailscale.nix") ];

  # NixOS options the tailscale module reads but system-manager doesn't have
  options.networking = {
    useNetworkd = stub // {
      default = false;
    };
    networkmanager.enable = stub // {
      default = false;
    };
    resolvconf.enable = stub // {
      default = false;
    };
    dhcpcd = stub;
  };
  options.systemd.network = stub;

  config = {
    services.tailscale.enable = true;
    sops.secrets.tailscale-authkey.sopsFile = ../../../secrets/shared.yaml;
    services.tailscale.authKeyFile = config.sops.secrets.tailscale-authkey.path;
  };
}
