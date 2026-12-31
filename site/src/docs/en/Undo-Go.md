[Home](Home)  ›  [Scripts](Scripts)

# 👁️ Undo Go

Stops the previous GO sequence and cancels active pre-waits.

`QLab 4` `QLab 5` · `v5.10.2` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Previous GO sequence and pre-waits |
| ▶️ Entry | [Undo Go](Recalls) |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Test a sequence containing a pre-wait on an isolated output.
2. Trigger **Undo Go** and check active cues, pending waits and selection.

> ⚠️ Stop and panic actions may interrupt running cues. This cannot reverse external actions already sent.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Undo Go](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Undo%20Go.applescript) | Inherited | Library or script defaults |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Undo%20Go.applescript) | 5.10.2 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Undo%20Go.applescript) | 5.10.2 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `View/Undo Go.scpt`

</details>

## 🔗 Related

[Jump to End](Jump-to-End) · [Navigate Cues](Navigate-Cues) · [Show Mode](Show-Mode) · [Switch List Cue](Switch-List-Cue)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
