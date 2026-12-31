---
title: "Devamp Beat Grid"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Devamp Beat Grid

Create regularly spaced slice markers for a constant-tempo recording.

## 🚀 Quick start

**Selection** — One stopped, unloaded Audio or Video cue with rate 1, start time zero, no slices and no repeats.

> [!WARNING]
> Use a duplicate. The operation writes slice markers.

1. Duplicate the source cue.
2. Trigger **Devamp Beat Grid** in Edit Mode and choose **Manual**.
3. Enter the example values below.
4. Review the file and marker count before applying.

**Expected result**

For the example, consecutive interior cuts are two seconds apart. Each slice marker has a play count of one.

## How it works

The grid starts at a file-relative origin in milliseconds. The interval in seconds is the number of beats between cuts multiplied by 60 and divided by BPM. The analysis option uses Python 3 and FFmpeg to estimate a pulse.

## 🧪 Examples and configuration

### Place a cut every bar in 4/4

Use a 120 BPM recording longer than eight seconds. Enter **120** for BPM, **0** for the origin and **4** beats per cut. Inspect the cuts at 2, 4 and 6 seconds. If the first downbeat occurs 250 ms into the file, use **250** as the origin on a fresh copy.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Devamp Beat Grid](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Devamp%20Beat%20Grid.applescript)

## Troubleshooting

**Cuts drift from the music.** Check for half or double tempo. Identify the actual downbeat yourself. A fixed grid cannot follow tempo changes.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Devamp Beat Grid](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Devamp%20Beat%20Grid.applescript) | QLab 4.7+ | `Tools/Devamp Beat Grid.scpt` |
| [Devamp Beat Grid](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Devamp%20Beat%20Grid.applescript) | QLab 5 | `Tools/Devamp Beat Grid.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Marker Tools](/Qlab-Scripts/docs/Marker-Tools/) · [Loop Cue](/Qlab-Scripts/docs/Loop-Cue/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
