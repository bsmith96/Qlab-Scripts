[Home](Home)  ›  [Scripts](Scripts)

# 🎬 Trim Audio Silence

Trims selected audio cues with adaptive or manual thresholds.

`QLab 4` `QLab 5` · `v1.10.0` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Audio cues |
| ▶️ Entry | [Trim Audio Silence](Recalls) · Edit only |
| ⚙️ Separate Process (Recall) | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## Before analysis

Check the count of selected Audio and Video cues in the confirmation. Lower monitoring levels before proceeding. Cancel leaves the selection unprocessed.

## 🚀 Quick start

1. Select a recording with a clean pause. Start with the adaptive threshold.
2. Compare the waveform boundaries. Adjust start and end padding separately if consonants are lost.

> ⚠️ QLab 4 uses workspace analysis cues. QLab 5 uses FFmpeg. Check quiet tails and intentional silence.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Trim Audio Silence](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Trim%20Audio%20Silence.applescript) | Edit only | Library or script defaults |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `AUTO_THRESHOLD` | `true` | Estimate silence boundaries automatically |
| `TRIM_START_ENABLED` | `true` | Trim the leading edge |
| `TRIM_END_ENABLED` | `true` | Trim the trailing edge |
| `START_PAD_MS` | `1` | Keep this many milliseconds before detected audio |
| `END_PAD_MS` | `50` | Keep this many milliseconds after detected audio |
| `START_THRESHOLD_DB` | `-40` | Manual start detection level in dB |
| `END_THRESHOLD_DB` | `-45` | Manual end detection level in dB |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/Trim%20Audio%20Silence.applescript) | 1.10.0 | false | Automation (QLab) | Applescript Utilities.scpt 1.16.0+, Workspace cues DETECT and RMS, ffmpeg (video) |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/Trim%20Audio%20Silence.applescript) | 1.10.0 | false | Automation (QLab) | Applescript Utilities.scpt 1.16.0+, FFmpeg |

Author credits · Mic Pool (adapted by Antonio Nunes)

Installed file · `Cue/Inspector/Time & Loops/Trim Audio Silence.scpt`

</details>

## 🔗 Related

[QLab Time & Loops Multi Toggle](QLab-Time-Loops-Multi-Toggle) · [SPLIT selected Audio Cue at waveform cursor](SPLIT-selected-Audio-Cue-at-waveform-cursor) · [U- load nest of cues to waveform CURSOR](U-load-nest-of-cues-to-waveform-CURSOR)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
