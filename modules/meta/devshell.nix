{ config, ... }:
let
  c = config.constants;
in {
  perSystem = { pkgs, self', lib, ... }:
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
    in {
      devShells.default = pkgs.mkShellNoCC {
        packages = [ pkgs.sops pkgs.age sops-key ] ++ lib.attrValues self'.packages;
        SOPS_AGE_KEY_CMD = "sops-key";
      };
    };
}
