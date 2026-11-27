# Values shared by the whole flake. Nothing here depends on which user is
# logged in: per-user paths come from home-manager (config.home.homeDirectory,
# config.xdg.configHome) inside the home modules.
{ lib, ... }: {
  options.constants = lib.mkOption {
    type = lib.types.attrs;
    default = rec {
      # --- You ---
      admin   = "jrrom"; # owns the repo and the KeePassXC database
      website = "https://jrrom.com";

      users = {
        jrrom = {
          gitName  = "jrrom";
          gitEmail = "77691121+jrrom@users.noreply.github.com";
        };
      };

      # --- Machines ---
      hosts = {
        laptop = {
          hostName      = "jrrom";
          hostId        = "ede53986"; # ZFS
          timeZone      = "Europe/Paris";
          defaultLocale = "en_IN";
          extraLocales  = [ "en_US.UTF-8/UTF-8" ];
        };
        oracle = {
          hostName      = "oracle";
          sshUser       = "aristillus"; # used by the deploy scripts
          timeZone      = "Asia/Kolkata";
          defaultLocale = "en_IN";
          extraLocales  = [ "en_US.UTF-8/UTF-8" ];
          allowedPorts  = [ 22 ];
          authorizedKeys = [
            "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFO1kn/983377PaE6JQO9UoiJ67ZZWNZxyouUVkhJYKd maintainer@jrrom.com"
          ];
        };
      };

      # --- Repo & secrets (admin only) ---
      repo = "/home/${admin}/nixos-jrrom";
      sops = {
        keepassDb    = "/home/${admin}/kDrive/Passwords.kdbx";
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
        pkg  = "bibata-cursors"; # nixpkgs name
      };

      font = {
        mono    = "Maple Mono";
        sans    = "Alegreya Sans";
        console = "Lat2-Terminus16"; # in kbd
        symbols = "Symbols Nerd Font Mono";
        dpi     = "142";
      };

      # --- Emacs ---
      emacs.denoteDir = "~/kDrive/Denote"; # ~ = whoever runs emacs

      # --- Firefox ---
      firefox = {
        homepage = "http://${hosts.oracle.hostName}:${toString dashboardPort}";
        pack     = [ "en-GB" ];
        search   = [ "qwant" "ddg" "wikipedia" ];
        default  = "qwant";
      };

      # --- Selfhosted ---
      dashboardPort = 8082; # homepage-dashboard, kept out of `ports` so it doesn't list itself
      ports = {
        gotify       = 8070;
        karakeep     = 7778;
        n8n          = 5678;
        stirling-pdf = 8123;
        uptime-kuma  = 3001;
      };
    };
  };
}
