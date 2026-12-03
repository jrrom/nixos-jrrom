{ inputs, ... }:
{
  flake.nixosModules.desktop = { config, pkgs, ... }: {
    imports = [ inputs.kDrive.nixosModules.default ];

    # --- Programs with NixOS modules ---
    programs.kDrive.enable = true;
    programs.obs-studio.enable = true;
    programs.appimage = {
      enable = true;
      binfmt = true;
    };
    # virtualisation.libvirtd.enable = true;
    # programs.virt-manager.enable = true;
    virtualisation.docker.enable = true;
    # services.flatpak.enable = true;

    # --- Games ---
    # 32-bit Mesa/Vulkan drivers: Wine/Proton (faugus) and most Steam games need them
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };

    environment.etc."tools-index".source = pkgs.runCommand "tools-index" { } ''
      {
      ${pkgs.lib.concatMapStrings (
        p: with pkgs.lib; ''
          printf '%s (%s): %s\n' ${escapeShellArg (getName p)} "$(echo $(ls ${getBin p}/bin 2>/dev/null))" ${
            escapeShellArg (p.meta.description or "")
          }
        ''
      ) config.environment.systemPackages}
      } | sort -u > $out
    '';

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

      # --- Noctalia ---
      ++ (with pkgs; [
        gruvbox-plus-icons
        qt6Packages.qt6ct
      ])

      # --- Shell ---
      ++ (with pkgs; [
        ast-grep
        bats
        busybox
        curl
        deadnix
        delta
        dix
        dust
        exercism
        exiftool
        fd
        ffmpeg
        just
        jq
        man-pages
        man-pages-posix
        ncgopher
        oci-cli
        ouch
        procs
        ripgrep-all
        shellcheck
        statix
        timg
        tldr
        (writeShellScriptBin "tools" ''grep -i -- "$*" /etc/tools-index'')
        tree
        unrar
        unrtf
        unzip
        wget
        wl-clipboard
        xdg-ninja
        xh
        yad
        yq-go
        zoxide
      ])

      # --- Development ---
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

        # Nix
        nixd
        nixfmt

        # JavaScript
        nodejs
        quickjs

        # Terraform
        opentofu
        tofu-ls

        # Config formats
        yaml-language-server
        vscode-langservers-extracted

        # Scripting
        (python3.withPackages (
          ps: with ps; [
            beautifulsoup4
            requests
            numpy
            rich
          ]
        ))
        basedpyright
      ])

      # --- Emacs ---
      ++ (with pkgs; [
        _7zz
        (aspellWithDicts (d: [ d.en ]))
        audiowaveform
        catdoc
        claude-agent-acp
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

      # --- Games ---
      ++ (with pkgs; [
        faugus-launcher
        (steam.override {
          extraPkgs = p: with p; [ libGLU ];
        }).run
      ]);
  };

  flake.homeModules.desktop = { ... }: {
    programs.sioyek = {
      enable = true;
      config.startup_commands = [
        "toggle_visual_scroll"
        "toggle_dark_mode"
      ];
    };
  };
}
