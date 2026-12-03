# Solved cases

## "Next char not unique" instead of a candidate list [eglot, consult, orderless, completion, clangd]

- **Symptom**: with Eglot + Consult, some prefixes print "Next char not unique" and no list.
- **Cause**: 0 matches (stale Eglot session cache; clangd without include paths), reported as
  "not unique" by Eglot's style, behind Consult's 0–1-match hand-off. See `completion.md`.
- **Fix**: `(eglot (styles orderless)) (eglot-capf (styles orderless))` in
  `completion-category-overrides`; `(setq eglot-cache-session-completions nil)`.
- **Found by**: batch Emacs + clangd on a copy of the file, advising `consult--read` and
  `completion--message` to log what the user sees.
- **Sources**: Corfu wiki "Configuring Corfu for Eglot"; `etc/EGLOT-NEWS` (Eglot 1.14).
- **Verified**: Emacs 31.1, clangd, 2026-11-30.

## TAB inserts `return` instead of completing [yasnippet, completion-preview, eglot, python]

- **Symptom**: `from r` + TAB in Python gives `from return ` instead of the completion list.
- **Cause**: `yas-minor-mode-map` TAB expands the `return` snippet (key `r`); a 1-char symbol is
  below `completion-preview-minimum-symbol-length`, so no preview takes TAB first.
- **Fix**: `(keymap-unset yas-minor-mode-map "TAB" t)`; snippets via `yasnippet-capf` on `C-c y`.
- **Found by**: batch `execute-kbd-macro` key by key, logging `(key-binding (kbd "TAB"))`;
  user's own report ("on `from `") left out the `r`.
- **Sources**: YASnippet manual, "Trigger key"; `snippets/python-mode/return` in yasnippet-snippets.
- **Verified**: Emacs 31.1, basedpyright 1.39.8, 2026-12-03.

## Language server connects but no errors are underlined [eglot, flymake, trusted-content, python]

- **Symptom**: basedpyright runs, completion works, but no Flymake diagnostics.
- **Cause**: Flymake skips backends in untrusted files; message "Disabling eglot-flymake-backend
  in X (untrusted content)", easy to miss in the echo area. See `completion.md`.
- **Fix**: `(put 'eglot-flymake-backend 'flymake-always-safe t)`.
- **Found by**: batch Eglot on a test file, printing `(flymake-diagnostics)` and the log.
- **Sources**: `flymake--run-backend` in `flymake.el`; `trusted-content` docstring in `files.el`.
- **Verified**: Emacs 31.1, basedpyright 1.39.8, 2026-12-03.
