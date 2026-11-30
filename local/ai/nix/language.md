# Writing Nix

- Format with `nixfmt` (RFC style). In flakes with `formatter` set, use `nix fmt`.
- `lib.mkDefault` / `lib.mkForce` adjust priority; `lib.mkIf cond {…}` for conditional config.
  Use `lib.mkMerge` to combine several. Don't wrap whole modules in `if`.
- Overlays: `final: prev: { foo = prev.foo.overrideAttrs (old: { … }); }`. Use `prev` for the
  thing you override, `final` for everything else.
- `overrideAttrs` changes the derivation (src, patches, buildInputs). `override` changes the
  function arguments (`pkgs.foo.override { withX = true; }`).
- Pinning a different revision: add a flake input with `inputs.X.inputs.nixpkgs.follows = "nixpkgs"`
  so there's only one nixpkgs.
- Updating: `nix flake update` (all) or `nix flake update <input>` (one). Both rewrite `flake.lock`.
