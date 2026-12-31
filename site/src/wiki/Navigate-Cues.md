---
title: "Navigate Cues"
type: script
category: View
status: in-review
tags: [qlab, script, view]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [View](/Qlab-Scripts/docs/Scripts/#view)

# 👁️ Navigate Cues

Find cues by type, state, color, output or shared target.

## 🚀 Quick start

**Selection** — Select a reference cue in the list to search. For shared targets, select a cue that points to the target.

> [!WARNING]
> For output searches check `USER_OUTPUT_COLUMN` and `USER_THRESH`. Selection changes can affect a linked playhead.

1. Select a reference cue, run **Navigate Audio Cue** and inspect the matching cue.
2. Try **Navigate Broken Cue** to find items that need attention.

**Expected result**

Navigation identifies a match without playing the cue. A linked playhead may follow the selection.

![Moving between cues with Navigate Cues](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Navigate%20Cue.gif)

## How it works

The dedicated Recalls choose a filter. In QLab 5, **Navigate Fade** follows one direct target from a controller or uses the selected media cue. The QLab 4 script has no dedicated Fade search.

## 🧪 Examples and configuration

### Find a previous cue with the same target

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Navigate**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set USER_CUE_MODE to "SHARED"
set NAVCUES_POPUP to false
set USER_DIRECTION to "previous"
```

Use **Navigate**. Create two Start cues that point to the same Audio cue. Select the later Start and run your copy. Verify the earlier match. For output searches check `USER_OUTPUT_COLUMN` and `USER_THRESH`. For media searches check `USER_INCLUDE_INDIRECT_MEDIA` if controllers should be included. In QLab 5, use **Navigate Fade** to inspect duration, mode, master level and stop behavior.

## 🔗 Recall presets

| Recall | Action | Execution mode | Preset settings |
| --- | --- | --- | --- |
| [Navigate Audio Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Audio%20Cue.applescript) | Find audio cues. | Edit Mode only | `USER_CUE_MODE="AUDIO"` |
| [Navigate Broken Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Broken%20Cue.applescript) | Find cues with errors. | Edit Mode only | `USER_CUE_MODE="BROKEN"` |
| [Navigate Color Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Color%20Cue.applescript) | Find cues by color. | Edit Mode only | `USER_CUE_MODE="COLOR"` |
| [Navigate Fade](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Fade.applescript) | Inspect related Fades in QLab 5. | Edit or Show Mode | `USER_CUE_MODE="FADE"`<br>`NAVCUES_POPUP=true`<br>`USER_PRESELECT_CUE=false` |
| [Navigate Loaded Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Loaded%20Cue.applescript) | Find loaded cues. | Edit Mode only | `USER_CUE_MODE="LOADED"` |
| [Navigate Output Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Output%20Cue.applescript) | Search by output and level threshold. | Edit Mode only | `USER_CUE_MODE="OUTPUT"` |
| [Navigate Paused Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Paused%20Cue.applescript) | Find paused cues. | Edit Mode only | `USER_CUE_MODE="PAUSED"` |
| [Navigate Running Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Running%20Cue.applescript) | Find running cues. | Edit Mode only | `USER_CUE_MODE="RUNNING"` |
| [Navigate Video Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Video%20Cue.applescript) | Find video cues. | Edit Mode only | `USER_CUE_MODE="VIDEO"` |
| [Navigate](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate.applescript) | Use the configured search mode. | Edit Mode only | No explicit overrides |

## Troubleshooting

**No result appears.** Check the selected reference and filter. A search for running or loaded cues requires a cue in that state.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Navigate Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Navigate%20Cues.applescript) | QLab 4 | `View/Navigate Cues.scpt` |
| [Navigate Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Navigate%20Cues.applescript) | QLab 5 | `View/Navigate Cues.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Jump to End](/Qlab-Scripts/docs/Jump-to-End/) · [Show Mode](/Qlab-Scripts/docs/Show-Mode/) · [Switch List Cue](/Qlab-Scripts/docs/Switch-List-Cue/) · [Undo Go](/Qlab-Scripts/docs/Undo-Go/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
