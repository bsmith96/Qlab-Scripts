---
title: "QLab Multi Toggle"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 QLab Multi Toggle

Change arm, flag or auto-load states across a selection or search result.

## 🚀 Quick start

**Selection** — One or more cues. QLab 5 also supports Skip If Disarmed.

> [!WARNING]
> Set `MULTITOGGLE_SCOPE_SELECTED_ONLY` to restrict the match. Review mixed states before changing armed status.

1. Select two unflagged test cues.
2. Run **Toggle Flag** with the search popup off.
3. Run it a second time.

**Expected result**

Both cues are flagged on the first pass and cleared on the second.

![Running Multi Toggle on a cue list](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/QLab%20Multi%20Toggle.gif)

## How it works

With relative mode off, any enabled cue makes the entire batch turn off. If all are off, the batch turns on. Relative mode reverses each cue individually.

## 🧪 Examples and configuration

### Invert a mixed selection by number

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Toggle Flag**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set CUE_PROPERTY to "flagged"
set RELATIVE_MODE to true
set MULTITOGGLE_POPUP to true
set MULTITOGGLE_EXACT_MATCH to true
set MULTITOGGLE_SCOPE_SELECTED_ONLY to true
```

Use **Toggle Flag**. Select cues **021** and **022** with opposite flag states. Enter `021,022` in the prompt. Check that the flags swap. Keep leading zeros. A single exact number takes priority over a name search.

### Check the QLab 5 preset

In **Toggle Skip If Disarmed**, the current source reads `EDIT_ONLY to true` without the assignment keyword. Before relying on the restriction, use `set EDIT_ONLY to true` in a test copy and verify the mode. The QLab 4 implementation does not support this property.

## 🔗 Recall presets

| Recall | Action | Execution mode | Preset settings |
| --- | --- | --- | --- |
| [Toggle Arm](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Toggle%20Arm.applescript) | Toggle Arm. | Workspace policy | `CUE_PROPERTY="armed"`<br>`RELATIVE_MODE=false` |
| [Toggle Autoload](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Toggle%20Autoload.applescript) | Toggle Autoload. | Workspace policy | `CUE_PROPERTY="autoload"`<br>`RELATIVE_MODE=false` |
| [Toggle Flag](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Toggle%20Flag.applescript) | Toggle Flag. | Workspace policy | `CUE_PROPERTY="flagged"`<br>`RELATIVE_MODE=false` |
| [Toggle Skip If Disarmed](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Toggle%20Skip%20If%20Disarmed.applescript) | Toggle Skip If Disarmed in QLab 5 only. | Check Edit Mode setting | `CUE_PROPERTY="skipdiarm"`<br>`RELATIVE_MODE=false` |

## Troubleshooting

**The wrong cues match.** Check the selection-only switch and exact matching. Unrestricted searches can affect cues outside the selection.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [QLab Multi Toggle](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/QLab%20Multi%20Toggle.applescript) | QLab 4 | `Cue/Inspector/Basics/QLab Multi Toggle.scpt` |
| [QLab Multi Toggle](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/QLab%20Multi%20Toggle.applescript) | QLab 5 | `Cue/Inspector/Basics/QLab Multi Toggle.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Re-Target Files](/Qlab-Scripts/docs/Re-Target-Files/) · [Reveal target audio file in finder](/Qlab-Scripts/docs/Reveal-target-audio-file-in-finder/) · [Set Color](/Qlab-Scripts/docs/Set-Color/) · [Skip Disarmed Cues](/Qlab-Scripts/docs/Skip-Disarmed-Cues/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
