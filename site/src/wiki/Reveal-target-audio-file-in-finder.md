---
title: "Reveal target audio file in finder"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Reveal target audio file in finder

Locate the file behind a cue in Finder.

## 🚀 Quick start

**Selection** — One file-backed cue, or a Fade, Start, Stop, GoTo, Target, Load or Devamp cue pointing directly to one.

> [!WARNING]
> The lookup follows one cue target. For a longer chain, select the media cue itself.

1. Select a file-backed Audio cue.
2. Run **Reveal target audio file in finder**.
3. Compare the highlighted file with the target in QLab.

**Expected result**

Finder reveals the referenced file if it exists and is accessible.

## How it works

The script uses the last selected cue. It checks the file directly and can follow one link to a supported media target. A live input may have no file.

## 🧪 Examples and configuration

### Find a file from a Start cue

Select a Start cue targeting an Audio cue. Run the same Recall and compare the Finder path with the one obtained from the Audio cue. No script settings are required.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Reveal target audio file in finder](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Reveal%20target%20audio%20file%20in%20finder.applescript)

## Troubleshooting

**Finder does not open.** Select the media cue directly, check its file target and mount the source volume.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Reveal target audio file in finder](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Reveal%20target%20audio%20file%20in%20finder.applescript) | QLab 4 | `Cue/Inspector/Basics/Reveal target audio file in finder.scpt` |
| [Reveal target audio file in finder](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Reveal%20target%20audio%20file%20in%20finder.applescript) | QLab 5 | `Cue/Inspector/Basics/Reveal target audio file in finder.scpt` |

Credits · Ben Smith (adapted & refactored by Antonio)

</details>

## Related scripts

[QLab Multi Toggle](/Qlab-Scripts/docs/QLab-Multi-Toggle/) · [Re-Target Files](/Qlab-Scripts/docs/Re-Target-Files/) · [Set Color](/Qlab-Scripts/docs/Set-Color/) · [Skip Disarmed Cues](/Qlab-Scripts/docs/Skip-Disarmed-Cues/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
