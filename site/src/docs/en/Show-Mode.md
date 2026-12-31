[Home](Home)  ›  [Scripts](Scripts)

# 👁️ Show Mode

## QLab 5 preflight

Return confirms Enter Show Mode. Escape cancels. Exiting skips preflight and sends the playhead setting in the background.

Before entering Show Mode, check broken and disarmed cue counts, live and saved patch levels, mutes and output routing against the Output channel count Memo. Confirm the actual sound at the desk. Set `SHOW_MODE_CHECK` to false to skip the review.

Requires Utilities 1.18.0+, ShowControl.py, Python 3 and local OSC TCP access on port 53000.

Toggles the active workspace between Show Mode and Edit Mode.

`QLab 5` · `v1.2.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Front workspace in QLab 5 |
| ▶️ Entry | [Show Mode](Recalls) |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Stop rehearsal playback and confirm the intended workspace is in front.
2. Run the Recall to switch modes. Run it again to return to editing.

> ⚠️ The mode switch bypasses the usual execution policy so that you can return to Edit Mode.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Show Mode](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Mode.applescript) | Inherited | Library or script defaults |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Show%20Mode.applescript) | 1.2.1 | true | Automation (QLab), local OSC control | Applescript Utilities.scpt 1.18.0+ |

Author credits · Antonio Nunes

Installed file · `View/Show Mode.scpt`

</details>

## 🔗 Related

[Jump to End](Jump-to-End) · [Navigate Cues](Navigate-Cues) · [Switch List Cue](Switch-List-Cue) · [Undo Go](Undo-Go)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
