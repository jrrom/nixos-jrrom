{ self, config, ... }:
let
  c = config.constants;

  XDG_CACHE_HOME = "$HOME/.cache";
  XDG_CONFIG_HOME = "$HOME/.config";
  XDG_DATA_HOME = "$HOME/.local/share";
  XDG_STATE_HOME = "$HOME/.local/state";
in
{
  flake.nixosModules.desktop = { pkgs, ... }: {
    # Every home-manager user on a desktop host gets homeModules.desktop
    home-manager.sharedModules = [ self.homeModules.desktop ];

    programs.nh = {
      enable = true;
      flake = c.repo;
    };

    programs.dconf.enable = true;

    # --- Keys & keyring ---
    programs.gnupg.agent = {
      enable = true;
      pinentryPackage = pkgs.pinentry-gnome3;
    };
    services.gnome.gnome-keyring.enable = true;
    programs.seahorse.enable = true; # optional GUI
    # Unlock the keyring at login (noctalia-greeter runs on greetd)
    security.pam.services.greetd.enableGnomeKeyring = true;

    # --- Session variables; XDG base dirs keep $HOME clean ---
    environment.sessionVariables = {
      inherit
        XDG_CACHE_HOME
        XDG_CONFIG_HOME
        XDG_DATA_HOME
        XDG_STATE_HOME
        ;
      XDG_DATA_DIRS = [
        "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      ];
      QT_QPA_PLATFORM = "wayland;xcb";

      ANDROID_USER_HOME = "${XDG_DATA_HOME}/android";
      ANDROID_AVD_HOME = "${XDG_DATA_HOME}/android/avd";
      HISTFILE = "${XDG_STATE_HOME}/bash_history";
      PYTHON_HISTORY = "${XDG_STATE_HOME}/python_history";

      _JAVA_AWT_WM_NONREPARENTING = "1";
      GRADLE_USER_HOME = "${XDG_DATA_HOME}/gradle";

      DOTNET_CLI_HOME = "${XDG_DATA_HOME}/dotnet";
      NPM_CONFIG_INIT_MODULE = "${XDG_CONFIG_HOME}/npm/config/npm-init.js";
      NPM_CONFIG_CACHE = "${XDG_CACHE_HOME}/npm";
      NPM_CONFIG_TMP = "$XDG_RUNTIME_DIR/npm";

      AIDER_CONFIG_FILE = "${XDG_CONFIG_HOME}/aider/config.yml";
      AIDER_DARK_MODE = "true";
      JULIA_DEPOT_PATH = "${XDG_DATA_HOME}/julia:";
      NODE_REPL_HISTORY = "${XDG_STATE_HOME}/node_repl_history";
      CLAUDE_CONFIG_DIR = "${XDG_CONFIG_HOME}/claude";
    };

    environment.shellAliases.wget = "wget --hsts-file=${XDG_DATA_HOME}/wget-hsts";
  };
}
