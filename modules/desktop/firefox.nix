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
          "browser.startup.homepage" = "http://${c.selfhosted.host}:${toString c.selfhosted.ports.gatus}";
          "browser.newtab.url" = "about:blank";
          "browser.newtabpage.enabled" = false;
          "browser.download.useDownloadDir" = false;

          "widget.gtk.global-menu.wayland.enabled" = true;
          "widget.wayland.coordinates-scale.enabled" = true;
          "widget.wayland.native-data-session" = true;
        };
      };

      globalExtensions = with pkgs.nur.repos.rycee.firefox-addons; [
        karakeep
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

        "uBlock@raymondhill.net".default_area = "navbar";
        "addon@karakeep.app".default_area = "navbar";
      };
    };
  };
}
