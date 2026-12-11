# Emacs in this repo

General Emacs knowledge is in the `emacs` skill.

- `modules/desktop/emacs/emacs.nix` builds Emacs from `config.org` with
  `emacsWithPackagesFromUsePackage`. External programs go in `packages.nix`.
- `config.org` is a template: `{{config.constants.…}}` and `{{secrets.authinfo}}` are filled
  in by `render` in `emacs.nix`. New placeholders must be added to the attrset given to `render`.
- jrrom starts Eglot by hand (`M-x eglot`); don't add `eglot-ensure` hooks or suggest them.
  When testing Eglot problems, start it the same way, not through a hook.
- nixd gets its settings for every flake project from `jrrom/nixd-workspace-configuration`
  (grep it in `config.org`); method in `nixd.md` of the `nix` skill. It adds the two
  flake-parts option sets and a Home Manager set from `nixosConfigurations.<(system-name)>`;
  jrrom puts `debug = true;` in each flake-parts project and doesn't want the
  re-run-`outputs` workaround. jrrom prefers the simplest form (hostname over host search).
- An undefined package in `packages.nix` breaks the Emacs build test too; test Elisp changes
  with the installed Emacs (`emacs -Q --batch`, wrapper keeps packages on the load path) instead.
- The theme file is generated outside this repo (see the Theme section of `config.org` for
  where it's loaded from); don't manage it here.

Test a change without switching:

```sh
# Build a host's Emacs (path: so untracked files count); run from the repo root
nix build --no-link --print-out-paths --impure --expr '
  let c = (builtins.getFlake "path:'"$PWD"'").nixosConfigurations.<host>.config;
  in builtins.head (builtins.filter
       (p: builtins.match "emacs-with-packages.*" (p.name or "") != null)
       c.environment.systemPackages)'
# The tangled config: …/share/emacs/site-lisp/default.el
nix-store -qR <emacs-out> | grep emacs-default
```

Batch-load it as in `testing.md` of the `emacs` skill. Always use a throwaway `HOME` and
`XDG_CONFIG_HOME`; the real Emacs config directory must not be touched. Copy the theme in, or
`load-theme` fails:

```sh
mkdir -p "$XDG_CONFIG_HOME/emacs" && cp -r ~/.config/emacs/themes "$XDG_CONFIG_HOME/emacs/"
<emacs-out>/bin/emacs --batch -l default --eval '…'   # -l default: --batch skips default.el
```
