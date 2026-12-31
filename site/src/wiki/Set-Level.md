---
title: Set Level
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Set Level

Adjust cue gain by a fixed amount or set an exact level. Use relative changes to preserve the balance between cues. For an entire output patch, see [Main Volume in QLab 5](#main-volume-in-qlab-5).

## 🚀 Quick start

**Selection** — One or more **Audio**, **Video**, **Mic** or **Fade** cues. You can also select a cue such as **Start** that directly targets one of these types. Groups are skipped.

> [!WARNING]
> An absolute value replaces the current gain at each addressed matrix position. Check the selection before raising levels.

1. Mute the outputs for the first test. Check the selected cues’ master levels in the [audio matrix](/Qlab-Scripts/docs/Recalls/#audio-matrix).
2. Trigger **Set level delta**. Enter `@-2.5` to lower each master by 2.5 dB, or `!-10` to set each master to −10 dB.
3. Compare the resulting levels in the Inspector.

**Expected result**

Starting at −10 dB and −6 dB, the relative adjustment produces −12.5 dB and −8.5 dB. The absolute adjustment sets both to −10 dB.

![Adjusting cue levels in QLab](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Gravacao-000709.gif)

## How it works

The supplied presets address the cue master. A custom Recall can address specific matrix positions. If several selected cues point to the same supported target, Set Level changes it once. It follows only one target link.

## 🧪 Examples and configuration

In a duplicate workspace, [copy the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) and open its **Script** tab in the Inspector. Edit the matching lines above the library call. Remove the leading `--` to enable a commented setting. Compile the copy, then test it in Edit Mode. The copy overrides the library defaults.

### Lower a mix by 2.5 dB without a prompt

Use **Set level -2.5** for a one-off change. To make your own fixed adjustment, copy **Set level delta** and edit these four lines.

```applescript
set LEVEL_MATRIX_LIST to {{0, 0}}
set RELATIVE_MODE to true
set LEVEL_DB to -2.5
set LEVEL_POPUP to false
```

The matrix position `{0, 0}` selects the cue master. Select two cues at −6 dB and −10 dB and trigger the copy once. Their masters should read −8.5 dB and −12.5 dB. The 4 dB difference stays intact.

### Set every selected master to −10 dB

Make a second copy of the fixed adjustment above. Keep the master position and popup settings. Change only these two lines.

```applescript
set RELATIVE_MODE to false
set LEVEL_DB to -10
```

Mute the outputs before testing. Trigger the second copy on the same cues. Both masters should now read −10 dB. For other common absolute levels, **Set level -120** sets −120 dB and **Set level +0 Absolute** sets 0 dB.

### Choose a level each time

Use the original **Set level delta** or change `LEVEL_POPUP` to `true` in your copy. Start at −6 dB and reset the cue to that level before each test.

| Enter | Operation | Result |
|---|---|---|
| `@-10` | Subtract 10 dB | −16 dB |
| `!-10` | Set an exact level | −10 dB |

A plain number uses the mode shown in the prompt.

### Adjust a target from the show list

Select a Start cue that points to a Video cue and trigger **Set level +1**. Check the Video cue’s master. Selecting both cues in the same operation still adds only 1 dB.

## 🔗 Recall presets

**Execution mode** — All nine Set Level Recalls inherit the workspace execution policy.

All nine presets address the cue master (`LEVEL_MATRIX_LIST={{0, 0}}`). Select a Recall name to open its source.

| Recall | Purpose | Preset settings |
|---|---|---|
| [Set level +0 Absolute](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B0%20Absolute.applescript) | Set the master to 0 dB. | `LEVEL_DB=0`<br>`RELATIVE_MODE=false` |
| [Set level +1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B1.applescript) | Raise the master by 1 dB. | `LEVEL_DB=1`<br>`RELATIVE_MODE=true` |
| [Set level +10](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B10.applescript) | Raise the master by 10 dB. | `LEVEL_DB=10`<br>`RELATIVE_MODE=true` |
| [Set level +2.5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B2.5.applescript) | Raise the master by 2.5 dB. | `LEVEL_DB=2.5`<br>`RELATIVE_MODE=true` |
| [Set level -1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-1.applescript) | Lower the master by 1 dB. | `LEVEL_DB=-1`<br>`RELATIVE_MODE=true` |
| [Set level -10](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-10.applescript) | Lower the master by 10 dB. | `LEVEL_DB=-10`<br>`RELATIVE_MODE=true` |
| [Set level -120](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-120.applescript) | Set the master to −120 dB. | `LEVEL_DB=-120`<br>`RELATIVE_MODE=false` |
| [Set level -2.5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-2.5.applescript) | Lower the master by 2.5 dB. | `LEVEL_DB=-2.5`<br>`RELATIVE_MODE=true` |
| [Set level delta](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20delta.applescript) | Prompt for a relative or absolute level. | `LEVEL_DB=0`<br>`RELATIVE_MODE=true`<br>`LEVEL_POPUP=true` |

## Troubleshooting

- **The wrong level changed.** Verify the matrix coordinates and check whether a selected Start cue points to another cue.

## Main Volume in QLab 5

[Main Volume](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Main%20Volume.applescript) is a separate companion script for QLab 5. Use **Set Level** to adjust individual cues. Use **Main Volume** to adjust an entire output patch without selecting cues.

> [!WARNING]
> The separate [Main Volume Recall](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Main%20Volume.applescript) changes the patch master. Every cue routed through that patch can be affected.

Enable local OSC TCP access on port `53000` and verify that ShowControl.py can run with Python 3. Trigger **Main Volume** and choose the output when prompted. The default adjustment is −1 dB. Enter `!-6` for an absolute level of −6 dB. Press Return to apply or Escape to cancel.

The resulting level must be between −120 and 0 dB. The display rounds to one decimal place. Compare live and saved levels during Show Mode preflight.

For **Main Volume** only, leave `PATCH_NAME` empty to choose among multiple outputs or use `set PATCH_NAME to "OUT 1-2"` to select a unique output by name. Its preset enables `RELATIVE_MODE` and `LEVEL_POPUP` and sets `LEVEL_DB` to `-1`.

**Main Volume stops before applying.** Check that the patch name matches exactly one output and that the result stays within range.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation path</strong></summary>

Source files · [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Set%20Level.applescript) · [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Set%20Level.applescript)

Author credits · Antonio Nunes

Installed file · `Cue/Inspector/Audio Level/Set Level.scpt`

Initializers · `initLevelConfig()`

</details>

## Related scripts

- [Add Cue](/Qlab-Scripts/docs/Add-Cue/) — Create a Fade to change gain over time.
- [Level Normalize](/Qlab-Scripts/docs/Level-Normalize/) — Review normalization options.
- [Apply Cue Template](/Qlab-Scripts/docs/Apply-Cue-Template/) — Apply stored cue settings.

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
