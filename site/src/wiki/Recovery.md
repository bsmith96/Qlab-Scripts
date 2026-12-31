---
title: "Recovery and troubleshooting"
type: guide
status: in-review
---

[Home](/Qlab-Scripts/docs/Home/) › [All guides](/Qlab-Scripts/docs/Contents/)

# 🛟 Recovery and troubleshooting

**Start with the last change.** If one preset stopped working, inspect the Script Cue in the workspace. If several shows fail on the same Mac, check the installed library.

## Troubleshooting

| Symptom | Check first |
|---|---|
| A shortcut does nothing | Check the [trigger](/Qlab-Scripts/docs/Templates/#keyboard-shortcuts-and-triggers), selection, front workspace and [execution mode](/Qlab-Scripts/docs/Recalls/#edit-and-show-mode). |
| A Recall cannot load a script | In **Overview**, check the installed version and [compilation results](/Qlab-Scripts/docs/Installation/#read-the-update-plan). Verify the action under `~/Library/Script Libraries/Qlab/V4/` or `V5/`. |
| A Script Cue is broken | Compile it in the Inspector. Check the reported error, permissions, dependencies and **Run in separate process**. |
| Review Recalls cannot find the workspace | Save the workspace, bring it to the front in Edit Mode and select the destination list. Run [Review Recalls](/Qlab-Scripts/docs/Installation/#embedded-recalls-in-qlab) again. |
| Import Files is missing | Enable **Show Import Files in Workspace** in Settings. |
| The wrong cue changes | Check the selection, target chain, list name and playhead position. |
| Another Mac behaves differently | Compare QLab versions, Utilities, installed actions, permissions, patches and media paths. Check for an older user library taking precedence over the system copy. |

### The Fade targets the wrong cue

In the [Quick Start](/Qlab-Scripts/docs/Quick-Start/), **DEMO** is the Audio cue and **Add Cue - Fade Out** is the shortcut you trigger. Select **DEMO** alone and press the shortcut once. Inspect the new Fade’s target before playback. If you selected a Start cue instead, [Add Cue](/Qlab-Scripts/docs/Add-Cue/) normally follows its target.

## Recover a workspace

- **A preset lost its settings.** Open the operation log in Manager. Follow the backup path and compare the saved source and Notes for that cue ID with your current Script Cue.
- **An import stopped halfway.** Check the last attempted cue and the cues already created. Rescan before retrying to avoid duplicates. If necessary, return to the saved rehearsal copy.

A workspace backup contains the last saved state. Keep separate copies of media and any unsaved changes.

## Restore the installed library

1. Quit QLab. In Manager, open **Settings → Restore Latest**.
2. If Manager refuses the restore, preserve your newer edits. Use the backup path in the report to compare individual files.
3. Reopen a rehearsal copy and test a familiar Recall.

Restore Latest applies to the last completed library transaction and requires the library to be unchanged since then. It leaves embedded Recalls and templates alone.

## Remove the library

> [!WARNING]
> **Uninstall All…** covers both QLab versions and their shared scripts.

Quit QLab, open **Settings → Uninstall All…** and review the preview before confirming. Manager preserves modified and unmanaged files. Keep the downloaded runtime if other scripts or backups still depend on it.

[Review an update](/Qlab-Scripts/docs/Installation/#update-a-show) · [Report a reproducible issue](/Qlab-Scripts/docs/Contributing/)
