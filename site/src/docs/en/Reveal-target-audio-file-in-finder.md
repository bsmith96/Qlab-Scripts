[Home](Home)  ›  [Scripts](Scripts)

# 🎬 Reveal target audio file in finder

Reveals the selected cue's file in Finder, following one cue target if needed.

`QLab 4` `QLab 5` · `v2.3.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | A file cue or its controller |
| ▶️ Entry | [Reveal target audio file in finder](Recalls) · Edit only |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Select the Audio cue or a cue targeting it.
2. Run the Recall and verify the highlighted file in Finder.

> ⚠️ The lookup follows one cue target. For a longer chain, select the media cue itself.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Reveal target audio file in finder](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Reveal%20target%20audio%20file%20in%20finder.applescript) | Edit only | Library or script defaults |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Reveal%20target%20audio%20file%20in%20finder.applescript) | 2.3.1 | true | Automation (QLab), Automation (Finder) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Reveal%20target%20audio%20file%20in%20finder.applescript) | 2.3.1 | true | Automation (QLab), Automation (Finder) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Ben Smith (adapted & refactored by Antonio)

Installed file · `Cue/Inspector/Basics/Reveal target audio file in finder.scpt`

</details>

## 🔗 Related

[QLab Multi Toggle](QLab-Multi-Toggle) · [Re-Target Files](Re-Target-Files) · [Set Color](Set-Color) · [Skip Disarmed Cues](Skip-Disarmed-Cues)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
