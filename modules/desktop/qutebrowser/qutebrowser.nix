{ inputs, config, ... }:
let
  c = config.constants;
in
{
  flake.homeModules.desktop =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      programs.qutebrowser = {
        enable = true;
        extraConfig = builtins.readFile ./gruvbox.py;
        loadAutoconfig = false;

        searchEngines = {
          # Default
          DEFAULT = "https://duckduckgo.com/?q={}";

          # Nix
          np = "https://search.nixos.org/packages?channel=unstable&query={}";
          no = "https://search.nixos.org/options?channel=unstable&query={}";
          hm = "https://home-manager-options.extranix.com/?query={}";
          ng = "https://noogle.dev/q?term={}";
          nw = "https://wiki.nixos.org/w/index.php?search={}";

          # General
          gh = "https://github.com/search?q={}&type=repositories";
          w = "https://en.wikipedia.org/wiki/Special:Search?search={}";
        };

        quickmarks = builtins.mapAttrs (name: value: "http://oracle:${toString value}") c.selfhosted.ports;

        keyBindings.normal = {
          # linkding
          ",b" =
            "open -t http://oracle:${toString c.selfhosted.ports.linkding}/bookmarks/new?auto_close&url={url}";

          # mpv
          ",m" = "spawn mpv {url}";
          ",M" = "hint links spawn mpv {hint-url}";
        };

        settings = {
          # Sessions
          auto_save.session = false;
          session.lazy_restore = false;

          # Privacy / annoyances
          content.blocking.method = "both"; # adblock + hosts lists
          content.autoplay = false;
          content.cookies.accept = "no-3rdparty";
          content.notifications.enabled = false;
          content.geolocation = false;

          # Appearance
          colors.webpage.preferred_color_scheme = "dark";
          fonts.default_size = "12pt";
          zoom.default = "100%";

          # Tabs
          tabs.show = "multiple";
          tabs.last_close = "close";
          tabs.background = true; # middle-click opens tabs in background

          # Downloads
          downloads.location.directory = "~/Downloads";
          downloads.location.prompt = true;
          downloads.remove_finished = 5000;

          # Misc
          content.pdfjs = true; # view PDFs in the browser
          completion.height = "30%";
          confirm_quit = [ "downloads" ];
          url.start_pages = [ "http://oracle:${toString c.selfhosted.ports.gatus}" ];
          url.default_page = "about:blank";
          editor.command = [
            "emacs"
            "+{line}:{column}"
            "{file}"
          ];
        };
      };
    };
}
