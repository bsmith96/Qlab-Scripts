---
title: "Configuration precedence"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# ⚙️ Configuration precedence

For keys using a shared initializer, the first applicable value wins.

1. Explicit caller assignment, including `false`, `0` and `""`.
2. A typed `WORKSPACE_DEFAULTS` entry with the matching workspace ID.
3. The library fallback in [Applescript Utilities](/Qlab-Scripts/docs/Utilities/).

See [Create a Recall](/Qlab-Scripts/docs/Creating-a-Recall/) for a preset example.

## How Add Cue chooses a destination

In **Add Cue - Audio**, `--set TARGET_LIST_NAME to ""` is commented out. The Recall leaves the destination unset, so Utilities checks the workspace profile and falls back to `""` (the current list).

If the workspace sets `TARGET_LIST_NAME` to `"Show"`, the unchanged Recall uses **Show**. Uncomment `set TARGET_LIST_NAME to ""` to force the current list. Without a workspace override, both cases use the current list.

The optional developer profile has the form `{wsID, {{"LEVEL_POPUP", false}}}`. Supply the actual captured ID. An incompatible value can raise an error. There is no general Memo scan on each GO.

Keep configuration Notes distinct from script metadata and state such as the restoration fields used by [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/).
