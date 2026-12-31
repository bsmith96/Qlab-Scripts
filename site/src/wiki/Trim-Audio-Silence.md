---
title: "Trim Audio Silence"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Trim Audio Silence

Trim cue boundaries using the first audio track, without playing the media.

## 🚀 Quick start

**Selection** — Selected Audio or Video cues with an audio track. Install FFmpeg on the Mac.

1. Duplicate a cue with a quiet lead-in.
2. Trigger **Trim Audio Silence**, review the media count and confirm analysis.
3. Compare start and end times.

**Expected result**

With the example below the start can move forward while the end stays unchanged. The file remains intact.

![Trimming silence from an audio cue](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/trim%20audio.gif)

## How it works

FFmpeg analyzes the media offline. Adaptive analysis estimates a threshold. Manual mode uses the configured thresholds and padding. Check quiet attacks and long tails by ear.

## 🧪 Examples and configuration

### Trim the start and keep the tail

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Trim Audio Silence**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set AUTO_THRESHOLD to false
set TRIM_START_ENABLED to true
set TRIM_END_ENABLED to false
set START_THRESHOLD_DB to -40
set START_PAD_MS to 100
```

The test keeps up to 100 ms before the detected sound. To test the tail on a second copy, enable `TRIM_END_ENABLED` and set `END_THRESHOLD_DB` to −45 and `END_PAD_MS` to 2000.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Trim Audio Silence](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Trim%20Audio%20Silence.applescript)

## Troubleshooting

**The start did not move.** Check whether the first audio track has leading silence below the threshold. Verify FFmpeg availability and the original trim range.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Trim Audio Silence](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/Trim%20Audio%20Silence.applescript) | QLab 4.7+ | `Cue/Inspector/Time & Loops/Trim Audio Silence.scpt` |
| [Trim Audio Silence](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/Trim%20Audio%20Silence.applescript) | QLab 5 | `Cue/Inspector/Time & Loops/Trim Audio Silence.scpt` |

Credits · Mic Pool (adapted by Antonio Nunes)

</details>

## Related scripts

[QLab Time Loops Multi Toggle](/Qlab-Scripts/docs/QLab-Time-Loops-Multi-Toggle/) · [SPLIT selected Audio Cue at waveform cursor](/Qlab-Scripts/docs/SPLIT-selected-Audio-Cue-at-waveform-cursor/) · [U load nest of cues to waveform CURSOR](/Qlab-Scripts/docs/U-load-nest-of-cues-to-waveform-CURSOR/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
