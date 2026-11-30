# Faces and fonts

- Face specs from themes are merged in order. The `user` theme (`custom-set-faces`) is applied
  last, so it overrides the theme only for the attributes it sets and survives `load-theme`.
- `set-face-attribute` changes the face directly. A theme reload resets it.
- `:height` as an integer is absolute (1/10 pt); as a float it's relative to the underlying face.
  Relative heights follow `text-scale-adjust`, and absolute ones don't.
- `face-remap-add-relative` is buffer-local and also affects faces that `:inherit` the remapped
  face. `variable-pitch-mode` remaps `default` to `variable-pitch`.
- Relative heights multiply: a face that gets `fixed-pitch` twice (own `:inherit` plus a remap)
  is scaled twice.
- `(face-attribute FACE :family nil t)` resolves through inheritance.
- Fonts of the same point size can look different sizes because their x-heights differ. Scale
  by the ratio of x-heights.
