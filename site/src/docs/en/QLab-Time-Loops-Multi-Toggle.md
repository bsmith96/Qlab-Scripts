[Home](Home)  ›  [Scripts](Scripts)

# 🎬 QLab Time & Loops Multi Toggle

Adjusts timing, loops, playback rate and pitch for selected cues.

`QLab 4` `QLab 5` · `v1.4.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Time-capable cues |
| ▶️ Entry | [QLab Time & Loops Multi Toggle](Recalls) |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Select two short audio cues. Choose one timing or loop property.
2. Inspect the Time & Loops tab for both cues before testing playback.

> ⚠️ Check infinite loops, rate and pitch preservation independently. Have a stop action ready.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [QLab Time & Loops Multi Toggle](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript) | Inherited | Library or script defaults |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `RELATIVE_MODE` | `false` | Apply a change relative to existing values |
| `CUE_PROPERTY` | `"armed"` | Select armed, flagged or autoload |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript) | 1.4.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript) | 1.4.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `Cue/Inspector/Time & Loops/QLab Time & Loops Multi Toggle.scpt`

Initializers · `initLevelConfig()`, `initToggleConfig()`

</details>

## 🔗 Related

[SPLIT selected Audio Cue at waveform cursor](SPLIT-selected-Audio-Cue-at-waveform-cursor) · [Trim Audio Silence](Trim-Audio-Silence) · [U- load nest of cues to waveform CURSOR](U-load-nest-of-cues-to-waveform-CURSOR)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
