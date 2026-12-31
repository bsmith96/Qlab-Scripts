[Home](Home)  ›  [Scripts](Scripts)

# 🎬 Level Normalize

Measures loudness and adjusts selected audio cues to a reference LUFS level.

`QLab 4.7+` `QLab 5` · `v2024.8.0` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Audio cues with measurable media |
| ▶️ Entry | [Level normalization](Recalls) · Edit only |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## Analysis files

The cue keeps its original file target. When audio requires decoding, enable `AUTO_CONVERT_AUDIO` to retain a WAV in the project audio folder for analysis. The measured gain is applied to the original cue. The measurement line in Notes uses `LUFS:: -20,0 / Adjust:: -4,0`. Decimal formatting follows the Mac locale.

## 🚀 Quick start

1. Choose a reference in `REFERENCE_LEVEL` and select one cue with known loudness.
2. Inspect the LUFS and adjustment in Notes, then verify the master level before playback.

> ⚠️ The script calls `/usr/local/bin/r128x-cli`. Manager currently copies the tool inside the library. Check availability separately. Preserve existing Notes before measuring.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Level normalization](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Level%20normalization.applescript) | Edit only | `LEVEL_MATRIX_LIST={{1, 0}, {2, 0}}` |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `REFERENCE_LEVEL` | `-24` | Loudness target in LUFS |
| `LEVEL_MATRIX_LIST` | `{{0, 0}}` | Matrix positions. {{0, 0}} addresses the master |
| `AUTO_CONVERT_AUDIO` | `true` | Permit conversion of unsupported media |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4.7+](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Level%20Normalize/Level%20Normalize.applescript) | 2024.8.0 | false | Automation (QLab) | Applescript Utilities.scpt 1.16.0+, Set Level.scpt, r128x-cli, MediaTools.py, Python 3 |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Level%20Normalize/Level%20Normalize.applescript) | 2024.8.0 | false | Automation (QLab) | Applescript Utilities.scpt 1.16.0+, r128x-cli, FFmpeg (video), MediaTools.py, Python 3 |

Author credits · Mic pool + Refatorado por Antonio

Installed file · `Cue/Inspector/Audio Level/Level Normalize/Level Normalize.scpt`

Initializers · `initAudioConfig()`, `initLevelConfig()`

</details>

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
