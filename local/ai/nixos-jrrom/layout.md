# Repo notes not in README

- In a module file, the outer `config` is flake-parts (has `constants`); the inner one is
  NixOS/home-manager.
- Desktop CLI tools and applications go in `modules/desktop/packages.nix` under the matching
  comment group.
- `local/ai/` holds the skills; `programs.claude-code.skills` (grep for it) links it into
  Claude's skills directory. New files must be git-tracked and need a rebuild and a new session.
