---
title: "Shuffle cues inside a Group"
type: script
category: SFX Variations
status: in-review
tags: [qlab, script, sfx-variations]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [SFX Variations](/Qlab-Scripts/docs/Scripts/#sfx-variations)

# 🎲 Shuffle cues inside a Group

Reorder the children of a numbered Group and adjust their transitions.

## 🚀 Quick start

**Selection** — A Group identified by its cue number. Use a copy with at least three children.

> [!WARNING]
> This changes the sequence. Verify transitions before enabling automatic playback.

1. Number the test Group **FOLD001**.
2. Apply the settings below and run **Shuffles child cues inside a Group**.
3. Inspect the new order before playback.

**Expected result**

The script attempts a different order without starting the Group. Check the last child’s continue mode.

## How it works

The script can change post-waits and continue modes as well as order. It can try again if the shuffle repeats the previous order.

## 🧪 Examples and configuration

### Shuffle without starting the sequence

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Shuffles child cues inside a Group**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set GROUP_CUE_NUMBER to "FOLD001"
set SHUFFLE_ENABLED to true
set AUTO_START_GROUP to false
set AVOID_SAME_ORDER to true
```

Label the children A, B and C. Compare the order before and after. Review `OVERLAP_SECONDS` and the resulting timing before enabling automatic playback.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [Shuffles child cues inside a Group](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Shuffles%20child%20cues%20inside%20a%20Group.applescript)

## Troubleshooting

**The order appears unchanged.** Verify the Group number and the shuffle switch. A small set of children has few possible orders.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Shuffles child cues inside a Group](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/SFX%20Variations/Shuffles%20child%20cues%20inside%20a%20Group.applescript) | QLab 4 | `SFX Variations/Shuffles child cues inside a Group.scpt` |
| [Shuffles child cues inside a Group](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/SFX%20Variations/Shuffles%20child%20cues%20inside%20a%20Group.applescript) | QLab 5 | `SFX Variations/Shuffles child cues inside a Group.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Loop Cue](/Qlab-Scripts/docs/Loop-Cue/) · [Random Repeat Cue](/Qlab-Scripts/docs/Random-Repeat-Cue/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
