---
title: "Coding Standards"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 📐 Coding standards

## File layout

1. Preserve credits and the source URL. Preserve the existing `SCRIPT_ID` when updating a Recall. Give a new preset its own ID. Declare `SCRIPT_VERSION`, `SCRIPT_DESCRIPTION`, `SEPARATE_PROCESS`, `SCRIPT_AUTHOR`, `URL`, `QLAB_COMPATIBILITY`, `REQUIRES_PERMISSIONS` and `DEPENDENCIES`.
2. Declare caller-facing globals together. Use `UPPER_SNAKE_CASE` for configuration, `camelCase` for local values and handlers, and descriptive English filenames.
3. Reuse the Utilities loader from a current script for that major. Check the minimum version, capture context, initialize relevant keys, validate inputs, then mutate.
4. Keep helpers below the main flow. Explain unusual QLab behavior in comments. Document units and accepted values.

## Preserve caller intent

```applescript
global LEVEL_POPUP
try
    get LEVEL_POPUP
on error
    set LEVEL_POPUP to false
end try
```

This illustrates the missing-value check. For shared settings use the existing initializer so workspace defaults still apply.

## Operational rules

- Bind operations to the captured workspace and stable cue IDs. Recheck after dialogs or delays.
- Validate the entire selection and dependencies before destructive edits. Keep prior values when restoration is part of the operation.
- Handle cancellation separately from failures. Report the operation, affected cue and actionable cause. Avoid empty error handlers around writes.
- Use relative library paths. Preserve unrelated user Notes, trigger settings and original author comments.
- Keep changes scoped to supported majors. Run the [test checklist](/Qlab-Scripts/docs/Testing/) and update [documentation](/Qlab-Scripts/docs/Documentation/).
