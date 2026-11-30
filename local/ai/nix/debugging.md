# Debugging evaluation errors

1. Re-run with `--show-trace` and read the trace from the bottom up for the first frame in
   the user's files.
2. `infinite recursion`: usually `config` used to decide `imports`, or an option referring
   to itself. Look for `config.` inside `imports` or `options`.
3. `attribute 'X' missing`: check spelling with `nix eval .#path --apply builtins.attrNames`.
4. `The option 'X' does not exist`: wrong module (NixOS vs home-manager), or the module isn't imported.
5. Hash mismatch on a fetcher: put `lib.fakeHash`, build, and copy the hash from the error.
6. For build failures: `nix log <drv>` shows the full log. `nix develop .#pkg` then
   `genericBuild` (or `runPhase buildPhase`) reproduces it interactively.
