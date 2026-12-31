---
title: "Undo Go"
type: script
category: View
status: in-review
tags: [qlab, script, view]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [View](/Qlab-Scripts/docs/Scripts/#view)

# 👁️ Undo Go

Stop the preceding GO sequence and cancel pending waits where possible.

## 🚀 Quick start

**Selection** — The current playback sequence. Use an isolated rehearsal list.

> [!WARNING]
> Stop and panic actions may interrupt running cues. This cannot reverse external actions already sent.

1. Create a short Audio cue with a five-second pre-wait.
2. Press GO and trigger **Undo Go** during the wait.
3. Watch the active cues and list position.

**Expected result**

The pending start should be canceled. Verify the previous armed sequence before pressing GO again.

![Using Undo Go after a playback action](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Undo%20Go.gif)

## How it works

The script searches backward for an armed sequence and evaluates waits, running targets and fades. It may stop or panic affected cues. External commands already sent cannot be recalled.

## 🧪 Examples and configuration

### Test a linked sequence

Use two harmless rehearsal cues with auto-continue and a delayed second action. Trigger GO once and undo during the delay. Check both active cues and the playback position. Keep external triggers disconnected.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [Undo Go](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Undo%20Go.applescript)

## Troubleshooting

**The original position remains.** Check whether an earlier armed sequence exists. Inspect active targets and waits before attempting another GO.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Undo Go](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Undo%20Go.applescript) | QLab 4 | `View/Undo Go.scpt` |
| [Undo Go](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Undo%20Go.applescript) | QLab 5 | `View/Undo Go.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Jump to End](/Qlab-Scripts/docs/Jump-to-End/) · [Navigate Cues](/Qlab-Scripts/docs/Navigate-Cues/) · [Show Mode](/Qlab-Scripts/docs/Show-Mode/) · [Switch List Cue](/Qlab-Scripts/docs/Switch-List-Cue/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
