---
title: "QLab Time & Loops Multi Toggle"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 QLab Time & Loops Multi Toggle

Change loop, rate or pitch settings across multiple cues.

## 🚀 Quick start

**Selection** — Select cues that expose the requested property, such as two short Audio cues.

> [!WARNING]
> Check infinite loops, rate and pitch preservation independently. Have a stop action ready.

1. Use the two-play setup below.
2. Trigger **QLab Time & Loops Multi Toggle**.
3. Inspect both cues in Time & Loops.

**Expected result**

Both cues have infinite looping disabled and a play count of two.

## How it works

Absolute mode writes the requested value. Relative mode toggles infinite looping for the loop action. For rate it multiplies the current rate by 1.25 and rounds to two decimal places.

## 🧪 Examples and configuration

### Set a finite play count

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **QLab Time & Loops Multi Toggle**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set CUE_PROPERTY to "loop"
set RELATIVE_MODE to false
set LOOP_INFINITE to false
set PLAY_COUNT to 2
```

For a rate test, change `CUE_PROPERTY` to `"rate"`, keep relative mode off and set `RATE_VALUE` to `1.0`. Check pitch preservation separately before auditioning.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [QLab Time & Loops Multi Toggle](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript)

## Troubleshooting

**The loop state flips each time.** Verify that `RELATIVE_MODE` is explicitly false. Keep a stop action ready for loop tests.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [QLab Time & Loops Multi Toggle](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript) | QLab 4 | `Cue/Inspector/Time & Loops/QLab Time & Loops Multi Toggle.scpt` |
| [QLab Time & Loops Multi Toggle](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript) | QLab 5 | `Cue/Inspector/Time & Loops/QLab Time & Loops Multi Toggle.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[SPLIT selected Audio Cue at waveform cursor](/Qlab-Scripts/docs/SPLIT-selected-Audio-Cue-at-waveform-cursor/) · [Trim Audio Silence](/Qlab-Scripts/docs/Trim-Audio-Silence/) · [U load nest of cues to waveform CURSOR](/Qlab-Scripts/docs/U-load-nest-of-cues-to-waveform-CURSOR/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
