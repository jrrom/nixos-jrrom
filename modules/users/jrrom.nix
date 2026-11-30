{ self, config, ... }:
{
  flake.nixosModules.jrrom = { config, ... }: {
    sops.secrets.jrrom-password.neededForUsers = true;
    sops.secrets.ssh-key = {
      owner = "jrrom";
      mode = "0400";
    };

    users.users.jrrom = {
      isNormalUser = true;
      hashedPasswordFile = config.sops.secrets.jrrom-password.path;
      extraGroups = [
        "wheel"
        "networkmanager"
        "floppy"
        "audio"
        "cdrom"
        "video"
        "usb"
        "users"
        "plugdev"
        "pipewire"
        "docker"
        "libvirt"
        "scanner"
        "lp"
      ];
    };

    nix.settings.trusted-users = [ "jrrom" ];

    home-manager.users.jrrom.imports = [ self.homeModules.jrrom ];
  };

  flake.homeModules.jrrom = { config, ... }: {
    programs.git = {
      enable = true;
      settings.user = {
        name = "jrrom";
        email = "77691121+jrrom@users.noreply.github.com";
      };
      ignores = [ "**/.claude/settings.local.json" ];
    };

    programs.gh = {
      enable = true;
      gitCredentialHelper.enable = true;
    };

    programs.jujutsu = {
      enable = true;
      settings.user = {
        name = "jrrom";
        email = "77691121+jrrom@users.noreply.github.com";
      };
    };

    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
      matchBlocks."*".identityFile = "/run/secrets/ssh-key";
    };

    programs.umbriel.settings.general.autostart = [
      "firefox"
      "strawberry"
      "keepassxc"
      "kDrive"
    ];

    programs.claude-code = {
      enable = true;
      configDir = "${config.xdg.configHome}/claude";
      mutableSettings = true; # Nix values win on rebuild
      skills = ../../ai;

      settings = {
        attribution = {
          commit = "";
          pr = "";
        };

        permissions = {
          ask = [
            # git
            "Bash(git commit)"
            "Bash(git commit *)"
            "Bash(git push)"
            "Bash(git push *)"
            "Bash(git tag *)"
            "Bash(git rebase *)"
            "Bash(git reset *)"

            # jujutsu
            "Bash(jj commit *)"
            "Bash(jj describe *)"
            "Bash(jj squash *)"
            "Bash(jj split *)"
            "Bash(jj abandon *)"
            "Bash(jj rebase *)"
            "Bash(jj bookmark *)"
            "Bash(jj git push)"
            "Bash(jj git push *)"
            "Bash(jj undo)"
            "Bash(jj op *)"

            # nixos-jrrom
            "Bash(os-commit)"
            "Bash(os-switch)"
            "Bash(os-remote)"
            "Bash(os-all)"
            "Bash(os-infra *)"
            "Bash(nh *)"
            "Bash(nixos-rebuild *)"

            # project memory
            "Edit(**/CLAUDE.md)"
            "Edit(**/CLAUDE.local.md)"
            "Edit(**/AGENTS.md)"
          ];

          # Never: secrets, keys, decrypting, force-pushing
          deny = [
            "Read(//run/secrets/**)"
            "Read(//persistence/var/lib/sops-nix/**)"
            "Read(~/.ssh/**)"
            "Read(**/key.txt)"
            "Bash(sops *)"
            "Bash(git push --force *)"
          ];

          disableBypassPermissionsMode = "disable"; # no "skip all permission prompts" mode
        };

        env = {
          DISABLE_AUTOUPDATER = "1"; # Nix decides the version
          CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1"; # no telemetry or error reporting
        };
      };

      context = ''
        - Never commit, push, tag, rebase or rewrite history (git or jj) unless I
          explicitly ask in this conversation. When work is ready, say so and let me do it.
        - Never add co-author lines, "Generated with" lines or any other attribution
          to commit messages, jj descriptions or pull requests. I, `jrrom` take full responsibility
          for what you generate.
        - Don't create or edit CLAUDE.md, CLAUDE.local.md or AGENTS.md files. If something
          is important enough to keep, suggest adding it to the README and ask first;
          skip small details.
        - We don't use CLAUDE.md. You always have to check the README (README.md or README.org)
          of a project.
        - Don't read or decrypt secrets: no `sops -d`, nothing in /run/secrets or secrets/.
      '';
    };
  };
}
