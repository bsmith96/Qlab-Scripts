---
title: "Split an Audio cue at the waveform cursor"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Split an Audio cue at the waveform cursor

Divide an Audio cue into two segments at the waveform cursor.

## 🚀 Quick start

**Selection** — Exactly one Audio cue. Keep QLab in front and enable Accessibility for the workflow.

> [!WARNING]
> Check timing, fades and downstream targets after splitting. Use a copy for the first test.

1. Duplicate a ten-second cue with a rate of 1 and start time of zero.
2. Place the waveform cursor at four seconds.
3. Run **SPLIT selected Audio Cue at waveform cursor**.

**Expected result**

The original ends at four seconds and the copy begins there. The outer limits still span ten seconds.

## How it works

The script calculates the boundary from the elapsed fraction of the cue and uses Copy and Paste to create the second segment. The clipboard can change.

## 🧪 Examples and configuration

### Split a trimmed region

Use a cue trimmed from two to eight seconds. Click halfway through the active region and run the Recall. Verify the join at five seconds and check fades, continue modes and downstream targets.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [SPLIT selected Audio Cue at waveform cursor](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript)

## Troubleshooting

**The split is rejected.** Keep the cursor more than one millisecond from either edge. Check Accessibility, foreground focus and selection count.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [SPLIT selected Audio Cue at waveform cursor](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript) | QLab 4 | `Cue/Inspector/Time & Loops/SPLIT selected Audio Cue at waveform cursor.scpt` |
| [SPLIT selected Audio Cue at waveform cursor](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript) | QLab 5 | `Cue/Inspector/Time & Loops/SPLIT selected Audio Cue at waveform cursor.scpt` |

Credits · Unknown

</details>

## Related scripts

[QLab Time Loops Multi Toggle](/Qlab-Scripts/docs/QLab-Time-Loops-Multi-Toggle/) · [Trim Audio Silence](/Qlab-Scripts/docs/Trim-Audio-Silence/) · [U load nest of cues to waveform CURSOR](/Qlab-Scripts/docs/U-load-nest-of-cues-to-waveform-CURSOR/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
