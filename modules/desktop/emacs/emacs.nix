{
  inputs,
  config,
  lib,
  ...
}:
let
  c = config.constants;

  # { a = { b = 1; }; } -> { "a.b" = 1; }
  flatten =
    set:
    lib.concatMapAttrs (
      n: v:
      if builtins.isAttrs v then
        lib.mapAttrs' (k: val: {
          name = "${n}.${k}";
          value = val;
        }) (flatten v)
      else
        { ${n} = v; }
    ) set;

  # Replace every {{a.b}} in `text` with the value from `vars`
  render =
    vars: text:
    let
      subs = lib.mapAttrsToList (name: value: {
        from = "{{${name}}}";
        to = toString value;
      }) (flatten vars);
    in
    builtins.replaceStrings (map (s: s.from) subs) (map (s: s.to) subs) text;
in
{
  flake.nixosModules.desktop = { config, pkgs, ... }: {
    nixpkgs.overlays = [ inputs.emacs-overlay.overlay ];
    sops.secrets.emacs-authinfo.owner = c.admin; # only the admin reads it

    environment.systemPackages = [
      (pkgs.emacsWithPackagesFromUsePackage {
        package = pkgs.emacs;
        config = pkgs.writeText "config.org" (
          render {
            config.constants = c;
            secrets.authinfo = config.sops.secrets.emacs-authinfo.path;
          } (builtins.readFile ./config.org)
        );
        defaultInitFile = true;
        alwaysTangle = true;

        override = final: prev: {
          emureader = prev.elpaDevelPackages.emureader.overrideAttrs (old: {
            nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.pkg-config ];
            buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.mupdf ];
            postInstall = (old.postInstall or "") + ''
              pushd $out/share/emacs/site-lisp/elpa/emureader-*
              make module
              popd
            '';
          });
        };

        extraEmacsPackages = epkgs: [
          (epkgs.treesit-grammars.with-all-grammars)
        ];
      })
    ];

    environment.sessionVariables = {
      EDITOR = "emacs";
      VISUAL = "emacs";
    };

    programs.nano.enable = false;
  };
}
