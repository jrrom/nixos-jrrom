# nixd (Nix language server)

*(snapshot: nixd 2.9.4, flake-parts 63bf28d, Lix 2.95.4, Linux x86_64, 2026-12-08)*

Upstream docs: `nixd/docs/configuration.md` in github.com/nix-community/nixd.

- Settings live under the `nixd` section of LSP `workspace/configuration`; the editor supplies
  them (Eglot: `completion.md` of `emacs`). nixd asks without a `scopeUri`.
- `nixpkgs.expr`: package/lib completion. `options.<any-name>.expr`: an option set. Unset,
  both come from `<nixpkgs>`.
- Value completion (`foo.|`) only works on variables named `pkgs` or `lib` (and inside
  `with pkgs;`), from `nixpkgs.expr`: `IdiomSet{Pkgs, Lib}` in `nixd/lib/Controller/AST.cpp`.
  `inputs.<name>.` or any other variable never completes, whatever the settings.
- nil (the other server) doesn't evaluate them either: "Real flake outputs from evaluation"
  is unchecked in its `docs/features.md` (nil 2026-07-23).
- Every option set is queried at once and the results merged; each item's detail shows the set
  name.
- The attr path for option completion restarts at each lambda (`nixd/lib/Controller/AST.cpp`),
  so in `x = { pkgs, ... }: { services.… }` the inner body completes as a top-level module.
- `expr` is evaluated relative to nixd's working directory (`rootPath(".")`), so `./.` is
  where the editor started the server.
- Errors don't show in the editor: grep the server's stderr for `eval expr:` and
  `option worker reported:`.

## Flake options for any project

- Unset `options` keep nixd's built-in `nixos` set (NixOS options from `<nixpkgs>`): it starts
  at launch (`LifeTime.cpp`), and configured sets are only added by name. Don't redefine `nixos`
  unless the project has its own NixOS configurations.
- NixOS/Home Manager sets taken from `nixosConfigurations` are empty in projects without them.
- Home Manager as a NixOS module (upstream `docs/configuration.md`, option B):
  `….nixosConfigurations.<name>.options.home-manager.users.type.getSubOptions [ ]`.
  Safe in any flake: `(….getSubOptions or (_: { })) [ ]`. Items show detail `home-manager | <type>`.
  *(snapshot: nixd 2.9.4, Linux x86_64, 2026-12-11)*
- flake-parts exposes options only with `debug = true;` in the `mkFlake` module
  (`modules/debug.nix`): `debug.options` (top level), `currentSystem.options` (`perSystem`,
  impure only). Generic expr: `(builtins.getFlake ("git+file://" + toString ./.)).debug.options or { }`.
- Without `debug`, the options are reachable only by re-running the flake's `outputs` with a
  wrapped `flake-parts` input whose `mkFlake` adds `debug = true`.
