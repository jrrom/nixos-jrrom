{ inputs, config, ... }:
let
  c = config.constants;
in
{
  imports = [ inputs.home-manager.flakeModules.home-manager ];

  systems = [
    "x86_64-linux"
    "aarch64-linux"
  ];

  perSystem =
    {
      pkgs,
      self',
      lib,
      ...
    }:
    let
      # sops runs this with no terminal, so it uses /dev/tty for the password prompt
      sops-key = pkgs.writeShellApplication {
        name = "sops-key";
        runtimeInputs = [ pkgs.keepassxc ];
        text = ''
          keepassxc-cli show -s -a Password "${c.sops.keepassDb}" "${c.sops.keepassEntry}" \
            </dev/tty 2>/dev/tty
        '';
      };

      # gitleaks' built-in rules, minus files that are encrypted on purpose
      # (gitleaks can't tell ciphertext from a secret; `encrypted` checks those instead)
      gitleaksConfig = pkgs.writeText "gitleaks.toml" ''
        [extend]
        useDefault = true

        [[allowlists]]
        description = "Encrypted files, checked by os-leaks instead"
        paths = [
          "^secrets/.*\\.yaml$",
          "^modules/infra/terraform\\.tfstate$",
        ]
      '';
      gitleaks = "gitleaks --config ${gitleaksConfig} --redact --no-banner";

      # Files that must stay encrypted really are
      encrypted = ''
        for f in secrets/*.yaml; do
          sops filestatus "$f" | grep -q '"encrypted":true' || { echo "NOT ENCRYPTED: $f"; exit 1; }
        done
        state=modules/infra/terraform.tfstate
        if [ -f "$state" ] && ! grep -q '"encrypted_data"' "$state"; then
          echo "NOT ENCRYPTED: $state"; exit 1
        fi
      '';

      # Format, stage everything (flakes ignore untracked files), check for leaks, offer to commit
      commit = ''
        cd "$(git rev-parse --show-toplevel)"
        nix fmt
        git add -A
        ${encrypted}
        ${gitleaks} git --pre-commit --staged
        if ! git diff --cached --quiet; then
          git status --short
          read -rp "Commit message (empty to skip): " msg
          if [ -n "$msg" ]; then git commit -m "$msg"; fi
        fi
      '';

      local = "nh os switch .";
      remote = "nh os switch . --hostname oracle --build-host root@oracle --target-host root@oracle";

      # --- Commands: each becomes `os-<name>` ---
      commands = {
        commit = commit;
        switch = commit + local;
        remote = commit + remote;
        all = commit + local + " && " + remote;

        # Whole git history + encrypted files
        leaks = ''
          cd "$(git rev-parse --show-toplevel)"
          ${encrypted}
          ${gitleaks} git -v
        '';
      };
    in
    {
      formatter = pkgs.nixfmt-tree; # `nix fmt` formats every .nix file in the repo

      packages = lib.mapAttrs' (
        name: text:
        lib.nameValuePair "os-${name}" (
          pkgs.writeShellApplication {
            name = "os-${name}";
            runtimeInputs = [
              pkgs.nh
              pkgs.git
              pkgs.gitleaks
              pkgs.sops
            ];
            inherit text;
          }
        )
      ) commands;

      devShells.default = pkgs.mkShellNoCC {
        packages = [
          pkgs.sops
          pkgs.age
          sops-key
        ]
        ++ lib.attrValues self'.packages;
        SOPS_AGE_KEY_CMD = "sops-key";
      };
    };
}
