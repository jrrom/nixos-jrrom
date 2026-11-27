# Machines with a screen.
{ self, config, ... }:
let
  c = config.constants;
in {
  flake.nixosModules.desktop = { pkgs, ... }: {
    imports = with self.nixosModules; [
      home-manager
      nur

      auth
      connection
      font
      input
      keyd
      printing
      virtualisation
      xdg

      emacs
      kDrive
      obs
      packages

      noctalia-greeter
      noctalia
      umbriel
    ];

    services.fwupd.enable = true;

    programs.nh = {
      enable = true;
      flake = c.repo;
    };

    programs.dconf.enable = true;
    environment.sessionVariables.XDG_DATA_DIRS = [
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
    ];
  };

  # What every desktop user gets in home-manager
  flake.homeModules.desktop = {
    imports = with self.homeModules; [
      gui
      noctalia
      umbriel
      firefox
    ];
  };
}
