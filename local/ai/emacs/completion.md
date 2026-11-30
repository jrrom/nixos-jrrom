# Completion and Eglot

Lines marked *(snapshot)* describe package internals verified on Emacs 31.1 with its bundled
Eglot and Consult 2026-10, on 2026-11-30. Re-check them on other versions.

- In buffers, `completion-at-point` asks each function in `completion-at-point-functions` in turn.
  A `t` entry in the buffer-local list means "then run the global ones". A capf with
  `:exclusive 'no` lets the next capf run when it has no match.
- `completion-in-region-function` is the UI. `consult-completion-in-region` falls back to the
  default UI, with `completion-auto-help` off, when there are 0 or 1 matches. *(snapshot)*
- Completion styles: `completion-category-overrides` beats `completion-category-defaults`,
  which beats `completion-styles`. Eglot puts `eglot-capf` → `eglot--dumb-flex` in the defaults.
  Override the `eglot` and `eglot-capf` categories to change it.
- `eglot--dumb-flex` reports 0 matches as "not unique" (`eglot--dumb-tryc` returns the input
  unchanged), so Emacs says "Next char not unique" instead of "No match". *(snapshot)*
- Eglot caches a complete candidate list per completion session (start position);
  `eglot-cache-session-completions` nil turns it off. `cape-wrap-buster` doesn't bypass it,
  and only refreshes when buffer text changes during completion, which doesn't happen with Consult.
  *(snapshot)*
- Eglot's annotation shows the item's `detail`, or its kind name when there's no detail.
- `cape-capf-super` merges capfs; `cape-interactive` / an interactive capf (e.g. `yasnippet-capf`)
  completes from one source on its own key.
- `completion-preview-mode` shows the first candidate inline, using the same capfs.
- Eglot: `eglot-server-programs` maps modes to servers (`eglot-alternatives` for several);
  `eglot-ensure` on a mode hook starts it automatically; disable features with
  `eglot-ignored-server-capabilities` (e.g. `:inlayHintProvider`).
- Eglot problems: `M-x eglot-events-buffer` (needs `eglot-events-buffer-config` `:size` > 0),
  `M-x eglot-stderr-buffer`, `M-x eglot-reconnect`.
