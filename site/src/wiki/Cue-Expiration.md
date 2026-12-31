---
title: "Cue Expiration"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Cue Expiration

Monitor marked cues and test automatic playhead advancement in a rehearsal workspace.

## 🚀 Quick start

**Selection** — One saved workspace in Edit Mode. Update scans cue Notes and targets.

> [!WARNING]
> The supplied Update Recall enables movement. Set the diagnostic flag before the first test.

1. Install the matching monitor and engine with Manager.
2. For QLab 5, enable authorized local OSC TCP access on port 53000.
3. Use the diagnostic settings below before running **Update Cue Expiration**.
4. Check **Cue Expiration Status**, then run **Cue Expiration Stop**.

**Expected result**

The update indexes marked cues in **EXP.CONFIG**. Diagnostic mode observes activity without moving the playhead. Check Status again after Stop.

![Using Cue Expiration in a rehearsal workspace](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Cue%20Expiration.gif)

## How it works

Mark an eligible cue with `EXP:: TRUE` in Notes. Use `EXP:: FALSE` to disable it and rerun Update. Both versions use `exp-engine.pl`. QLab 4.7 uses `Cue Expiration Monitor.scpt` and QLab 5 uses `exp-monitor.pl`. Manager installs them in the version’s Tools folder. Status and Stop call Cue Expiration Control.

## 🧪 Examples and configuration

### Observe a cue without advancing

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Update Cue Expiration**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set EXP_MOVE_PLAYHEAD to false
set TARGET_LIST_NAME to "Script Files"
```

Use **Update Cue Expiration**. The supplied Recall enables movement, so replace the existing true assignment. Compare natural completion with Stop, Reset, Panic, sequences and reconnects in a test list. Rehearse real advancement separately. A stop near the end can resemble completion.

## 🔗 Recall presets

| Recall | Action | Execution mode | Preset settings |
| --- | --- | --- | --- |
| [Update Cue Expiration](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Update%20Cue%20Expiration.applescript) | Rebuild the index and start monitoring. | Edit Mode only | `EXP_MOVE_PLAYHEAD=true`<br>`TARGET_LIST_NAME="Script Files"` |
| [Cue Expiration Status](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Cue%20Expiration%20Status.applescript) | Check the monitor state. | Workspace policy | `EXP_ACTION="status"` |
| [Cue Expiration Stop](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Cue%20Expiration%20Stop.applescript) | Stop monitoring. | Workspace policy | `EXP_ACTION="stop"` |

## Troubleshooting

**The monitor does not start.** Check OSC authorization and the installed runtime. Verify that only one **EXP.CONFIG** Memo exists. Preserve unfamiliar Notes while investigating.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Update Cue Expiration](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Cue%20Expiration/Update%20Cue%20Expiration.applescript) | QLab 4.7+ | `Tools/Update Cue Expiration.scpt` |
| [Update Cue Expiration](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Cue%20Expiration/Update%20Cue%20Expiration.applescript) | QLab 5 | `Tools/Update Cue Expiration.scpt` |
| [Cue Expiration Monitor](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Cue%20Expiration/Cue%20Expiration%20Monitor.applescript) | QLab 4.7+ | `Tools/Cue Expiration Monitor.scpt` |
| [Cue Expiration Monitor](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Cue%20Expiration/Cue%20Expiration%20Monitor.applescript) | QLab 5 | `Tools/Cue Expiration Monitor.scpt` |
| [Cue Expiration Control](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Cue%20Expiration/Cue%20Expiration%20Control.applescript) | QLab 4.7+ | `Tools/Cue Expiration Control.scpt` |
| [Cue Expiration Control](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Cue%20Expiration/Cue%20Expiration%20Control.applescript) | QLab 5 | `Tools/Cue Expiration Control.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Startup Scripts](/Qlab-Scripts/docs/Startup-Scripts/) · [Show Mode](/Qlab-Scripts/docs/Show-Mode/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
