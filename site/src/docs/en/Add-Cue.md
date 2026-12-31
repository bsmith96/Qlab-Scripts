[Home](Home)  ›  [Scripts](Scripts)

# 🎬 Add Cue

Creates a cue using the configured type, target and cue list.

`QLab 4.7+ · v5.0.0` `QLab 5 · v5.0.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | One or more cues |
| ▶️ Entry | [27 presets](Recalls) · Edit only |
| ⚙️ Separate Process (Recall) | false |
| 📦 Requires | See the implementation table below for each QLab version. |

### Fade curves in QLab 5

Add Cue creates a new Fade for each selected target. In **Add Cue - Fade**, **Fade In** or **Fade Out**, put these settings before the Utilities call. If your Recall predates these options, declare the variables once with the other globals.

```applescript
global FADE_CURVE, FADE_DOMAIN, FADE_INTENSITY
set FADE_CURVE to "Custom Curve"
set FADE_DOMAIN to "Slider"
```

| Setting | Effect |
|---|---|
| `FADE_CURVE` | Choose `S-Curve`, `Custom Curve`, `Parametric Curve` or `Linear Curve`. Blank or `normal` leaves the new Fade at its workspace defaults. |
| `FADE_DOMAIN` | Choose `Slider`, `Decibel` or `Linear` for audio levels. Leave blank to keep the default. |
| `FADE_INTENSITY` | For `Parametric Curve` only, use a number such as `1.5`. Omit it to keep the default. |

**Custom Curve** selects the native shape in the Curve inspector. Edit its points there. Add Cue leaves the clipboard untouched and skips all preset folders and reserves. Existing groups can stay in the workspace.

Use Utilities 1.12.0 or later with the current Recalls. Keep QLab 5 in front with Accessibility enabled for Inspector automation. If the inspector reports an error after creation, inspect the existing Fade before retrying. QLab 4 creates a standard Fade and ignores the three QLab 5 inspector settings.

## Destination and Fade settings

**Add Cue - Fade** keeps the workspace Fade template for unspecified settings. Leave duration or level blank to keep its template value. In the advanced dialog, select **Workspace default** for mode or stop. With no level, the matrix stays untouched. An explicit zero writes 0 dB. Only `FADE_MODE` controls how the Fade interprets the value on playback.

**Fade In** supplies 0 dB and **Fade Out** supplies −120 dB and Stop. Both presets suggest six seconds. Clear the duration prompt to inherit the workspace duration.

Keep `TARGET_LIST_NAME` empty to work in the original list. A named destination must be unique. When creation is disabled, a missing list cancels the action with a warning. `ADD_CUE_POPUP` asks for a destination. `SHOW_NOTIFICATIONS` controls completion notices. In QLab 5, `SKIP_IF_DISARMED` defaults to false.

`FADE_POPUP` accepts `"off"`, `"simple"` for duration or `"advanced"` for duration, mode, stop, level and matrix. V5 also offers curve, domain and parametric intensity. Boolean true selects simple and false selects off. Negative destination levels use FadeOut. Zero or higher uses FadeIn. Stopping adds “and Stop”. For example, `Q001 - AÇÃO - *Deixa*` becomes `Q001 - FadeOut and Stop - AÇÃO - *Deixa*` at −120 dB with stop enabled.

## 🚀 Quick start

1. Select an Audio cue in Edit Mode.
2. Trigger **Add Cue - Fade Out**. Inspect the new Fade target, six-second duration, −120 dB master and Stop target when done.

> ⚠️ For groups, select siblings. QLab 5 checks for a common parent. An empty destination keeps the current list.

## 🎚 Fade Out

![QLab Basics showing Fade cue 1.6 targeting Rain cue 1.5 for six seconds](/Imagens/Screenshots/fade.svg)

*Manual Inspector example. The red × beside Rain means the audio file is missing. Assign a valid file before playback.*

```mermaid
flowchart LR
 A["Audio · Opening music"] --> B["Add Cue - Fade Out"]
 B --> C["Fade · 6 seconds to −120 dB"]
 C -. "targets" .-> A
```

Most presets create one cue per selected cue. Group wraps the selection once. With direct targeting off, Add Cue tries the selected cue’s own target first, then the selected cue. Use `USE_DIRECT_SELECTION_TARGET` to force the selection itself.

<details>
<summary><strong>🧪 Make a ten-second Fade Out</strong></summary>

In a copy of **Add Cue - Fade Out**, change the existing duration line before the library call.

```applescript
set FADE_DURATION to 10
```

Keep the absolute level and stop setting. Verify duration in the resulting Fade Inspector. See [custom presets](Customizing-Recalls).

</details>

<details>
<summary><strong>🔗 Recall settings · 27</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Add Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue.applescript) | Edit only | Choose type interactively |
| [Add Cue - Arm](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Arm.applescript) | Edit only | `CUE_TYPE="arm"` |
| [Add Cue - Audio](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Audio.applescript) | Edit only | `CUE_TYPE="audio"` |
| [Add Cue - Camera](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Camera.applescript) | Edit only | `CUE_TYPE="camera"` |
| [Add Cue - Devamp](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Devamp.applescript) | Edit only | `CUE_TYPE="devamp"` |
| [Add Cue - Disarm](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Disarm.applescript) | Edit only | `CUE_TYPE="disarm"` |
| [Add Cue - Fade In](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade%20In.applescript) | Edit only | `CUE_TYPE="fade", LEVEL_DB=0, LEVEL_MATRIX_LIST={{0,0}}, FADE_DURATION=6` |
| [Add Cue - Fade Out](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade%20Out.applescript) | Edit only | `CUE_TYPE="fade", LEVEL_DB=-120, LEVEL_MATRIX_LIST={{0,0}}, FADE_DURATION=6, FADE_STOP_TARGET=true` |
| [Add Cue - Fade](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade.applescript) | Edit only | `CUE_TYPE="fade"` |
| [Add Cue - GoTo](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20GoTo.applescript) | Edit only | `CUE_TYPE="goto"` |
| [Add Cue - Group](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Group.applescript) | Edit only | `CUE_TYPE="group", GROUP_POPUP=true` |
| [Add Cue - Light](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Light.applescript) | Edit only | `CUE_TYPE="light"` |
| [Add Cue - Load](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Load.applescript) | Edit only | `CUE_TYPE="load"` |
| [Add Cue - Memo](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Memo.applescript) | Edit only | `CUE_TYPE="memo"` |
| [Add Cue - Mic](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Mic.applescript) | Edit only | `CUE_TYPE="mic"` |
| [Add Cue - MIDI File](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20MIDI%20File.applescript) | Edit only | `CUE_TYPE="MIDI File"` |
| [Add Cue - MIDI](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20MIDI.applescript) | Edit only | `CUE_TYPE="MIDI"` |
| [Add Cue - Network](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Network.applescript) | Edit only | `CUE_TYPE="network"` |
| [Add Cue - Pause](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Pause.applescript) | Edit only | `CUE_TYPE="pause"` |
| [Add Cue - Reset](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Reset.applescript) | Edit only | `CUE_TYPE="reset"` |
| [Add Cue - Start](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Start.applescript) | Edit only | `CUE_TYPE="start"` |
| [Add Cue - Stop](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Stop.applescript) | Edit only | `CUE_TYPE="stop"` |
| [Add Cue - Target](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Target.applescript) | Edit only | `CUE_TYPE="target"` |
| [Add Cue - Text](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Text.applescript) | Edit only | `CUE_TYPE="text"` |
| [Add Cue - Timecode](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Timecode.applescript) | Edit only | `CUE_TYPE="timecode"` |
| [Add Cue - Video](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Video.applescript) | Edit only | `CUE_TYPE="video"` |
| [Add Cue - Wait](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Wait.applescript) | Edit only | `CUE_TYPE="wait"` |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `APPEND_TARGET_TO_NAME` | `false` | Include the resolved target’s display name |
| `USE_DIRECT_SELECTION_TARGET` | `false` | Target the selection even when it already points to another cue |
| `TARGET_LIST_NAME` | `""` | An empty name keeps the current list. |
| `CUE_TYPE` | `"start"` | New cue type, for example audio, start, fade or group |
| `CREATE_LIST_IF_MISSING` | `true` | Create an absent destination |
| `ADD_CUE_POPUP` | `false` | Ask for a list |
| `SHOW_NOTIFICATIONS` | `true` | Show completion notices |
| `SKIP_IF_DISARMED` | `false` | Skip disarmed cues in QLab 5 |
| `SET_CUE_ARMED` | `true` | Arm new cues |
| `SET_CUE_AUTOLOAD` | `false` | Enable automatic loading |
| `SET_CUE_FLAGGED` | `false` | Flag new cues |
| `SET_CUE_CONTINUE` | `"do_not_continue"` | Use do_not_continue, auto_continue or auto_follow |
| `FADE_DURATION` | Workspace template (plain Fade) | Fade length in seconds |
| `FADE_MODE` | Workspace template | Absolute destination or relative change |
| `FADE_STOP_TARGET` | Workspace template | Enable stopping the target at the end |
| `FADE_POPUP` | `"simple"` in Fade Recalls | Off, simple or advanced |
| `LEVEL_MATRIX_LIST` | `{{0, 0}}` | Matrix positions. {{0, 0}} addresses the master |
| `LEVEL_DB` | Workspace template | Write the requested value into the specified Fade cells |
| `GROUP_POPUP` | Off when omitted | Ask for a group name |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4.7+](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Add%20Cue.applescript) | 5.0.0 | true | Automation (QLab) | Applescript Utilities.scpt 1.16.0+, Set Level.scpt |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Add%20Cue.applescript) | 5.0.1 | true | Automation (QLab), Accessibility for the Curve inspector | Applescript Utilities.scpt 1.16.0+, Set Level.scpt |

Author credits · Antonio Nunes

Installed file · `Cue/Add Cue.scpt`

Initializers · `initCueConfig()`, `initFadeConfig()`, `initLevelConfig()`

</details>

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)

## Target and level controls

`USE_DIRECT_SELECTION_TARGET` uses the selected cue itself. When false, the action tries its cue target first. `RELATIVE_MODE` controls the [Set Level](Set-Level) adjustment. Use `FADE_MODE` for relative or absolute fades.
