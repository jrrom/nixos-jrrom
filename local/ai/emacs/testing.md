# Inspecting and testing

- Check the build (toolkit, pgtk, native-comp) with `system-configuration-features` /
  `system-configuration-options`; don't infer it from config settings.
- Find the source: `C-h f` / `C-h v` / `M-x find-library`, or in batch
  `(locate-library "foo")`. Built-in sources are `.el.gz` (use `zcat`/`zgrep`).
- Read the actual source of the installed version before relying on a function or option.
- Batch load: `emacs --batch --eval '(progn (setq debug-on-error t) (package-activate-all) (load "init.el"))'`.
  Without `package-activate-all`, package autoloads are missing and `(foo-mode)` looks void.
- Batch mode uses `~/.emacs.d`, or `$XDG_CONFIG_HOME/emacs` if that's missing, and writes
  state (recentf, …) on exit. Use a throwaway `HOME` *and* `XDG_CONFIG_HOME`.
- Some modes check `noninteractive` and never enable in batch; faces have no real heights there.
- `eglot-ensure` never starts a server in batch (it waits for a command); use
  `(apply #'eglot (eglot--guess-contact))`.
- `(byte-compile-file "x.el")` reports undefined functions and free variables. Lazily loaded
  packages give harmless "might not be defined at runtime" warnings.
