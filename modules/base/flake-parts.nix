{ inputs, config, ... }:
let
  c = config.constants;
in
{
  imports = [ inputs.home-manager.flakeModules.home-manager ];

  debug = true;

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
      sops-key = pkgs.writeShellApplication {
        name = "sops-key";
        runtimeInputs = [ pkgs.keepassxc ];
        text = ''
          keepassxc-cli show -s -a Password "${c.sops.keepassDb}" "${c.sops.keepassEntry}" \
            </dev/tty 2>/dev/tty
        '';
      };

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

      encrypted = ''
        for f in secrets/*.yaml; do
          sops filestatus "$f" | grep -q '"encrypted":true' || { echo "NOT ENCRYPTED: $f"; exit 1; }
        done
        state=modules/infra/terraform.tfstate
        if [ -f "$state" ] && ! grep -q '"encrypted_data"' "$state"; then
          echo "NOT ENCRYPTED: $state"; exit 1
        fi
      '';

      myFlakes = {
        "local/desktop-kdrive-flake" = "update.py";
      };

      steps = {
        update = ''
          ${lib.concatMapAttrsStringSep "\n" (dir: script: "./${dir}/${script}") myFlakes}
          nix flake update
        '';

        commit = ''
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

        here = "nh os switch .";
        oracle = "nh os switch . --hostname oracle --build-host root@oracle --target-host root@oracle";

        leaks = ''
          ${encrypted}
          ${gitleaks} git -v
        '';
      };

      commands = with steps; {
        leaks = [ leaks ];
        commit = [ commit ];

        switch = [
          commit
          here
        ];
        switch-oracle = [
          commit
          oracle
        ];
        switch-all = [
          commit
          here
          oracle
        ];

        update = [
          update
          commit
          here
        ];
        update-all = [
          update
          commit
          here
          oracle
        ];
      };
    in
    {
      formatter = pkgs.nixfmt-tree; # `nix fmt` formats every .nix file in the repo

      packages = lib.mapAttrs' (
        name: stepList:
        lib.nameValuePair "os-${name}" (
          pkgs.writeShellApplication {
            name = "os-${name}";
            runtimeInputs = [
              pkgs.nh
              pkgs.git
              pkgs.gitleaks
              pkgs.sops
              (pkgs.python3.withPackages (ps: [
                ps.requests
                ps.rich
              ]))
            ];
            text = ''
              trap 'echo >&2 "os-${name}: \"$BASH_COMMAND\" failed with status $?; the steps after it were skipped."' ERR
              cd "$(git rev-parse --show-toplevel)"
            ''
            + lib.concatLines stepList;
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
