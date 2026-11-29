# server — headless machines reached over SSH and Tailscale.
{ config, ... }:
let
  c = config.constants;
in
{
  flake.nixosModules.server = { config, pkgs, ... }: {
    services.openssh = {
      enable = true; # also opens port 22 (services.openssh.openFirewall)
      settings = {
        PasswordAuthentication = false; # keys only
        PermitRootLogin = "prohibit-password"; # root only via key
      };
    };
    users.users.root.openssh.authorizedKeys.keys = c.sshKeys;

    # Used by `nh`
    environment.systemPackages = [ pkgs.dix ];

    # Services are reachable from the tailnet, not the internet
    networking.firewall = {
      trustedInterfaces = [ "tailscale0" ];
      checkReversePath = "loose";
    };
    services.tailscale.useRoutingFeatures = "server";
    services.tailscale.extraUpFlags = [ "--ssh" ];

    boot.loader.systemd-boot.configurationLimit = 5;
    security.sudo.wheelNeedsPassword = false;
  };
}
