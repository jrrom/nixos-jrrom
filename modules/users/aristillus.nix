{ ... }:
let
  name = "aristillus";
in {
  flake.nixosModules.user-aristillus = { config, ... }: {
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
  };
}
