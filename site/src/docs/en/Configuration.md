[Home](Home)  ›  [Guide index](Contents)

# ⚙️ Configuration precedence

For keys using a shared initializer, the first applicable value wins.

1. Explicit caller assignment, including `false`, `0` and `""`.
2. A typed `WORKSPACE_DEFAULTS` entry with the matching workspace ID.
3. The library fallback in [Default values](Defaults).

Add Cue inherits `TARGET_LIST_NAME` from the workspace. The default `""` keeps the current list. Switch List Cue 1 through 7 explicitly set `""` to use the index.

The optional developer profile has the form `{wsID, {{"LEVEL_POPUP", false}}}`. Supply the actual captured ID. An incompatible value can raise an error. A user-facing editor is [planned](Roadmap). There is no general Memo scan on each GO.

Keep configuration Notes distinct from script metadata and state such as the restoration fields used by [Move to Cut List](Move-to-Cut-List).
