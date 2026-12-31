---
title: "Loop Cue"
type: script
category: SFX Variations
status: in-review
tags: [qlab, script, sfx-variations]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [SFX Variations](/Qlab-Scripts/docs/Scripts/#sfx-variations)

# 🎲 Loop Cue

Set a numbered cue to repeat a fixed number of times or loop indefinitely.

## 🚀 Quick start

**Selection** — A numbered cue that supports looping. The cue number identifies the target.

> [!WARNING]
> A repeating cue may keep playing. Prepare a Stop cue.

1. Prepare an Audio cue numbered **AMB006**.
2. Apply the finite settings below and run **Loop Cue**.
3. Inspect Time & Loops before playback.

**Expected result**

The target has a play count of three with infinite looping off. It does not start automatically.

## How it works

The target number takes precedence over selection. A forced infinite loop or a nonpositive play count enables continuous playback. Keep a Stop cue ready.

## 🧪 Examples and configuration

### Prepare three plays without starting playback

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Loop Cue**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set TARGET_CUE_NUMBER to "AMB006"
set AUTO_START to false
set FORCE_INFINITE_LOOP to false
set PLAY_COUNT to 3
```

Check the count first. For a single play, change the count to 1. Enable `AUTO_START` only when the target is safe to start.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [Loop Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Loop%20Cue.applescript)

## Troubleshooting

**The cue keeps looping.** Check both the force flag and the count. Stop an already running cue before retesting.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Loop Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/SFX%20Variations/Loop%20Cue.applescript) | QLab 4 | `SFX Variations/Loop Cue.scpt` |
| [Loop Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/SFX%20Variations/Loop%20Cue.applescript) | QLab 5 | `SFX Variations/Loop Cue.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Random Repeat Cue](/Qlab-Scripts/docs/Random-Repeat-Cue/) · [Shuffles child cues inside a Group](/Qlab-Scripts/docs/Shuffles-child-cues-inside-a-Group/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
