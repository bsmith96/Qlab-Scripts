[Home](Home)  ›  [Scripts](Scripts)

# 🎲 Shuffles child cues inside a Group

Shuffles child cues and configures auto-follow playback.

`QLab 4` `QLab 5` · `v1.3.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Numbered Group cue |
| ▶️ Entry | [Shuffles child cues inside a Group](Recalls) |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Duplicate a group, assign its number to `GROUP_CUE_NUMBER` and disable `AUTO_START_GROUP` for inspection.
2. Run the shuffle. Check child order, auto-follow timing and `OVERLAP_SECONDS`.

> ⚠️ This changes the sequence. Verify transitions before enabling automatic playback.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Shuffles child cues inside a Group](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Shuffles%20child%20cues%20inside%20a%20Group.applescript) | Inherited | Library or script defaults |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/SFX%20Variations/Shuffles%20child%20cues%20inside%20a%20Group.applescript) | 1.3.1 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/SFX%20Variations/Shuffles%20child%20cues%20inside%20a%20Group.applescript) | 1.3.1 | true | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `SFX Variations/Shuffles child cues inside a Group.scpt`

</details>

## 🔗 Related

[Loop Cue](Loop-Cue) · [Random Repeat Cue](Random-Repeat-Cue)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
