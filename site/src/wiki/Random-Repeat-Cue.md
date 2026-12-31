---
title: "Random Repeat Cue"
type: script
category: SFX Variations
status: in-review
tags: [qlab, script, sfx-variations]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [SFX Variations](/Qlab-Scripts/docs/Scripts/#sfx-variations)

# 🎲 Random Repeat Cue

Start and stop one numbered cue at randomized intervals.

## 🚀 Quick start

**Selection** — A dedicated test cue with a unique number. The current selection is ignored.

> [!WARNING]
> The supplied Recall does not limit repetitions. Do not run it unchanged on a live target.

1. Prepare a muted test cue numbered **AMB999**.
2. Configure the finite test below before triggering the Recall.
3. Have a way to stop both the script and the target before starting.

**Expected result**

The configured test requests two start and stop cycles. Watch the target state during each delay.

## How it works

A loop count of zero, the default, repeats indefinitely. Stopping the target alone may leave the repeat script running.

## 🧪 Examples and configuration

### Limit a rehearsal test to two cycles

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Random Repeat Cue**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

The original Recall declares only the target for this action. Add the extra `global` declaration shown here so the implementation can read the limits.

```applescript
global LOOP_COUNT, PLAY_DELAY_MIN_MS, PLAY_DELAY_MAX_MS, STOP_DELAY_MIN_MS, STOP_DELAY_MAX_MS
set TARGET_CUE_NUMBER to "AMB999"
set LOOP_COUNT to 2
set PLAY_DELAY_MIN_MS to 500
set PLAY_DELAY_MAX_MS to 1000
set STOP_DELAY_MIN_MS to 1000
set STOP_DELAY_MAX_MS to 1500
```

The first range sets the wait before starting. The second sets the wait before stopping. Keep each minimum at or below its maximum. Confirm the script finishes after two cycles before using a live output.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [Random Repeat Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Random%20Repeat%20Cue.applescript)

## Troubleshooting

**Playback restarts unexpectedly.** Stop the running script as well as the target. Verify the loop count reaches the installed implementation. Zero repeats indefinitely.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Random Repeat Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/SFX%20Variations/Random%20Repeat%20Cue.applescript) | QLab 4 | `SFX Variations/Random Repeat Cue.scpt` |
| [Random Repeat Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/SFX%20Variations/Random%20Repeat%20Cue.applescript) | QLab 5 | `SFX Variations/Random Repeat Cue.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Loop Cue](/Qlab-Scripts/docs/Loop-Cue/) · [Shuffles child cues inside a Group](/Qlab-Scripts/docs/Shuffles-child-cues-inside-a-Group/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
