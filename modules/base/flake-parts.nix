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

      # Format, stage everything (flakes ignore untracked files), offer to commit
      commit = ''
        nix fmt
        git add -A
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
