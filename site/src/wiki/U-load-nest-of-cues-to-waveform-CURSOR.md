---
title: "Load a nested sequence at the waveform cursor"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Load a nested sequence at the waveform cursor

Load a nested sequence at a child cue’s waveform position in QLab 4.

## 🚀 Quick start

**Selection** — Select a timed child inside a sequence Group in a cue list. Carts are excluded.

> [!WARNING]
> The calculation assumes the preceding cues lead into the selected child. Check waits and follow modes manually.

1. Place the cursor midway through a child Audio cue.
2. Run the QLab 4 library script.
3. Inspect the loaded position before playback.

**Expected result**

The parent sequence loads at the calculated offset for the selected child.

## How it works

The script stops the selected child and loads the enclosing sequence. It calculates the offset from the child’s pre-wait and elapsed fraction. For a Group that starts its first child and goes to the next cue, preceding auto-follows add durations and auto-continues add post-waits.

## 🧪 Examples and configuration

### Account for a preceding cue

Use a five-second first cue with auto-follow, a ten-second second cue and zero waits. Place the cursor halfway through the second cue. Check for a parent offset of about ten seconds.

## 🔗 Recall

Run the QLab 4 implementation directly. The suite does not include a Recall for this script.

## Troubleshooting

**The offset is unexpected.** Check parent mode, waits, continue settings and the last selected child. A manual break can invalidate the assumed sequence.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [U- load nest of cues to waveform CURSOR](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/U-%20load%20nest%20of%20cues%20to%20waveform%20CURSOR.applescript) | QLab 4 | `Cue/Inspector/Time & Loops/U- load nest of cues to waveform CURSOR.scpt` |

Credits · Unknown

</details>

## Related scripts

[QLab Time Loops Multi Toggle](/Qlab-Scripts/docs/QLab-Time-Loops-Multi-Toggle/) · [SPLIT selected Audio Cue at waveform cursor](/Qlab-Scripts/docs/SPLIT-selected-Audio-Cue-at-waveform-cursor/) · [Trim Audio Silence](/Qlab-Scripts/docs/Trim-Audio-Silence/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
