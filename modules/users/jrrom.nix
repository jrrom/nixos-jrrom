{ self, config, ... }:
let
  c    = config.constants;
  name = "jrrom";
  me   = c.users.${name};
in {
  flake.nixosModules.user-jrrom = { config, ... }: {
    sops.secrets."${name}-password".neededForUsers = true;

    users.users.${name} = {
      isNormalUser = true;
      hashedPasswordFile = config.sops.secrets."${name}-password".path;
      extraGroups = [
        "wheel" "networkmanager" "floppy" "audio" "cdrom" "video"
        "usb" "users" "plugdev" "pipewire" "docker" "libvirt"
        "scanner" "lp"
      ];
    };

    nix.settings.trusted-users = [ name ];

    home-manager.users.${name} = {
      imports = with self.homeModules; [
        desktop
        firefox
        sioyek
      ];

      programs.git = {
        enable = true;
        settings.user = {
          name  = me.gitName;
          email = me.gitEmail;
        };
      };

      programs.umbriel.settings.general.autostart = [
        "firefox" "strawberry" "keepassxc" "kDrive"
      ];
    };
  };
}
