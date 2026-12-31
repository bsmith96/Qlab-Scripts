[Home](Home)  ›  [Scripts](Scripts)

# 🎬 Skip Disarmed Cues

Sends GO and advances past disarmed cues.

`QLab 4` `QLab 5` · `v1.5` `v1.6` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Playback position |
| ▶️ Entry | [Skip Disarmed Cues](Recalls) |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. In an isolated list, place a disarmed cue after a harmless Memo and set the playhead on the Memo.
2. Trigger the Recall once and inspect the new playback position.

> ⚠️ This sends GO. The playhead can differ from the current selection. Avoid a second binding that also sends GO.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Skip Disarmed Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Skip%20Disarmed%20Cues.applescript) | Inherited | Library or script defaults |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Skip%20Disarmed%20Cues.applescript) | 1.5 | true | Automation (QLab) | Applescript Utilities.scpt 1.9.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Skip%20Disarmed%20Cues.applescript) | 1.6 | true | Automation (QLab) | Applescript Utilities.scpt 1.9.0+ |

Author credits · Mic Pool / Refactored by Antonio Nunes

Installed file · `Cue/Inspector/Basics/Skip Disarmed Cues.scpt`

</details>

## 🔗 Related

[QLab Multi Toggle](QLab-Multi-Toggle) · [Re-Target Files](Re-Target-Files) · [Reveal target audio file in finder](Reveal-target-audio-file-in-finder) · [Set Color](Set-Color)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
