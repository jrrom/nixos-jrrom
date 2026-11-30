# Emacs on Nix

- `emacsWithPackages (epkgs: [ … ])` builds Emacs with packages; emacs-overlay adds
  `emacsWithPackagesFromUsePackage`, which installs every `use-package` with `:ensure t`
  (or `:ensure other-name`) from the config. `:ensure nil` blocks are built-ins.
- Package names resolve against ELPA, NonGNU, MELPA. Check:
  `nix eval --raw <pkgs>.emacsPackages.foo.version`.
- Packages are read-only in the store; `package-install` is useless. Change the config and rebuild.
- `override = final: prev: { … }` patches a package (e.g. extra `buildInputs`).
- Tree-sitter grammars: `epkgs.treesit-grammars.with-all-grammars`.
- Package sources: `nix-store -qR <emacs> | grep emacs-packages-deps` →
  `share/emacs/site-lisp/elpa/<pkg>-<version>/`.
- External programs (language servers, debuggers) come from system or project packages.
  Per project, `envrc` loads `.envrc` per buffer; `M-x envrc-reload` after it changes.
