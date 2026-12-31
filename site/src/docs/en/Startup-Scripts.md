[Home](Home) · [Scripts](Scripts) · [Compatibility](Compatibility)

# Startup Scripts

QLab 4 and 5 · 1.0.2 · Utilities 1.15.1+

In the Recall, use TARGET_LIST_NAME for Memo destination (default Script Files). STARTUP_LIST_NAME remains a legacy alias. STARTUP_MODE CONFIG creates/reveals Startup Scripts|Config in exactly one matching list in Edit Mode; RUN reads its notes, or the startup cue notes if it does not exist.

Use one START:: Q Number or FILE:: path per line, -- to disable. The interval separates starts but does not wait for completion. Test in a copy before setting it as the workspace open cue.

## Configure a test list

Edit the existing assignments in the Recall.

```applescript
set STARTUP_MODE to "CONFIG"
set TARGET_LIST_NAME to "Script Files"
```

Open the Memo and enter a test cue number such as `START:: 101`. Verify cue 101 is safe to start. Change the mode back to `"RUN"` and confirm the cue starts once. Disable the line with `--` and repeat.
