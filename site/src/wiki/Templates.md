---
title: "Templates"
type: guide
status: in-review
---

[Home](/Qlab-Scripts/docs/Home/) › [All guides](/Qlab-Scripts/docs/Contents/)

# 📄 Workspace templates

Starting a new show? Choose a template for your version of QLab. For a show already in progress, [review its embedded Recalls](/Qlab-Scripts/docs/Installation/#embedded-recalls-in-qlab) instead. Installing a template leaves existing workspaces unchanged.

## Choose a starting point

| QLab | Default template | Free template |
|---|---|---|
| 4 | `Default v4` | `Default v4_Free` |
| 5 | `Default v5` | `Default v5_Free` |

For the [Quick Start](/Qlab-Scripts/docs/Quick-Start/), choose **Default v4** or **Default v5**. Both include **Add Cue - Fade Out**. The supplied **Free** templates omit this preset.

## Set up a rehearsal copy

1. [Install the matching package](/Qlab-Scripts/docs/Installation/) and create a new workspace from the template.
2. Save it under a new name. Keep outputs muted while checking patches, media targets, available cue types and workspace-open actions.
3. Find **Add Cue - Fade Out** and check its trigger before assigning another one. Test [routing templates](/Qlab-Scripts/docs/Apply-Cue-Template/) separately.

![Cue lists and Recall Script Cues in a QLab template](/Qlab-Scripts/wiki/Imagens/Guia%20Recall/EN/01-cue-lists.png)

<details>
<summary>Where Manager finds and installs templates</summary>

Manager looks in `Templates` beside `Scripts`. It checks files at the top level for the selected QLab version, so a local folder may include additional workspaces. Review the plan before applying it.

The destination is `~/Library/Application Support/QLab/Templates/`. QLab 4 files retain `.qlab4`. Valid QLab 5 workspaces are installed as `.qlab5template` files. Manager preserves existing QLab 4 templates and updates QLab 5 copies only when it can verify that the managed copy is unchanged.

</details>

## Keyboard shortcuts and triggers

![Add Cue - Fade Out with Control + Option + F assigned in Triggers](/Qlab-Scripts/wiki/Imagens/DEMO/06-hotkey.png)

1. Select **Add Cue - Fade Out**. Open **Triggers** in the Inspector. If a hotkey is already assigned, note it. Otherwise, enable **Hotkey Trigger** and record an unused combination.
2. Select a test Audio cue such as **DEMO**. In Edit Mode, press the shortcut once and accept six seconds. Check that exactly one Fade appears and targets **DEMO**.
3. Save the workspace. If you use multiple lists, repeat the test on another Audio cue and verify its target. Check the playhead separately if it follows the selection.

If a shortcut switches cue lists, choose another combination in **Triggers**. In the DEMO workspace, F6 also selected the sixth list. We used **Control + Option + F** instead.

Avoid assigning the native GO key to a Recall that sends GO unless you have explicitly removed the competing action. For MIDI, OSC or a Start cue, test the same Script Cue in isolation before adding another trigger.

Keep an operator sheet with the combination, cue name, intended selection and [mode](/Qlab-Scripts/docs/Recalls/#edit-and-show-mode). Shortcuts belong to the workspace. Installing the library alone does not bind them.

[Check the Fade settings](/Qlab-Scripts/docs/Quick-Start/) · [Troubleshoot a shortcut](/Qlab-Scripts/docs/Recovery/#troubleshooting)
