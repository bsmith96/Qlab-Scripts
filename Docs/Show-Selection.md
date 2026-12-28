# Show Selection 1.3.0

Run **Install / Update** in the repository Manager with the full repository selected. Utilities 1.21.0 and the native ShowCuePicker helper belong in the shared script library. Refresh the Show Selection Recall in the workspace if using a copied script.

## Modes

The supplied Recall uses AUTO. Change `RUN_MODE_DEFAULT` to `"PROMPT"` for the menu. A selects cue lists (AUTO or MANUAL). B selects characters and cast (AUTO, MANUAL or ADD).

In ADD, `SHOW_CUE_INPUT_MODE` accepts PROMPT, LIST or MANUAL. The AppKit list opens on the Mac. For text entry through Remote choose Enter Manually. Supply comma-separated cue numbers in mapping order. Numbers containing commas cannot be represented in this format.

Click to toggle and drag to apply the first row's new state to a range. Search retains previous choices. Order numbers indicate selection order. Clear starts over. Repeat Last assigns the last media cue to the next control too. Review each pair before saving. If Cast has no characters, create one when prompted. The character is saved separately and remains if you cancel the subsequent cast entry.

## Performance schedule

| Input | Eligibility in AUTO |
|---|---|
| `{sexta}` | All Friday |
| `{friday,20:00}` | Friday from 20:00 until midnight |
| `{friday-sunday,14:00-18:00}` | Each listed day from 14:00 up to but excluding 18:00 |
| `{saturday,22:00-02:00}` | Saturday evening through Sunday before 02:00 |
| `{14:00-18:00}` | Daily afternoon window |

Use the value alone in the dialog. A blank cast schedule leaves the actor available in MANUAL only. AUTO runs at the moment of invocation. It chooses the latest eligible start and rejects ties. It does not schedule a background change at the end of a window.

## Local dialog focus (Utilities 1.22.0)

Utilities defaults to `false` for dialog focus. Show Selection opts in explicitly.

After beginExecution has supplied the workspace context, call `modeUtils's initDialogFocus(true)` in an action that needs keyboard focus. Omit it for passive behavior. A Recall may declare `global FOCUS_DIALOGS` and set it to true or false. A matching workspace default is also supported.

For a single prompt, pass `uiFocus:true` or `uiFocus:false` in the options for showDialog, askInput, chooseItems or showAlert. A per-dialog choice takes priority over the Recall, workspace and action default. False skips explicit activation. macOS may still focus a standard panel. The separate AppKit cue picker manages its own window.
