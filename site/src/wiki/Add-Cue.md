---
title: Add Cue
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Add Cue

Create a cue from the current selection. Use **Add Cue** to choose a type, or run a preset when you already know which cue you need.

## 🚀 Quick start

**Selection** — One or more cues of any type. For a targeted cue, choose a source that provides a valid target for the new cue type. To create a Group, select cues that share the same parent.

> [!IMPORTANT]
> Check the target before you run a new cue. A Start cue can point to media in another list.

1. In Edit Mode, open the destination list and select the source cues.
2. Trigger **Add Cue** and choose a cue type, or use a dedicated preset to skip the type picker.
3. Complete any prompts. Check the new cues in the list and verify their targets in the Inspector.

**Expected result**

With the default destination, the new cues appear in the current list. Most presets create one cue per selected cue. **Add Cue - Group** creates one Group around the entire selection.

![Creating a cue in QLab](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Add%20Cue.gif)

## How it works

When a selected cue already points to another cue, Add Cue normally uses that target first. Otherwise, it uses the selected cue itself. Set `USE_DIRECT_SELECTION_TARGET` to `true` to target the selected cue directly. For cue types that need a file, device or message, finish setting up the new cue in the Inspector.

## 🧪 Examples and configuration

In a duplicate workspace, [copy the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) and open its **Script** tab in the Inspector. Edit the matching lines above the library call. Remove the leading `--` to enable a commented setting. Compile the copy, then test it in Edit Mode. The copy overrides the library defaults.

### Create playback controls in a separate show list

Suppose your media lives in one list and you want the Start cues in another. Create a list named **Show** and give it a unique name. In your copy of **Add Cue - Start**, use these settings.

```applescript
set CUE_TYPE to "start"
set TARGET_LIST_NAME to "Show"
set CREATE_LIST_IF_MISSING to false
set ADD_CUE_POPUP to false
set APPEND_TARGET_TO_NAME to true
```

Select two Audio cues and a Video cue in the media list. Trigger the copy. In **Show**, look for three Start cues with their targets’ names. Check each target in the Inspector. To create matching stops, apply the same destination settings to **Add Cue - Stop** and select the original cues again.

If **Show** is missing, this setup stops instead of creating a list. Set `CREATE_LIST_IF_MISSING` to `true` to create it automatically. To choose a list each time, set `ADD_CUE_POPUP` to `true`. To stay in the current list, leave the popup off and set `TARGET_LIST_NAME` to `""`.

### Fade out music over ten seconds from a Start cue

In a copy of **Add Cue - Fade Out**, change the suggested six seconds to ten. Set the Fade to reach an absolute level of −120 dB on the master and stop playback when it finishes.

```applescript
set USE_DIRECT_SELECTION_TARGET to false
set LEVEL_MATRIX_LIST to {{0, 0}}
set FADE_DURATION to 10
set FADE_MODE to "absolute"
set LEVEL_DB to -120
set FADE_STOP_TARGET to true
set FADE_POPUP to "off"
```

Select the Start cue that points to **Opening music** and trigger the copy. With direct targeting off, the Fade follows the Start cue’s target. In the Fade Inspector, verify the Audio target, ten-second duration, absolute master level and **Stop target when done**.

- **Start** → targets Audio · Opening music
- **Fade Out · 10 seconds** → targets Audio · Opening music

To choose settings each time, change `FADE_POPUP` to `"advanced"`. With **Add Cue - Fade**, leave duration or level blank to keep the template value. Entering zero writes 0 dB. Choose **Workspace default** to inherit the mode or stop setting.

A negative level produces a FadeOut name. Zero or higher produces FadeIn. With stopping enabled, `Q001 - Opening` becomes `Q001 - FadeOut and Stop - Opening`.

### Add a note, delay or MIDI command

Select one cue and trigger **Add Cue**. Choose **Memo** and type a rehearsal note in the Inspector. For a delay, choose **Wait** and set the duration. For a console command, choose **MIDI** and configure the message. Use the corresponding dedicated Recall to skip the type picker next time.

### Name a Group as you create it

In **Add Cue - Group**, keep `set GROUP_POPUP to true`. Select cues with the same parent, trigger the Recall and enter **Scene 1**. Check that one Group named **Scene 1** contains the selection. Set `GROUP_POPUP` to `false` in a copy to skip the prompt.

> [!TIP]
> If your template assigns `1` to Start, `7` to Fade and `0` to Group, use those shortcuts to create cues directly. Check your [template](/Qlab-Scripts/docs/Templates/) before relying on them.

<details>
<summary><strong>Other settings for new cues</strong></summary>

| Key | Default | Purpose |
|---|---|---|
| `SHOW_NOTIFICATIONS` | `true` | Show completion notices |
| `SKIP_IF_DISARMED` | `false` | Skip disarmed cues in QLab 5 |
| `SET_CUE_ARMED` | `true` | Arm new cues |
| `SET_CUE_AUTOLOAD` | `false` | Enable automatic loading |
| `SET_CUE_FLAGGED` | `false` | Flag new cues |
| `SET_CUE_CONTINUE` | `"do_not_continue"` | Use do_not_continue, auto_continue or auto_follow |

</details>

## 🔗 Recall presets

**Execution mode** — All 28 Recalls run in Edit Mode only.

Each Recall creates a cue. The purpose column describes what the new cue does. Select a Recall name to open its source.

| Recall | Purpose | Preset settings |
|---|---|---|
| [Add Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue.applescript) | Choose the cue type when you run the Recall. | Interactive |
| [Add Cue - Arm](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Arm.applescript) | Arm a target cue. | `CUE_TYPE="arm"` |
| [Add Cue - Audio](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Audio.applescript) | Play an audio file. | `CUE_TYPE="audio"` |
| [Add Cue - Camera](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Camera.applescript) | Display a camera feed. | `CUE_TYPE="camera"` |
| [Add Cue - Devamp](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Devamp.applescript) | Exit a looping section. | `CUE_TYPE="devamp"` |
| [Add Cue - Disarm](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Disarm.applescript) | Disarm a target cue. | `CUE_TYPE="disarm"` |
| [Add Cue - Fade](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade.applescript) | Fade a target using the template and your input. | `CUE_TYPE="fade"` |
| [Add Cue - Fade In](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade%20In.applescript) | Suggest a six-second fade to 0 dB. | `CUE_TYPE="fade"`<br>`LEVEL_DB=0`<br>`LEVEL_MATRIX_LIST={{0,0}}`<br>`FADE_DURATION=6` |
| [Add Cue - Fade Out](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade%20Out.applescript) | Suggest a six-second fade to −120 dB and stop the target. | `CUE_TYPE="fade"`<br>`LEVEL_DB=-120`<br>`LEVEL_MATRIX_LIST={{0,0}}`<br>`FADE_DURATION=6`<br>`FADE_STOP_TARGET=true` |
| [Add Cue - GoTo](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20GoTo.applescript) | Move the playhead to a target cue. | `CUE_TYPE="goto"` |
| [Add Cue - Group](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Group.applescript) | Wrap the selected cues in one Group. | `CUE_TYPE="group"`<br>`GROUP_POPUP=true` |
| [Add Cue - Light](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Light.applescript) | Control lighting. | `CUE_TYPE="light"` |
| [Add Cue - Load](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Load.applescript) | Load a target cue. | `CUE_TYPE="load"` |
| [Add Cue - MIDI](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20MIDI.applescript) | Send a MIDI message. | `CUE_TYPE="MIDI"` |
| [Add Cue - MIDI File](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20MIDI%20File.applescript) | Play a MIDI file. | `CUE_TYPE="MIDI File"` |
| [Add Cue - Memo](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Memo.applescript) | Add a note to the cue list. | `CUE_TYPE="memo"` |
| [Add Cue - Mic](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Mic.applescript) | Route a live audio input. | `CUE_TYPE="mic"` |
| [Add Cue - Network](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Network.applescript) | Send a network message. | `CUE_TYPE="network"` |
| [Add Cue - Pause](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Pause.applescript) | Pause a target cue. | `CUE_TYPE="pause"` |
| [Add Cue - Reset](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Reset.applescript) | Reset a target cue. | `CUE_TYPE="reset"` |
| [Add Cue - Script](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Script.applescript) | Run an AppleScript. | `CUE_TYPE="script"` |
| [Add Cue - Start](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Start.applescript) | Start a target cue. | `CUE_TYPE="start"` |
| [Add Cue - Stop](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Stop.applescript) | Stop a target cue. | `CUE_TYPE="stop"` |
| [Add Cue - Target](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Target.applescript) | Change another cue’s target. | `CUE_TYPE="target"` |
| [Add Cue - Text](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Text.applescript) | Display text. | `CUE_TYPE="text"` |
| [Add Cue - Timecode](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Timecode.applescript) | Generate timecode. | `CUE_TYPE="timecode"` |
| [Add Cue - Video](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Video.applescript) | Play a video or display an image. | `CUE_TYPE="video"` |
| [Add Cue - Wait](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Wait.applescript) | Insert a timed delay. | `CUE_TYPE="wait"` |

## Troubleshooting

- **The cue appears in another list.** Check the preset’s destination and any list you chose in the dialog.
- **No cue appears.** Check Edit Mode and the destination name. Duplicate names prevent a unique match. A missing list stops creation if automatic list creation is disabled.
- **The Fade targets the Start cue.** Check the direct targeting setting and verify that the Start cue has a valid target.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation path</strong></summary>

Source files · [QLab 4.7+](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Add%20Cue.applescript) · [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Add%20Cue.applescript)

Author credits · Antonio Nunes

Installed file · `Cue/Add Cue.scpt`

Initializers · `initCueConfig()`, `initFadeConfig()`, `initLevelConfig()`

</details>

## Related scripts

- [Set Level](/Qlab-Scripts/docs/Set-Level/) — Adjust a cue’s gain directly.
- [Apply Cue Template](/Qlab-Scripts/docs/Apply-Cue-Template/) — Reuse settings from a template.

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
