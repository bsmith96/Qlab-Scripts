---
title: "First Script"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 🧰 Create a first script

Build a read-only selection counter in [your fork](/Qlab-Scripts/docs/Contributing/). Start with a copy of the QLab 5 **Jump to End** source in `Scripts/V5/View` and save your copy under `Scripts/V5/Tools/Count Selection.applescript`.

1. **Before running anything**, remove the playback body. Keep the current loader, version check, globals, `beginExecution(5, true, false)` guard and assignment of `QS_WORKSPACE`. Retain required handlers.
2. Update the [metadata and credits](/Qlab-Scripts/docs/Coding-Standards/). Declare only the dependencies used by this implementation. Replace the action with the following block.

```applescript
tell application id "com.figure53.QLab.5" to tell QS_WORKSPACE
    set selectionCount to count of (selected as list)
end tell
display notification (selectionCount as text) & " selected" with title "Count Selection"
```

3. Compile from **Manager → Local Folder**. Confirm the QLab 5 plan includes `Tools/Count Selection.scpt` in the plan and check the result with zero, one and several selected cues. Verify that the count matches the selection and that no cue starts or changes.
4. [Create a Recall](/Qlab-Scripts/docs/Creating-a-Recall/) calling `Tools:Count Selection.scpt`. Test with two workspaces. Document the QLab 5 implementation only until another major has its own tested version.

The block is an integration example. It requires the surrounding context and loader.
