; extends

; Docstrings as comment.
((expression_statement (string) @string.documentation) (#set! "priority" 200))

; Allow `_` in front of constants and types.
((identifier) @type (#lua-match? @type "^_*[A-Z].*[a-z0-9]$"))
((identifier) @constant (#lua-match? @constant "^_*[A-Z][A-Z_0-9]*$"))

; PEP 810 `lazy` soft keyword: the parser doesn't know it yet and leaves it as
; an ERROR node right before the import, so only match it there.
(_
  (ERROR . (identifier) @keyword.import .)
  .
  [(import_statement) (import_from_statement)]
  (#eq? @keyword.import "lazy"))

; First statement of a block: the ERROR lands before the block instead.
(_
  (ERROR . (identifier) @keyword.import .)
  .
  (block . [(import_statement) (import_from_statement)])
  (#eq? @keyword.import "lazy"))
