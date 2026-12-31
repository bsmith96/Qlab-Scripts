[Home](Home)  ›  [Scripts](Scripts)

# 🎬 Set Level

## Main Volume in QLab 5

Run the Main Volume Recall with `LEVEL_SCOPE` set to `"main"`. Use `set PATCH_NAME to "OUT 1-2"` to choose that output by name. Leave it empty to choose when multiple outputs are available. Missing or ambiguous names stop the operation. This controls the patch master. The display rounds to one decimal place. Return confirms Apply and Escape cancels. The default change is −1 dB. Use `!-6` for an absolute −6 dB. This affects the patch, including other cues routed through it. Check live and saved levels in Show Mode preflight.

Requires Utilities 1.18.0+, ShowControl.py, Python 3 and local OSC TCP access on port 53000.

Sets absolute or relative levels for selected cues and matrix channels.

`QLab 4` `QLab 5` · `v1.7.0` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Audio matrix on selected cues |
| ▶️ Entry | [9 presets](Recalls) |
| ⚙️ Separate Process (Recall) | false for fixed increments and decrements. Only **Set level delta** and **Set level +0 Absolute** use true. |
| 📦 Requires | See the implementation table below for each QLab version. |

[Locate master and input controls](Audio-Matrix)

## Direct targets and input

The prompt displays the current mode. Enter `!-10` to set −10 dB or `@-10` to subtract 10 dB. A plain number keeps the configured mode. A Start cue can control its direct Audio, Video, Mic or Fade target. A shared target is processed once. Groups and additional links are skipped.

## 🚀 Quick start

1. Select a cue with a known master level. Run **Set level -2.5**.
2. Check that a −10 dB master now reads −12.5 dB. Use **Set level delta** for a prompt.

> ⚠️ An absolute value replaces the selected crosspoint. Test with outputs muted before raising gain.

See [Audio matrix](Audio-Matrix) for coordinates and absolute vs relative changes.

<details>
<summary><strong>🔗 Recall settings · 9</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Set level +0 Absolute](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B0%20Absolute.applescript) | Inherited | `LEVEL_DB=0, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=false` |
| [Set level +1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B1.applescript) | Inherited | `LEVEL_DB=1, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level +10](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B10.applescript) | Inherited | `LEVEL_DB=10, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level +2.5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B2.5.applescript) | Inherited | `LEVEL_DB=2.5, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level -1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-1.applescript) | Inherited | `LEVEL_DB=-1, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level -10](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-10.applescript) | Inherited | `LEVEL_DB=-10, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level -120](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-120.applescript) | Inherited | `LEVEL_DB=-120, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=false` |
| [Set level -2.5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-2.5.applescript) | Inherited | `LEVEL_DB=-2.5, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level delta](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20delta.applescript) | Inherited | `LEVEL_DB=0, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true, LEVEL_POPUP=true` |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `LEVEL_MATRIX_LIST` | `{{0, 0}}` | Matrix positions. {{0, 0}} addresses the master |
| `LEVEL_DB` | `0` | Gain or delta in dB |
| `RELATIVE_MODE` | `false` | Apply a change relative to existing values |
| `LEVEL_POPUP` | `false` | Ask for a level when supported |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Set%20Level.applescript) | 1.4.0 | true | Automation (QLab) | Applescript Utilities.scpt 1.16.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Set%20Level.applescript) | 1.7.0 | true | Automation (QLab) | Applescript Utilities.scpt 1.16.0+ |

Author credits · Antonio Nunes

Installed file · `Cue/Inspector/Audio Level/Set Level.scpt`

Initializers · `initLevelConfig()`

</details>

## 🔗 Related

[Media Convert](Media-Convert) · [Route cues to template](Route-cues-to-template)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
