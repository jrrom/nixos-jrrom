# Values read by more than one file. A value only one file needs stays in
# that file. Per-user paths come from home-manager (config.home.homeDirectory)
# inside home modules, not from here.
{ lib, ... }:
{
  options.constants = lib.mkOption {
    type = lib.types.attrs;
    default = rec {
      # --- You ---
      admin = "jrrom"; # owns the repo and the KeePassXC database
      sshKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFO1kn/983377PaE6JQO9UoiJ67ZZWNZxyouUVkhJYKd maintainer@jrrom.com"
      ];

      # --- Repo & secrets (admin only) ---
      repo = "/home/${admin}/nixos-jrrom";
      sops = {
        keepassDb = "/home/${admin}/kDrive/Passwords.kdbx";
        keepassEntry = "Centre/sops-nix";
      };

      # --- Look & feel (same for every user) ---
      theme = {
        gap = 16;
        mode = "dark";
        builtinSource = "Gruvbox";
      };

      cursor = {
        size = 24;
        name = "Bibata-Modern-Ice";
        pkg = "bibata-cursors"; # nixpkgs name
      };

      font = {
        mono = "Maple Mono";
        sans = "Alegreya Sans";
        console = "Lat2-Terminus16"; # in kbd
        symbols = "Symbols Nerd Font Mono";
        dpi = "142";
      };

      # --- Emacs (read by desktop/emacs/config.org) ---
      emacs.denoteDir = "~/kDrive/Denote"; # ~ = whoever runs emacs

      # --- Selfhosted (modules/server/selfhosted.nix) ---
      selfhosted = {
        host = "oracle"; # hostName of the machine running the services

        # Public websites: each gets an up / domain-expiry / certificate-expiry check in Gatus
        websites = {
          jrrom = "https://jrrom.com";
        };

        # Services on `host`: each gets a Gatus button and an up check
        ports = {
          gatus = 8080;
          linkding = 9090;
          ntfy = 2586;
          pdf = 8123;
        };
      };
    };
  };
}
