---
title: "Creating a Recall"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 🔗 Create a Recall

For a first contribution, make a **Set level -3** preset.

1. Copy `Scripts/Recall Script/Set level -2.5.applescript` in your fork. Name the copy `Set level -3.applescript`. Give it a new `SCRIPT_ID` such as `qlab.recall.set-level-minus-3`. Keep the loader and version check.
2. Replace the existing settings for the master matrix position, delta and relative mode.

```applescript
set LEVEL_MATRIX_LIST to {{0, 0}}
set LEVEL_DB to -3
set RELATIVE_MODE to true
```

3. Keep `utils's runRecall("Cue:Inspector:Audio Level:Set Level.scpt")`. For another implementation, use its installed path with colon separators. Update the description, dependency and supported majors.
4. Install from your local folder with Recalls enabled. [Import](/Qlab-Scripts/docs/Installation/#embedded-recalls-in-qlab) the new source. A −10 dB master should become −13 dB after one run. Confirm a second run gives −16 dB.

Choose a unique basename to avoid import collisions. Include a row on the relevant [script reference page](/Qlab-Scripts/docs/Scripts/) and a test result in the [pull request](/Qlab-Scripts/docs/Contributing/).

## Execution policy

| `EXECUTION_POLICY` | Edit | Show |
|---|---|---|
| `"ALWAYS"` | Yes | Yes |
| `"EDIT_ONLY"` | Yes | No |
| `"SHOW_ONLY"` | No | Yes |
| `"INHERIT"` | Yes | Only when `EDIT_ONLY` is false |

An omitted policy inherits `EDIT_ONLY`, whose library fallback is false. Individual Recalls can set it to true. [Show Mode](/Qlab-Scripts/docs/Show-Mode/) bypasses this gate to let you return to Edit Mode.

To restrict a custom Recall, declare `global EDIT_ONLY` and set `EDIT_ONLY` to `true` before dispatch. An explicit policy overrides that flag. Test both modes in a duplicate, including a blocked run that leaves the workspace untouched.
