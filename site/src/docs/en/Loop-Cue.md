[Home](Home)  ›  [Scripts](Scripts)

# 🎲 Loop Cue

Repeats a target cue indefinitely or for a configured number of plays.

`QLab 4` `QLab 5` · `v1.2.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Numbered playback cue |
| ▶️ Entry | [Loop Cue](Recalls) |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Set `TARGET_CUE_NUMBER` and use a finite `PLAY_COUNT` for rehearsal.
2. Check `AUTO_START` and `FORCE_INFINITE_LOOP` before running. Count the repeats.

> ⚠️ A repeating cue may keep playing. Prepare a Stop cue.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Loop Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Loop%20Cue.applescript) | Inherited | Library or script defaults |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/SFX%20Variations/Loop%20Cue.applescript) | 1.2.1 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/SFX%20Variations/Loop%20Cue.applescript) | 1.2.1 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `SFX Variations/Loop Cue.scpt`

</details>

## 🔗 Related

[Random Repeat Cue](Random-Repeat-Cue) · [Shuffles child cues inside a Group](Shuffles-child-cues-inside-a-Group)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
