---
title: "Recall Scripts"
type: guide
status: in-review
---

[Home](/Qlab-Scripts/docs/Home/) › [All guides](/Qlab-Scripts/docs/Contents/) › Recall Scripts

# 🔗 Recall Scripts

A **Recall** is a QLab Script Cue that stores a preset in your workspace. When you trigger it, it passes those settings to a script installed on the Mac. For example, **Add Cue - Fade In** and **Add Cue - Fade Out** both use **Add Cue**, with different levels and stop settings.

## 🚀 Quick start

**Selection** — Select the Recall to edit its settings. Select the target cue when you want to use the Recall.

1. Open a saved rehearsal copy in Edit Mode. [Install the scripts and import a Recall](/Qlab-Scripts/docs/Installation/#embedded-recalls-in-qlab) if needed.
2. Select **Add Cue - Fade Out** and open the **Script** tab in the Inspector. Find `set FADE_DURATION to 6`.
3. Assign a [keyboard trigger](/Qlab-Scripts/docs/Templates/#keyboard-shortcuts-and-triggers) to the Recall. Select an Audio cue with a valid file target.
4. Press the shortcut while the Audio cue is selected. Accept the suggested six seconds and inspect the new Fade.

**Expected result**

The new Fade targets the Audio cue. Its duration is six seconds, its master setting is −120 dB and **Stop target when done** is enabled. Check the Fade mode before playback. Creating the Fade does not start the audio.

![A Recall selected in QLab with its source visible in the Script tab](/Qlab-Scripts/wiki/Imagens/DEMO/07-script.png)

## How it works

The workspace keeps the embedded Recall and its trigger. The Mac supplies the installed script and AppleScript Utilities. When moving a show to another Mac, install the matching library there and test the shortcut in a rehearsal copy.

Find the available presets on each [script reference page](/Qlab-Scripts/docs/Scripts/). The **Recall presets** table links each name to its source. Compare it with the copy in your workspace if a shortcut behaves differently than expected.

## Customize a preset

### 🧪 Make a ten-second Fade Out

1. Duplicate **Add Cue - Fade Out** in the rehearsal workspace. Name the copy **Fade Out - 10 seconds** and give it a different shortcut.
2. Open the copy’s **Script** tab. Replace `set FADE_DURATION to 6` with the first line below. Find the commented `FADE_MODE` line and replace it with the second line to set an absolute destination.

```applescript
set FADE_DURATION to 10
set FADE_MODE to "absolute"
```

3. Keep the other assignments and the library call intact. Compile the copy and save the workspace.
4. Select the same Audio cue and trigger the new shortcut. Accept the suggested duration. Check for a ten-second absolute Fade to −120 dB with **Stop target when done** enabled.

The original Recall should still suggest six seconds. If you leave `FADE_MODE` commented out, the new Fade keeps the mode from the workspace template.

![Recall settings above the call to the installed script](/Qlab-Scripts/wiki/Imagens/Guia%20Recall/EN/02-recall-template.png)

### Choose a destination list

In a copy of **Add Cue - Start**, find the commented destination setting. Remove the leading `--` and use the exact name of an existing list.

```applescript
set TARGET_LIST_NAME to "Show"
set CREATE_LIST_IF_MISSING to false
set ADD_CUE_POPUP to false
```

Compile the copy and trigger it with a media cue selected in another list. The Start cue should appear in **Show** and target the selected media. A missing destination stops the operation. Use `set TARGET_LIST_NAME to ""` to force the current list. Commenting out the assignment allows a workspace default to take effect.

## Edit and Show Mode

Check the execution mode on the script’s reference page before assigning a live shortcut.

| Mode | What to expect |
|---|---|
| Edit Mode only | Use the Recall while programming. **Add Cue - Fade Out** is an example. |
| Edit or Show Mode | The Recall can run in either mode. Test its effect before using it during a performance. |
| Workspace policy | The Recall leaves the mode decision to the shared execution settings. |

To restrict a copy to Edit Mode, find `global SHOW_NOTIFICATIONS, EDIT_ONLY` and enable `set EDIT_ONLY to true` below it. An explicit execution policy can override this flag. Test the copy in both modes. [Show Mode](/Qlab-Scripts/docs/Show-Mode/) has a separate check so you can always switch back to editing.

## Audio matrix

Use [Set Level](/Qlab-Scripts/docs/Set-Level/) to change gain directly. Use [Add Cue](/Qlab-Scripts/docs/Add-Cue/) to create a Fade that changes gain during playback.

### 🧪 Lower the cue master by 2.5 dB

Mute the outputs for the test. In a copy of **Set level delta**, replace the existing settings with these values.

```applescript
set LEVEL_MATRIX_LIST to {{0, 0}}
set LEVEL_DB to -2.5
set RELATIVE_MODE to true
set LEVEL_POPUP to false
```

Compile the copy. Select an Audio cue with its master at −10 dB and trigger the copy once. The master should read −12.5 dB. Reset it to −10 dB before comparing the two modes.

| Setting | Effect | Result |
|---|---|---|
| `RELATIVE_MODE` set to `true` | Subtract 2.5 dB | −12.5 dB |
| `RELATIVE_MODE` set to `false` | Replace the level with −2.5 dB | −2.5 dB |

> [!WARNING]
> The absolute setting raises the master by 7.5 dB in this example. Check the result before unmuting.

`{{0, 0}}` addresses the master. To change the first two input levels together, use `{{1, 0}, {2, 0}}` on a cue with both inputs. Check the patch and matrix dimensions first. For a Fade, use `FADE_MODE` instead of `RELATIVE_MODE`.

## Protect your changes

Keep a copy of customized Recall code before replacing embedded presets. In QLab 5, review the differences in Manager before using **Update All**. **Protect** applies to the Recall path across workspaces. In QLab 4, compare the embedded code with the installed preset and reapply your changes manually.

## Troubleshooting

| Symptom | What to check |
|---|---|
| The shortcut creates a cue in the wrong place | Check the selected cue, destination name and destination popup. |
| A new setting has no effect | Check for a leading `--` or a later assignment to the same variable. Compile the correct copy and verify its shortcut. |
| The Recall works on another Mac | Check the installed QLab version, library and required helpers on this Mac. |
| The Recall stops working in Show Mode | Check the preset’s mode first. Rehearse any changes before using the shortcut live. |

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Update a show](/Qlab-Scripts/docs/Installation/#update-a-show) · [Recovery and troubleshooting](/Qlab-Scripts/docs/Recovery/)
