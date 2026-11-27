{ lib, ... }:
let
  # keyd layer that maps every digit key 0-9 through `f`
  digits = f: lib.genAttrs (map toString (lib.range 0 9)) f;
in
{
  flake.nixosModules.desktop = { pkgs, ... }: {
    # --- Network & Bluetooth ---
    networking = {
      networkmanager.enable = true;
      networkmanager.wifi.powersave = true;
      firewall.enable = true;
    };

    hardware.bluetooth = {
      enable = true;
      powerOnBoot = false;
    };

    # --- Audio ---
    security.rtkit.enable = true; # realtime scheduler for PipeWire
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    # --- Printing & scanning ---
    services.printing = {
      enable = true;
      drivers = [ pkgs.hplip ];
    };
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
    hardware.sane = {
      enable = true;
      extraBackends = [ pkgs.hplipWithPlugin ];
    };

    # --- Keyboard & touchpad ---
    services.libinput.enable = true;
    console.useXkbConfig = true; # use xkb options in the tty
    services.xserver.xkb = {
      layout = "us";
      variant = "altgr-intl";
      options = "compose:ralt";
    };

    # Caps <-> Ctrl, and the number row types symbols by default
    services.keyd = {
      enable = true;
      keyboards.default = {
        ids = [ "*" ];
        settings = {
          main = {
            capslock = "layer(control)";
            leftcontrol = "layer(capslock)";
          }
          // digits (d: "S-${d}");
          shift = digits (d: d);
          capslock = digits (d: d);
          meta = digits (d: "M-${d}");
          "shift+meta" = digits (d: "S-M-${d}");
        };
      };
    };

    # --- Firmware ---
    services.fwupd.enable = true;
  };
}
