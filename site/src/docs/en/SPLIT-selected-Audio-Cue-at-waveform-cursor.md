[Home](Home)  ›  [Scripts](Scripts)

# 🎬 SPLIT selected Audio Cue at waveform cursor

Splits the selected audio cue at the waveform cursor.

`QLab 4` `QLab 5` · `v1.1.0` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | One Audio cue |
| ▶️ Entry | [SPLIT selected Audio Cue at waveform cursor](Recalls) · Edit only |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## Segment boundaries

Select one Audio cue, place the cursor strictly inside the playback range and keep QLab in front. The action uses Copy and Paste, verifies the new cue and keeps the original start and end limits across two segments. The original ends where the copy starts. Check both markers before playback.

## 🚀 Quick start

1. Place the waveform cursor inside the audio region.
2. Run the split and inspect both parts at the join.

> ⚠️ Check timing, fades and downstream targets after splitting. Use a copy for the first test.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [SPLIT selected Audio Cue at waveform cursor](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript) | Edit only | Library or script defaults |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript) | 1.1.0 | true | Automation (QLab), Automation (System Events), Accessibility | Applescript Utilities.scpt 1.16.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript) | 1.1.0 | true | Automation (QLab), Automation (System Events), Accessibility | Applescript Utilities.scpt 1.16.0+ |

Author credits · Unknown

Installed file · `Cue/Inspector/Time & Loops/SPLIT selected Audio Cue at waveform cursor.scpt`

</details>

## 🔗 Related

[QLab Time & Loops Multi Toggle](QLab-Time-Loops-Multi-Toggle) · [Trim Audio Silence](Trim-Audio-Silence) · [U- load nest of cues to waveform CURSOR](U-load-nest-of-cues-to-waveform-CURSOR)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
