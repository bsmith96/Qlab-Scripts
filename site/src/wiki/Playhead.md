---
title: "Playhead controls"
type: script
category: Control
status: in-review
tags: [qlab, script, control]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Control](/Qlab-Scripts/docs/Scripts/#control)

# 🎛️ Playhead controls

Move the QLab 5 playhead without sending GO.

## 🚀 Quick start

**Selection** — The active cue list. **Selected Cue** requires exactly one selected cue.

1. Open a rehearsal list with three entries.
2. Select the middle cue and trigger **Playhead - Selected Cue**.
3. Check the playhead before using GO.

**Expected result**

The playhead moves to the middle cue without starting it.

## How it works

Next and Previous move the playhead in the captured workspace. Selected Cue uses the selection and leaves the position unchanged when the selection count is not one.

## 🧪 Examples and configuration

### Move one cue in either direction

From the middle cue run **Playhead - Next** and verify the third cue. Run **Playhead - Previous** to return to the middle. Choose a Recall for the direction. No offset parameter is needed.

## 🔗 Recall presets

**Execution mode** — Edit or Show Mode.

| Recall | Action |
| --- | --- |
| [Playhead - Next](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Playhead%20-%20Next.applescript) | Move down one cue. |
| [Playhead - Previous](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Playhead%20-%20Previous.applescript) | Move up one cue. |
| [Playhead - Selected Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Playhead%20-%20Selected%20Cue.applescript) | Move to the single selected cue. |

## Troubleshooting

**The position did not change.** Check the front workspace and list boundaries. For Selected Cue, clear extra selections.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Next](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Control/Playhead/Next.applescript) | QLab 5 | `Control/Playhead/Next.scpt` |
| [Previous](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Control/Playhead/Previous.applescript) | QLab 5 | `Control/Playhead/Previous.scpt` |
| [Selected Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Control/Playhead/Selected%20Cue.applescript) | QLab 5 | `Control/Playhead/Selected Cue.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Navigate Cues](/Qlab-Scripts/docs/Navigate-Cues/) · [Jump to End](/Qlab-Scripts/docs/Jump-to-End/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
