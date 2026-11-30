# Config style

Check the running version with `emacs-version` before relying on version-specific lines.

- `;;; -*- lexical-binding: t; -*-` on the first line of every Elisp file.
- `use-package` per package: `:custom` for user options, `:hook`, `:bind`, `:mode`,
  `:preface` for helper functions the hooks use, `:init` (before load), `:config` (after load).
- `:hook`, `:bind`, `:mode`, `:commands` and `:defer t` make loading lazy; without them the
  package is required at startup.
- `:bind (:map foo-map …)` is applied when the package being configured loads. Put it in
  the block of the package that defines `foo-map`.
- `setopt` (not `setq`) for user options outside `use-package`; it runs the option's setter.
- `keymap-set` / `keymap-global-set` with `kbd`-style strings.
- Named functions in hooks, not lambdas.
- Built in (snapshot: Emacs 31.1, 2026-11): which-key, editorconfig, completion-preview, eglot, treesit,
  `treesit-enabled-modes` (switches modes to their `-ts-mode`), `visual-wrap-prefix-mode`.
