[Home](Home)  ›  [Scripts](Scripts)

# 🛠️ Move to Cut List

Moves selected cues to the cut list and disables their triggers.

`QLab 4` `QLab 5` · `v5.2.0` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Selected cues |
| ▶️ Entry | [Move to Cut List](Recalls) · Edit only |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## Restoring a cue

Run the Recall on a cue in the Cut List to restore it. The script uses the saved list and group IDs, then the following sibling, preceding sibling or stored index to locate the insertion point. If the original group is missing, the cue stays in the Cut List. A conflicting cue number also blocks the move.

Keep the `ORIG_` fields in Notes. They include the armed state and enable flags for MIDI, hotkey, timecode and wall clock. Check the position and triggers before GO. If saved flags are missing, the cue is armed and unknown trigger states are left unchanged.

## 🚀 Quick start

1. Use a duplicate workspace. Select a cue with a recognizable number and trigger.
2. Move it to the cut list and inspect its trigger state. Test restoration in the duplicate.

> ⚠️ Keep the `ORIG_` fields in Notes. Verify the original list, number and triggers after restoration.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Move to Cut List](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Move%20to%20Cut%20List.applescript) | Edit only | `TARGET_LIST_NAME="Cut List"` |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `TARGET_LIST_NAME` | `""` | The Recall sets Cut List. A name is required. |
| `COLOR_NAME` | `"red"` | Named cue color |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Move%20to%20Cut%20List.applescript) | 5.2.0 | false | Automation (QLab) | Applescript Utilities.scpt 1.16.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Move%20to%20Cut%20List.applescript) | 5.2.0 | false | Automation (QLab) | Applescript Utilities.scpt 1.16.0+ |

Author credits · Antonio Nunes

Installed file · `Tools/Move to Cut List.scpt`

Initializers · `initColorConfig()`, `initCueConfig()`

</details>

## 🔗 Related

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
