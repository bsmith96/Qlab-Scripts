[Home](Home)  ›  [Scripts](Scripts)

# 👁️ Switch List Cue

Switches to a cue list by name or index.

`QLab 4` `QLab 5` · `v1.1.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Named or indexed list |
| ▶️ Entry | [8 presets](Recalls) |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Choose **Switch List Cue 1** for the first list or configure a destination by name.
2. Check the active list and playback position before pressing GO.

> ⚠️ Reordering lists changes indexed destinations. Prefer names for a stable show layout.


<details>
<summary><strong>🔗 Recall settings · 8</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Switch List Cue 1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%201.applescript) | Inherited | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=1` |
| [Switch List Cue 2](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%202.applescript) | Inherited | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=2` |
| [Switch List Cue 3](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%203.applescript) | Inherited | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=3` |
| [Switch List Cue 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%204.applescript) | Inherited | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=4` |
| [Switch List Cue 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%205.applescript) | Inherited | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=5` |
| [Switch List Cue 6](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%206.applescript) | Inherited | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=6` |
| [Switch List Cue 7](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%207.applescript) | Inherited | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=7` |
| [Switch List Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue.applescript) | Inherited | Library or script defaults |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `TARGET_LIST_NAME` | `""` | An empty name uses USER_CUE_LIST_INDEX. |
| `USER_CUE_LIST_INDEX` | `1` | One-based list position |
| `PRESERVE_PLAYHEAD` | `false` | Retain the playback position when switching |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Switch%20List%20Cue.applescript) | 1.1.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Switch%20List%20Cue.applescript) | 1.1.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `View/Switch List Cue.scpt`

Initializers · `initCueConfig()`, `initCueListConfig()`

</details>

## 🔗 Related

[Jump to End](Jump-to-End) · [Navigate Cues](Navigate-Cues) · [Show Mode](Show-Mode) · [Undo Go](Undo-Go)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
