[Home](Home)  ›  [Scripts](Scripts)

# 🎬 Re-Target Files

Updates audio and video cue targets to use a new file path.

`QLab 4` `QLab 5` · `v2.1.0` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Audio or video file targets |
| ▶️ Entry | [Re-Target Files](Recalls) · Edit only |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## Replacement files

REPLACE copies the chosen media into the saved project’s audio or video folder before relinking. Identical content at the destination is reused. Different content gets a numbered filename such as `Voice (2).wav`. RELINK searches existing files.

## 🚀 Quick start

1. Work on a saved duplicate. Identify a replacement folder with distinct filenames.
2. Run the Recall, choose the replacement location and inspect each new path in the Inspector.

> ⚠️ Review duplicate filenames in the recursive folder search. REPLACE uses a replacement file. RELINK searches a folder. ALL_INSTANCES extends the scope to matching media type and full path. Audition the results before saving.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Re-Target Files](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Re-Target%20Files.applescript) | Edit only | RETARGET_MODE = ASK, RETARGET_SCOPE = SELECTED |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Re-Target%20Files.applescript) | 2.1.0 | false | Automation (QLab) | Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3 |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Re-Target%20Files.applescript) | 2.1.0 | false | Automation (QLab) | Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3 |

Author credits · Antonio Nunes

Installed file · `Cue/Inspector/Basics/Re-Target Files.scpt`

</details>

## 🔗 Related

[QLab Multi Toggle](QLab-Multi-Toggle) · [Reveal target audio file in finder](Reveal-target-audio-file-in-finder) · [Set Color](Set-Color) · [Skip Disarmed Cues](Skip-Disarmed-Cues)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
