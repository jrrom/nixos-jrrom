{ inputs, self, ... }:
{
  flake.nixosModules.base = { config, lib, ... }: {
    imports = [ inputs.home-manager.nixosModules.default ];

    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;

    i18n = {
      defaultLocale = lib.mkDefault "en_IN";
      extraLocales = [ "en_US.UTF-8/UTF-8" ];
    };

    services.tailscale.enable = true;
    sops.secrets.tailscale-authkey.sopsFile = ../../secrets/shared.yaml;
    services.tailscale.authKeyFile = config.sops.secrets.tailscale-authkey.path;

    # Home Manager is set up here once. Each aspect with a home half adds
    # it to sharedModules, so every home-manager user on the host gets it.
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      sharedModules = [ self.homeModules.base ];
    };
  };

  flake.homeModules.base = { ... }: {
    home.stateVersion = "25.05";
  };
}
