{ pkgs, ... }:
{
  flake.nixosModules.packages = {
    environment.systemPackages =
    # --- Applications ---
       (with pkgs; [
      aseprite
      blender
      godot
      jetbrains.datagrip
      jetbrains.idea
      keepassxc
      libreoffice
      logisim-evolution
      qbittorrent
      simple-scan
      strawberry
      tenacity
      vlc
      zulip
    ])

    # --- Emacs ---
    ++ (with pkgs; [
      _7zz
      audiowaveform
      catdoc
      dtach
      epub-thumbnailer
      ffmpegthumbnailer
      file
      gnutar
      imagemagick
      inkscape
      mediainfo
      pandoc
      pdf2svg
      poppler
      poppler-utils
      ripgrep
      trash-cli
      unzip
      vips
      vipsdisp
    ])
    
    # --- Environment ---
    ++ (with pkgs; [
      # Misc
      devenv
      epstool
      hledger
      miller

      # C
      gcc
      clang
      clang-tools
      gdb
      gnumake
      
      # Documents
      plantuml-c4
      ghostscript
      graphviz
      texlab
      texliveFull
      typst
      tinymist

      # NixOS
      nixd
      nixfmt

      # JavaScript
      nodejs
      quickjs

      # Terraform
      opentofu
      tofu-ls

      # Related
      yaml-language-server
      vscode-langservers-extracted

      # Python
      python3
      basedpyright
    ])

    # --- Noctalia ---
    ++ (with pkgs; [
      gruvbox-plus-icons
      qt6Packages.qt6ct
    ])

    # --- Shell ---
    ++ (with pkgs; [
      bats
      busybox
      curl
      delta
      dust 
      exercism
      exiftool
      fd
      ffmpeg
      gh
      just
      jq
      man-pages
      man-pages-posix
      ncgopher
      oci-cli
      ouch
      procs
      timg
      tldr
      tree
      unrar
      unrtf
      unzip
      wget
      wl-clipboard
      xdg-ninja
      xh
      yad
      zoxide
    ])

    # --- Games ---
    ++ (with pkgs; [
      faugus-launcher
      (steam.override {
        extraPkgs = p: with p; [ libGLU ];
      }).run
    ]);

    # --- Fonts ---
    fonts.packages = with pkgs; [
      alegreya
      alegreya-sans
      fira-mono
      fira-sans
      libertinus
      maple-mono.truetype
      nerd-fonts.symbols-only
      noto-fonts
      source-sans
      source-serif
    ];
  };
}
