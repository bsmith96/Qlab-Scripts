[Home](Home)  ›  [Scripts](Scripts)

# 👁️ Navigate Cues

## Inspect fades in QLab 5

In Edit or Show Mode, select a media cue or a Start, Stop or Fade pointing to it. Run Navigate Fade. The inspector follows one direct target. Review the related fades by number, name, duration, mode, master level and stop behavior. Choose a fade to navigate to it. This does not run the fade or change its target.

Selects cues by state, color, output or shared target.

`QLab 4` `QLab 5` · `v3.7.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Cue filter or reference cue |
| ▶️ Entry | [9 presets](Recalls) · Edit only |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Select a reference cue for shared-target searches or use **Navigate Broken Cue** for a diagnostic pass.
2. Check the next match. Change `USER_DIRECTION` to reverse the search.

> ⚠️ For output searches check `USER_OUTPUT_COLUMN` and `USER_THRESH`. Selection changes can affect a linked playhead.


<details>
<summary><strong>🔗 Recall settings · 9</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Navigate Audio Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Audio%20Cue.applescript) | Edit only | `USER_CUE_MODE="AUDIO"` |
| [Navigate Broken Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Broken%20Cue.applescript) | Edit only | `USER_CUE_MODE="BROKEN"` |
| [Navigate Color Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Color%20Cue.applescript) | Edit only | `USER_CUE_MODE="COLOR"` |
| [Navigate Loaded Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Loaded%20Cue.applescript) | Edit only | `USER_CUE_MODE="LOADED"` |
| [Navigate Output Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Output%20Cue.applescript) | Edit only | `USER_CUE_MODE="OUTPUT"` |
| [Navigate Paused Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Paused%20Cue.applescript) | Edit only | `USER_CUE_MODE="PAUSED"` |
| [Navigate Running Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Running%20Cue.applescript) | Edit only | `USER_CUE_MODE="RUNNING"` |
| [Navigate Video Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Video%20Cue.applescript) | Edit only | `USER_CUE_MODE="VIDEO"` |
| [Navigate](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate.applescript) | Edit only | Library or script defaults |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `NAVCUES_POPUP` | `true` | Show navigation choices |
| `USER_PRESELECT_CUE` | `true` | Preselect the next or previous match |
| `USER_INCLUDE_INDIRECT_MEDIA` | `false` | Include media reached through a target |
| `USER_DIRECTION` | `"forward"` | Search forward or previous |
| `USER_CUE_MODE` | `"SHARED"` | Filter by target, status, media type or output |
| `USER_OUTPUT_COLUMN` | `1` | Output column to inspect |
| `USER_THRESH` | `-100` | Output search threshold in dB |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Navigate%20Cues.applescript) | 3.6.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Navigate%20Cues.applescript) | 3.7.1 | false | Automation (QLab) | Applescript Utilities.scpt 1.11.0+ |

Author credits · Antonio Nunes

Installed file · `View/Navigate Cues.scpt`

Initializers · `initNavigationConfig()`

</details>

## 🔗 Related

[Jump to End](Jump-to-End) · [Show Mode](Show-Mode) · [Switch List Cue](Switch-List-Cue) · [Undo Go](Undo-Go)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
