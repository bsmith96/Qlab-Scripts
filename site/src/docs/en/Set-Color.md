[Home](Home)  ›  [Scripts](Scripts)

# 🎬 Set Color

Applies a selected color to cues or cue lists.

`QLab 4` `QLab 5` · `v2.1.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Cues or a cue list |
| ▶️ Entry | [Set color](Recalls) |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Select the cues to label and run the color picker.
2. Choose a color and verify the result in the list.

> ⚠️ Use `EXTENDED_COLORS` for the expanded palette. Check available colors on each QLab version.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Set color](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20color.applescript) | Inherited | Library or script defaults |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `EXTENDED_COLORS` | `true` | Include the extended palette |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Set%20Color.applescript) | 2.1.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Set%20Color.applescript) | 2.1.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `Cue/Inspector/Basics/Set Color.scpt`

Initializers · `initColorConfig()`

</details>

## 🔗 Related

[QLab Multi Toggle](QLab-Multi-Toggle) · [Re-Target Files](Re-Target-Files) · [Reveal target audio file in finder](Reveal-target-audio-file-in-finder) · [Skip Disarmed Cues](Skip-Disarmed-Cues)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
