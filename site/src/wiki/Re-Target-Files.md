---
title: "Re-Target Files"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Re-Target Files

Replace media or reconnect existing files without rebuilding the cue list.

## 🚀 Quick start

**Selection** — Audio or Video cues, or controllers that resolve to them, in a saved workspace.

> [!WARNING]
> Review duplicate filenames in the recursive folder search. REPLACE uses a replacement file. RELINK searches a folder. ALL_INSTANCES extends the scope to matching media type and full path. Audition the results before saving.

1. Work in a duplicate project.
2. Run **Re-Target Files** and choose **RELINK**.
3. Choose the folder with the original media and inspect the resulting file path.

**Expected result**

Matched cues point to the located files. Check each match when filenames repeat.

## How it works

RELINK searches existing files recursively. REPLACE copies the chosen media into the project’s audio or video folder. Identical files can be reused and conflicting names receive a numbered suffix.

## 🧪 Examples and configuration

### Restrict a relink to the selection

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Re-Target Files**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set RETARGET_MODE to "RELINK"
set RETARGET_SCOPE to "SELECTED"
```

Select one cue with a known original path and leave another unselected. Choose the search folder and confirm only the selected target changes. Restore `"ASK"` to choose the operation each time.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Re-Target Files](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Re-Target%20Files.applescript)

Preset settings

- `RETARGET_MODE` = `"ASK"`
- `RETARGET_SCOPE` = `"SELECTED"`

## Troubleshooting

**A cue points to the wrong recording.** Check duplicate filenames in subfolders. Retry with a narrower search folder in a clean copy.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Re-Target Files](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Re-Target%20Files.applescript) | QLab 4 | `Cue/Inspector/Basics/Re-Target Files.scpt` |
| [Re-Target Files](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Re-Target%20Files.applescript) | QLab 5 | `Cue/Inspector/Basics/Re-Target Files.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[QLab Multi Toggle](/Qlab-Scripts/docs/QLab-Multi-Toggle/) · [Reveal target audio file in finder](/Qlab-Scripts/docs/Reveal-target-audio-file-in-finder/) · [Set Color](/Qlab-Scripts/docs/Set-Color/) · [Skip Disarmed Cues](/Qlab-Scripts/docs/Skip-Disarmed-Cues/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
