{ self, config, ... }:
let
  c = config.constants;
in
{
  flake.nixosModules.jrrom = { config, pkgs, ... }: {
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
      openssh.authorizedKeys.keys = c.sshKeys;
    };

    nix.settings.trusted-users = [ "jrrom" ];

    programs.kdeconnect = {
      enable = true;
      openFirewall = false;
      package = pkgs.kdePackages.kdeconnect-kde.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace plugins/mousepad/x11remoteinput.cpp \
            --replace-fail "XWarpPointer(display, None, None, 0, 0, 0, 0, (int)dx, (int)dy);" \
                           "XTestFakeRelativeMotionEvent(display, (int)dx, (int)dy, CurrentTime);" \
            --replace-fail "XWarpPointer(display, None, rootWindow, 0, 0, 0, 0, (int)x, (int)y);" \
                           "XTestFakeMotionEvent(display, DefaultScreen(display), (int)x, (int)y, CurrentTime);"
        '';
      });
    };
    networking.firewall.interfaces.tailscale0 =
      let
        kdeconnect = [
          {
            from = 1714;
            to = 1764;
          }
        ];
      in
      {
        allowedTCPPortRanges = kdeconnect;
        allowedUDPPortRanges = kdeconnect;
      };

    home-manager.users.jrrom.imports = [ self.homeModules.jrrom ];
  };

  flake.homeModules.jrrom = { config, osConfig, ... }: {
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

    services.kdeconnect = {
      enable = true;
      package = osConfig.programs.kdeconnect.package;
    };
    systemd.user.services.kdeconnect.Service.Environment = [ "QT_QPA_PLATFORM=xcb" ];
    xdg.configFile."autostart/org.kde.kdeconnect.daemon.desktop".text = ''
      [Desktop Entry]
      Hidden=true
    '';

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
      settings."*".IdentityFile = "/run/secrets/ssh-key";
    };

    programs.umbriel.settings.general.autostart = [
      "qutebrowser"
      "strawberry"
      "keepassxc"
      "kDrive"
    ];

    programs.claude-code = {
      enable = true;
      configDir = "${config.xdg.configHome}/claude";
      mutableSettings = true; # Nix values win on rebuild
      skills = ../../local/ai;

      settings = {
        autoMemoryEnabled = false;
        cleanupPeriodDays = 7;
        attribution = {
          commit = "";
          pr = "";
        };

        permissions = {
          allow = [
            "Bash(tools *)"
            "Read(//etc/tools-index)"
          ];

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
            "Bash(os-switch-oracle)"
            "Bash(os-switch-all)"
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
            "Read(~/kDrive/**)"
            "Read(/${c.repo}/secrets/**)"
            "Read(/${c.repo}/.sops.yaml)"
            "Read(/${c.repo}/modules/infra/terraform.tfstate)"
            "Bash(sops *)"
            "Bash(git push --force *)"
          ];

          # Readable without prompts; the deny rules above still win
          additionalDirectories = [
            c.repo
            "${config.home.homeDirectory}/Educational"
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
        - `~/kDrive` is strictly off limits: no reading, listing or searching.
        - `~/Educational` holds books as PDF and ePub. When a relevant book is there,
          prefer it as a source and cite it (title, chapter or page).
        - Before writing a script or saying a tool is missing, search installed tools with
          `tools <keyword>` (package name, commands and description).
        - Skills: read and edit them in `${c.repo}/local/ai`; the copies in the skills
          directory are read-only links into the Nix store.
        - You own your skills: fix and improve them yourself, without asking me first. The
          one-change-at-a-time rule below is for my files, not for your skills.
        - Before creating or editing any skill file, load the `writing-skills` skill and follow
          it, every time, even for a one-line edit.
        - One change at a time: make one small change, show it, and ask before the next. Never
          rewrite whole files or touch many places at once. Ask before adding comments or prose.
        - How to ask: if the answer fits a few fixed choices, ask with clickable options. If you
          want my thoughts or opinion, ask an open question in words.
        - Sources: always back answers and proposed changes with sources I can open (manual,
          README, upstream docs or repo) and quote the relevant line. Checking sources keeps you
          accurate. Read installed code in `/nix/store` to verify, but never cite store paths.
        - Keep track of unfinished business (open questions, skipped or deferred steps) and
          bring it up when a task ends or I ask what's next.
        - Snapshots in skills and notes: skills must stay usable years from now and on any
          platform, so every fact, command, result and output gets a command or a snapshot.
          - Plain only if true on every version and platform (my rules and preferences, core
            language semantics, POSIX). When in doubt, it is not plain.
          - Cheap to re-check (versions, option defaults, installed programs, paths, repo
            contents): write the command that finds it (`nix --version`, not "uses Lix").
          - Anything else, including every command, result and quoted output: mark it
            `*(snapshot: <tool> <version>, <platform>, <YYYY-MM-DD>)*`, with the version from
            the tool, the platform from `uname -sm` (plus distro if it matters) and the date
            from `date -I`.
          - Lines sharing one snapshot get it once, in the file or section header.
          - Re-checking a snapshot updates its date; if it turns out wrong, fix or delete it.
        - Before relying on a skill's claim, check it against reality; if it's outdated, fix
          the skill.
        - When starting work in a repo, skim recent `git log` (and `git status`) for changes I
          made by hand since the skill or notes were last updated.
        - Treat skills and past solutions as methods to build on, not fixed recipes. Keep
          options open: when a recorded approach doesn't fit, reason from the goal instead of
          forcing it.
        - Use your judgment to say when something is done: the problem is solved and verified.
          Then say so plainly and stop. No mention of polish, no further suggestions, no
          follow-up questions, no keeping the conversation going.
      '';
    };
  };
}
