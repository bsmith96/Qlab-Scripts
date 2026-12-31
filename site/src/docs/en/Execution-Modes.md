[Home](Home)  ›  [Guide index](Contents)

# 🚦 Edit and Show Mode

| `EXECUTION_POLICY` | Edit | Show |
|---|---|---|
| `"ALWAYS"` | Yes | Yes |
| `"EDIT_ONLY"` | Yes | No |
| `"SHOW_ONLY"` | No | Yes |
| `"INHERIT"` | Yes | Only when `EDIT_ONLY` is false |

An omitted policy inherits `EDIT_ONLY`, whose library fallback is false. Individual Recalls can set it to true. [Show Mode](Show-Mode) bypasses this gate to let you return to Edit Mode.

To restrict a custom Recall, declare `global EDIT_ONLY` and set `EDIT_ONLY` to `true` before dispatch. An explicit policy overrides that flag. Test both modes in a duplicate, including a blocked run that leaves the workspace untouched.

Manager import and replacement have their own checks. See [Import](Import).
