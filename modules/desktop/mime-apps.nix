{
  flake.homeModules.desktop = { ... }: {
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "text/*" = "emacs.desktop";
        "application/x-shellscript" = "emacs.desktop";
        "application/pdf" = "sioyek.desktop";
        "application/epub+zip" = "sioyek.desktop";
        "image/*" = "org.libvips.vipsdisp.desktop";
        "video/*" = "mpv.desktop";
        "audio/*" = "mpv.desktop";
        "text/html" = "firefox.desktop";
        "x-scheme-handler/http" = "firefox.desktop";
        "x-scheme-handler/https" = "firefox.desktop";
        "x-scheme-handler/kdrive" = "kDrive.desktop";
        "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";
      };
    };
  };
}
