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
  `(require 'eglot)` then `(apply #'eglot (eglot--guess-contact))`. Without the `require`,
  `eglot--guess-contact` is void (it isn't autoloaded). Then wait with
  `(dotimes (_ 40) (accept-process-output nil 0.25))`.
- Reproduce what the user types with `(execute-kbd-macro (kbd "f r o m SPC r TAB"))`: it runs
  the real key bindings and `post-command-hook`. Log `(key-binding (kbd "TAB"))` after each
  key to see which minor-mode map wins.
- Idle timers never fire in batch. Fire one by hand:
  `(apply (timer--function tm) (timer--args tm))` (e.g. `completion-preview--timer`).
- Replace `completion-in-region-function` with a logger to see what a capf offers without a
  minibuffer; `completion-all-completions` returns a list whose last cdr is a number.
- Testing a config block that adds a package: `:ensure t` fails in batch if package.el doesn't
  know it ("Package ‘x’ is unavailable"); set `use-package-ensure-function` to `#'ignore`.
  Building the real Emacs with Nix avoids this.

*(snapshot for the lines above: Emacs 31.1, Linux x86_64, 2026-12-03)*
- `(byte-compile-file "x.el")` reports undefined functions and free variables. Lazily loaded
  packages give harmless "might not be defined at runtime" warnings.

*(snapshot for the lines below: Emacs 31.1 with bundled Eglot 1.24.31, Linux x86_64, 2026-12-08)*
- `eglot`'s arguments are `(MANAGED-MODES PROJECT CLASS CONTACT LANGUAGE-IDS)`, e.g.
  `(eglot '(nix-mode) (project-current) 'eglot-lsp-server '("nixd") '("nix"))`.
- A working completion may come from the server's defaults, not your settings: dump the
  `*EGLOT (…) stderr*` buffer and grep it for errors before calling a config verified.
- Editing a file buffer in batch creates an Emacs lock file (`.#name`, a dangling symlink);
  tools that copy the directory can choke on it.
- `--batch` implies `-q`, which also skips `default.el`; load it with `-l default`.
