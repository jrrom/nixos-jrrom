{ self, ... }:
{
  flake.nixosModules.jrrom = { config, ... }: {
    sops.secrets.jrrom-password.neededForUsers = true;

    users.users.jrrom = {
      isNormalUser = true;
      hashedPasswordFile = config.sops.secrets.jrrom-password.path;
      extraGroups = [
        "wheel"
        "networkmanager"
        "floppy"
        "audio"
        "cdrom"
        "video"
        "usb"
        "users"
        "plugdev"
        "pipewire"
        "docker"
        "libvirt"
        "scanner"
        "lp"
      ];
    };

    nix.settings.trusted-users = [ "jrrom" ];

    home-manager.users.jrrom.imports = [ self.homeModules.jrrom ];
  };

  flake.homeModules.jrrom = { ... }: {
    programs.git = {
      enable = true;
      settings.user = {
        name = "jrrom";
        email = "77691121+jrrom@users.noreply.github.com";
      };
    };

    programs.umbriel.settings.general.autostart = [
      "firefox"
      "strawberry"
      "keepassxc"
      "kDrive"
    ];
  };
}
