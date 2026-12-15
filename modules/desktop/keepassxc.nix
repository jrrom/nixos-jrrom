{
  flake.homeModules.desktop = {
    programs.keepassxc = {
      enable = true;
      settings = {
        General.ConfigVersion = 2;
        GUI = {
          ApplicationTheme = "dark";
          ShowTrayIcon = true;
          MinimizeToTray = true;
          MinimizeOnClose = true;
        };
        Browser = {
          Enabled = true;
          UpdateBinaryPath = false;
        };
      };
    };
  };
}
