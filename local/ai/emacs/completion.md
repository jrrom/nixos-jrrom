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

## Who gets TAB

*(snapshot: Emacs 31.1, yasnippet 20250602.1342, yasnippet-capf 20250520.1105, Linux x86_64, 2026-12-03)*

- Minor-mode maps beat the major-mode and global maps for TAB. Check with
  `(key-binding (kbd "TAB"))` at the spot. The global `indent-for-tab-command` completes only
  with `tab-always-indent` `'complete` and only if the line was already indented.
- `completion-preview-active-mode-map` binds `C-i` (TAB) to `completion-preview-insert` while a
  preview shows. No preview below `completion-preview-minimum-symbol-length` chars of symbol.
- `yas-minor-mode-map` binds TAB to `yas-maybe-expand`: it expands whenever a snippet key is
  before point, so one-letter keys hijack TAB (Python's `return` snippet has key `r`).
  Remove it with `(keymap-unset yas-minor-mode-map "TAB" t)` (YASnippet manual, "Trigger key").
- `yasnippet-capf` called interactively runs `completion-at-point` with only itself, so it uses
  `completion-in-region-function` (Consult) like Eglot. It needs a symbol before point; on
  blank space it returns nil ("No completions"). There, use `yas-insert-snippet`
  (`C-c & C-s` in `yas-minor-mode-map`): it lists all snippets via `completing-read`.
  `yasnippet-capf-lookup-by` `'key` (default) matches keys; `'name` matches snippet names.

## Eglot diagnostics and hints

*(snapshot: Emacs 31.1 with bundled Eglot 1.24.31, Linux x86_64, 2026-12-03)*

- Flymake runs a backend only if `(trusted-content-p)` or the backend has the
  `flymake-always-safe` property (`flymake--run-backend`). Eglot doesn't set it, so in
  untrusted files diagnostics vanish with "Disabling eglot-flymake-backend in X (untrusted content)".
  Fix: `(put 'eglot-flymake-backend 'flymake-always-safe t)` or add dirs to `trusted-content`.
- `eglot-momentary-inlay-hints` shows hints while its key is held. Bind it to one
  auto-repeating key in `eglot-mode-map` (manual: `[f7]`); it turns `eglot-inlay-hints-mode` off.
- Eglot uses pull diagnostics (`textDocument/diagnostic`) when the server has `diagnosticProvider`.
- Eglot: `eglot-server-programs` maps modes to servers (`eglot-alternatives` for several);
  `eglot-ensure` on a mode hook starts it automatically; disable features with
  `eglot-ignored-server-capabilities` (e.g. `:inlayHintProvider`).

## Eglot workspace configuration

*(snapshot: Emacs 31.1 with bundled Eglot 1.24.31, Linux x86_64, 2026-12-08)*

- The server process starts with `default-directory` = `(project-root project)` (`eglot--connect`).
- `eglot-workspace-configuration` may be a function of the server, run with `default-directory`
  at the project root (or the file's directory when the server asks with a `scopeUri`).
  A function as `setq-default` value configures every project without `.dir-locals.el`.
- `.dir-locals.el` still wins: `eglot--workspace-configuration-plist` runs
  `hack-dir-local-variables-non-file-buffer` before reading the variable.
  Function values are not `safe-local-variable`; set them globally, not in dir-locals.
- Show what the server gets: `M-x eglot-show-workspace-configuration`.

## Eglot logs

- Eglot problems: `M-x eglot-events-buffer` (needs `eglot-events-buffer-config` `:size` > 0),
  `M-x eglot-stderr-buffer`, `M-x eglot-reconnect`.
