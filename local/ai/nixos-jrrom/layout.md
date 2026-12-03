# Repo notes not in README

- In a module file, the outer `config` is flake-parts (has `constants`); the inner one is
  NixOS/home-manager.
- Desktop CLI tools and applications go in `modules/desktop/packages.nix` under the matching
  comment group.
- `local/ai/` holds the skills; `programs.claude-code.skills` (grep for it) links it into
  Claude's skills directory. New files must be git-tracked and need a rebuild and a new session.
- `local/<flake>` are jrrom's own flakes (git submodules, see `.gitmodules`), consumed as
  GitHub inputs in `flake.nix`. Each is listed in `myFlakes` in `modules/base/flake-parts.nix`
  with its update script, which `os-update`/`os-update-all` run. Those scripts commit and push
  to the flake's own repo: never run them yourself.
- What each flake's script stages and commits: `grep -n '"git"' local/*/update.py`. Which `os-*`
  commands run them: the `commands` set in `modules/base/flake-parts.nix`.
