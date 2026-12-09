# Flakes, CLI and direnv

## Flakes and git

- Flakes only see files tracked by git. An untracked file is invisible ("path does not exist").
- A `path:` ref (`nix build path:.#foo`) includes untracked files, but copies the whole
  directory into the store.
- `builtins.getFlake (toString ./.)` fetches as `path:`: it copies untracked files too and fails
  on dangling symlinks such as Emacs lock files (`.#foo`). Use `"git+file://" + toString ./.`
  in git repos. *(snapshot: Lix 2.95.4, Linux x86_64, 2026-12-08)*
- `nix build` creates a `./result` symlink; `--no-link --print-out-paths` doesn't.

## Finding things

| Want                              | Command                                                   |
|-----------------------------------|-----------------------------------------------------------|
| Does nixpkgs have X? Version?     | `nix eval --raw nixpkgs#X.version`                        |
| Search by keyword                 | `nix search nixpkgs X` (slow first time)                  |
| Where is an option/attr defined   | `nix eval .#…` or `nix repl` → `:lf .` then tab-complete  |
| What a package's binaries are     | `ls $(nix build --no-link --print-out-paths nixpkgs#X)/bin` |
| Run a tool once                   | `nix run nixpkgs#X -- args` or `nix shell nixpkgs#X -c cmd` |
| Why is X in the closure           | `nix why-depends .#a nixpkgs#X`                           |
| Flake outputs                     | `nix flake show` (add `--all-systems` if needed)          |

Use the project's pinned nixpkgs when it matters (`nix eval .#…`, or
`--inputs-from .` for `nix shell nixpkgs#X --inputs-from .`), not the registry's.

## Per-project environments

The usual setup is a flake with a `devShells.default` plus a one-line `.envrc`:

```nix
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      forAllSystems = f: nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ]
        (system: f nixpkgs.legacyPackages.${system});
    in {
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {   # mkShell if a C compiler is needed
          packages = with pkgs; [ just ];
          # env vars go straight in here: FOO = "bar";
        };
      });
    };
}
```

```sh
# .envrc
use flake
```

- A new or changed `.envrc` needs `direnv allow` before it loads.
- `use flake .#other` selects another devShell; `use flake path/to/dir` uses another flake.
- For Python, prefer `python3.withPackages (ps: [ … ])` inside `packages` over pip. If pip is
  unavoidable, use a venv inside the shell (`shellHook`), and add `.venv` to `.gitignore`.
- If the project uses devenv (`devenv.nix`, `devenv.yaml`), follow it.
- Add `.direnv/` and `result*` to `.gitignore`.
