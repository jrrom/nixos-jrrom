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
