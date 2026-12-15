# Checking, secrets and commands

## Checking any change

```sh
nix eval .#nixosConfigurations --apply builtins.attrNames               # list hosts
nix eval .#nixosConfigurations.<host>.config.<option>                   # a single value
nix build --no-link .#nixosConfigurations.<host>.config.system.build.toplevel   # whole system
nix fmt                                                                 # the flake's formatter
nix eval .#debug.config.constants.<name>                                # a constant (flake-parts option)
```

Use `path:.` instead of `.` while new files are still untracked.

## Secrets (what you may do)

sops-nix; which file holds what is in README. You may *reference*
secrets: `sops.secrets.<name> = { owner = …; sopsFile = …; }` and
`config.sops.secrets.<name>.path`. Adding a new secret *value* is the user's job (`sops`
via the dev shell). Tell them the key name and file.

## Commands (for the user)

`nix develop` provides the `os-*` commands; their definitions are in
`modules/base/flake-parts.nix` (and `modules/infra/` for `os-infra`).
