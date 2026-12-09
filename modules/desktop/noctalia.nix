{
  inputs,
  config,
  lib,
  ...
}:
let
  c = config.constants;
in
{
  flake.nixosModules.desktop = { pkgs, ... }: {
    imports = [
      inputs.noctalia.nixosModules.default
      inputs.noctalia-greeter.nixosModules.default
    ];

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      recommendedServices.enable = true; # NM, Bluetooth, UPower
    };

    services.displayManager.noctalia-greeter = {
      enable = true;
      passwordless-sync-users = [ c.admin ];
      settings = {
        cursor = {
          theme = c.cursor.name;
          size = c.cursor.size;
          path = pkgs.${c.cursor.pkg};
        };

        user.default = c.admin;
        appearance.scheme = c.theme.builtinSource;
        theme_mode = c.theme.mode;
      };
    };
  };

  flake.homeModules.desktop = { config, pkgs, ... }: {
    imports = [ inputs.noctalia.homeModules.default ];

    # --- Toolkit theming ---
    gtk = {
      gtk3.extraConfig.gtk-key-theme-name = "Emacs";
      enable = true;
      theme = null;
      gtk4.theme = null;
      iconTheme = {
        name = "Gruvbox-Plus-Dark";
        package = pkgs.gruvbox-plus-icons;
      };
    };
    home.packages = [ pkgs.adw-gtk3 ];

    dconf.settings."org/gnome/desktop/interface" = {
      gtk-theme = "adw-gtk3-dark";
      color-scheme = "prefer-dark";
      icon-theme = "Gruvbox-Plus-Dark";
    };

    # Noctalia must be able to write these
    xdg.configFile."gtk-3.0/gtk.css".enable = lib.mkForce false;
    xdg.configFile."gtk-4.0/gtk.css".enable = lib.mkForce false;

    qt = {
      enable = true;
      platformTheme.name = "qt6ct";
    };

    home.pointerCursor = {
      enable = true;
      name = c.cursor.name;
      package = pkgs.${c.cursor.pkg};
      size = c.cursor.size;
      gtk.enable = true;
    };

    # --- Shell ---

    programs.noctalia.enable = true;
    programs.noctalia.settings = {
      shell.launch_apps_as_systemd_services = true;
      shell.greeter_sync.auto_sync = config.home.username == c.admin;
      shell.font_family = c.font.sans;
      shell.panel.control_center_placement = "floating";

      shell.screenshot = {
        save_to_file = true;
        directory = "${config.home.homeDirectory}/Screenshots";
        format = "png";
        copy_to_clipboard = true;
        freeze_screen = true;
        confirm_region = true;
        remember_last_region = true;
        region_modifier = "none";
        show_region_hint = true;
        show_region_dimensions = true;
        show_cursor = false;
        annotate = true;
        skip_annotate_on_copy_save = false;
        close_on_copy = true;
        close_on_save = true;
        copy_on_close = false;
      };

      theme = {
        mode = c.theme.mode;
        shell_mode = "follow";
        source = "builtin";
        builtin = c.theme.builtinSource;
        sync_color_scheme = true;

        templates = {
          enable_builtin_templates = true;
          enable_community_templates = true;
          builtin_ids = [
            "umbriel"
            "gtk3"
            "gtk4"
            "qt"
            "emacs"
          ];
          community_ids = [
            "bat"
            "glow"
            "fzf"
            "gruvbox-plus-icons"
            "pywalfox"
          ];
        };
      };

      wallpaper = {
        enabled = true;
        fill_mode = "crop";
        directory = "${./wallpapers}";
        transition = [ "fade" ];
        automation = {
          enabled = true;
          interval_seconds = 1800;
          order = "random";
        };
      };

      widget.clock.vertical_format = "{:%H}\n{:%M}";

      bar = {
        order = [ "default" ];

        default = {
          position = "left";
          enabled = true;
          auto_hide = false;
          auto_hide_delay_ms = 0;
          smart_auto_hide = false;
          reserve_space = true;
          layer = "top";

          thickness = 34;
          background_opacity = 0.00;
          compositor_blur = false;
          border = "surface_container";
          border_width = 0;
          shadow = true;
          contact_shadow = true;
          panel_overlap = 1;
          radius = 12;
          radius_top_left = 12;
          radius_top_right = 12;
          radius_bottom_left = 12;
          radius_bottom_right = 12;
          concave_edge_corners = false;
          margin_ends = 12;
          margin_edge = 0;
          margin_opposite_edge = 0;
          padding = 14;
          widget_spacing = 0;
          hover_highlight = true;
          show_tooltip = true;
          scale = 1.0;
          font_scale = 1.0;
          font_weight = 500;
          font_family = c.font.sans;

          capsule_group = [
            {
              enabled = true;
              accordion = true;
              id = "top";
              members = [
                "clock"
                "control-center"
                "notifications"
                "media"
              ];
              border = "secondary";
              fill = "surface_container";
              border_width = 1.0;
              widget_spacing = 6;
              opacity = 1.0;
            }
            {
              enabled = true;
              accordion = true;
              id = "bottom";
              members = [
                "workspaces"
                "tray"
                "screenshot"
                "network"
                "clipboard"
                "volume"
                "brightness"
                "battery"
              ];
              border = "secondary";
              fill = "surface_container";
              border_width = 1.0;
              widget_spacing = 6;
              opacity = 1.0;
            }
          ];

          capsule = true;
          capsule_fill = "surface_container";
          capsule_thickness = 0.77;
          capsule_radius = 8.0;
          capsule_opacity = 1.0;

          start = [ "group:top" ];
          center = [ ];
          end = [ "group:bottom" ];
        };
      };
    };
  };
}
