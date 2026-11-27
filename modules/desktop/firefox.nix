{ inputs, config, lib, ... }:
let
  c = config.constants;
in  

{
  flake.homeModules.firefox = { config, pkgs, ... }: {
    programs.firefox = {
      enable = true;
      package = pkgs.firefox;
      languagePacks = c.firefox.pack;
      configPath = ".config/mozilla/firefox";

      nativeMessagingHosts = [ pkgs.tridactyl-native ];

      profiles.${config.home.username} = {
        isDefault = true;
        search = {
          order = c.firefox.search;
          default = c.firefox.default;
          force = true;
        };
        settings = {
          "browser.startup.homepage" = c.firefox.homepage;
          "browser.newtab.url" = "about:blank";
          "browser.newtabpage.enabled" = false;
          
          "widget.gtk.global-menu.wayland.enabled" = true;
          "widget.wayland.coordinates-scale.enabled" = true;
          "widget.wayland.native-data-session" = true;
        };
      };
      globalExtensions =  with pkgs.nur.repos.rycee.firefox-addons; [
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
