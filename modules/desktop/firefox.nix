{ inputs, config, ... }:
let
  c = config.constants;
in
{
  flake.nixosModules.desktop = { ... }: {
    # Overlays must be set on NixOS: home-manager uses the system pkgs (useGlobalPkgs)
    nixpkgs.overlays = [ inputs.nur.overlays.default ];
  };

  flake.homeModules.desktop = { config, pkgs, ... }: {
    # Firefox rewrites profiles.ini on start; always replace it with ours
    home.file.".config/mozilla/firefox/profiles.ini".force = true;

    programs.firefox = {
      enable = true;
      package = pkgs.firefox;
      languagePacks = [ "en-GB" ];
      configPath = ".config/mozilla/firefox";

      nativeMessagingHosts = [ pkgs.tridactyl-native ];

      profiles.${config.home.username} = {
        isDefault = true;
        search = {
          order = [
            "qwant"
            "ddg"
            "wikipedia"
          ];
          default = "qwant";
          force = true;
        };
        settings = {
          "browser.download.useDownloadDir" = false; # always ask where to save

          "widget.gtk.global-menu.wayland.enabled" = true;
          "widget.wayland.coordinates-scale.enabled" = true;
          "widget.wayland.native-data-session" = true;
        };
      };

      globalExtensions = with pkgs.nur.repos.rycee.firefox-addons; [
        linkding-extension
        pywalfox
        tridactyl
        {
          package = ublock-origin;
          settings.private_browsing = true;
        }
      ];

      policies = {
        DisableFirefoxAccounts = true;
        DisableTelemetry = true;

        Homepage = {
          URL = "http://${c.selfhosted.host}:${toString c.selfhosted.ports.gatus}";
          StartPage = "homepage";
        };
        NewTabPage = false;

        ExtensionSettings = with pkgs.nur.repos.rycee.firefox-addons; {
          ${ublock-origin.addonId}.default_area = "navbar";
          ${linkding-extension.addonId}.default_area = "navbar";
        };
      };
    };
  };
}
