---
name: nixos-jrrom
description: How the AI works with jrrom in the nixos-jrrom repo - rules, checking and testing changes, secrets, the Emacs config, and the map of all skills. Use for any work in that repo.
---

# nixos-jrrom

## Division

Read [README.org](/home/jrrom/nixos-jrrom/README.org) first, before answering anything, even a
one-line question. Before working in a submodule (`local/<flake>`), read its own README too.

| README.org                                      | This skill                                  |
|-------------------------------------------------|---------------------------------------------|
| What the repo is, its layout and conventions    | How the AI works with jrrom here (rules)    |
| Where a change goes, file shape, constants      | Checking and testing changes                |
| Adding modules, users and hosts; oddities       | Secrets: what the AI may do; skills map     |

Never repeat README here. If a convention is missing from README, propose adding it there.

## Hard rules

- **Secrets**: never read, print or decrypt anything in `secrets/`, `/run/secrets`,
  `modules/infra/terraform.tfstate` or `.sops.yaml` keys. No `sops`, no `sops -d`.
- **No git writes**: don't commit, stage, push or rewrite history. Never run the dev shell's
  `os-*` commands that commit or deploy (defined in `modules/base/flake-parts.nix`; read them
  to see which). Tell the user the change is ready and which command to run.
- Don't `nh os switch`/`nixos-rebuild` yourself. Building (not activating) is fine.
- Don't run `sudo`, `nix-collect-garbage`, `nix store gc`/`delete` or `nix profile remove`
  without asking. Use `nix build --no-link` unless a `./result` link is wanted.
- You may use `direnv` (including `direnv allow`) and the repo's Nix environment
  (`nix develop`, `nix shell`, `nix run`) for your work. Tell the user when `flake.lock` changes.
- You own `local/ai/` (your skills): fix and improve them yourself as you go, without asking.
  Follow `writing-skills`. Tell jrrom what you changed.
- **Goal before cause**: the outcome jrrom asks for is the problem; other symptoms they mention
  are context. If unsure which is which, ask before investigating or editing.
- When asked "did you fix it?", answer yes or no first, then what was actually verified.

## Skills map

| Skill            | Owns                                                    |
|------------------|---------------------------------------------------------|
| `nixos-jrrom`    | How you work with jrrom in this repo (README owns conventions) |
| `nix`            | Nix language, nixpkgs, flakes, direnv                   |
| `emacs`          | Emacs, Elisp, Emacs on Nix                              |
| `writing-skills` | How skills are written, split and improved              |

## Topics

| File         | Holds                                                       |
|--------------|-------------------------------------------------------------|
| `layout.md`  | Repo facts missing from README, `local/ai/`                 |
| `emacs.md`   | `emacs.nix`, `config.org` templating, testing Emacs changes |
| `checks.md`  | eval/build/fmt, secrets, the `os-*` commands                |
