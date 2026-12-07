{ inputs, config, ... }:
let
  c = config.constants;
in
{
  flake.nixosModules.desktop = { ... }: {
    nixpkgs.overlays = [ inputs.nur.overlays.default ];
  };

  flake.homeModules.desktop = { config, pkgs, ... }: {
    home.file.".config/mozilla/firefox/profiles.ini".force = true;

    programs.keepassxc = {
      enable = true;
      settings = {
        General.ConfigVersion = 2;
        GUI.ApplicationTheme = "dark";
        Browser = {
          Enabled = true;
          UpdateBinaryPath = false;
        };
      };
    };

    xdg.configFile."tridactyl/tridactylrc".text = ''
      set newtab about:blank
    '';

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
        keepassxc-browser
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
          StartPage = "homepage-locked";
          Locked = true;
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
