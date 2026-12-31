---
title: "Switch List Cue"
type: script
category: View
status: in-review
tags: [qlab, script, view]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [View](/Qlab-Scripts/docs/Scripts/#view)

# 👁️ Switch List Cue

Activate a cue list by name or by its position in the workspace.

## 🚀 Quick start

**Selection** — A workspace with multiple lists. No cue selection is required.

> [!WARNING]
> Reordering lists changes indexed destinations. Prefer names for a stable show layout.

1. Note the first two list names.
2. Trigger **Switch List Cue 2**.
3. Confirm the highlighted list and playhead before GO.

**Expected result**

The second list becomes current if it exists.

## How it works

A nonempty list name takes precedence over the one-based index. Numbered Recalls clear the name. Reordering lists changes their destinations.

## 🧪 Examples and configuration

### Keep the destination stable after reordering

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Switch List Cue**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set TARGET_LIST_NAME to "Act II"
set PRESERVE_PLAYHEAD to false
```

Use **Switch List Cue** with a uniquely named **Act II** list. Move the list and test again. For index-based navigation, set `TARGET_LIST_NAME` to `""` and `USER_CUE_LIST_INDEX` to 2.

## 🔗 Recall presets

**Execution mode** — Workspace policy.

| Recall | Action | Preset settings |
| --- | --- | --- |
| [Switch List Cue 1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%201.applescript) | Open list 1. | `TARGET_LIST_NAME=""`<br>`USER_CUE_LIST_INDEX=1` |
| [Switch List Cue 2](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%202.applescript) | Open list 2. | `TARGET_LIST_NAME=""`<br>`USER_CUE_LIST_INDEX=2` |
| [Switch List Cue 3](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%203.applescript) | Open list 3. | `TARGET_LIST_NAME=""`<br>`USER_CUE_LIST_INDEX=3` |
| [Switch List Cue 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%204.applescript) | Open list 4. | `TARGET_LIST_NAME=""`<br>`USER_CUE_LIST_INDEX=4` |
| [Switch List Cue 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%205.applescript) | Open list 5. | `TARGET_LIST_NAME=""`<br>`USER_CUE_LIST_INDEX=5` |
| [Switch List Cue 6](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%206.applescript) | Open list 6. | `TARGET_LIST_NAME=""`<br>`USER_CUE_LIST_INDEX=6` |
| [Switch List Cue 7](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%207.applescript) | Open list 7. | `TARGET_LIST_NAME=""`<br>`USER_CUE_LIST_INDEX=7` |
| [Switch List Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue.applescript) | Choose the destination by name or index. | No explicit overrides |

## Troubleshooting

**The wrong list opens.** Check duplicate names, the assigned index and the current list order.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Switch List Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Switch%20List%20Cue.applescript) | QLab 4 | `View/Switch List Cue.scpt` |
| [Switch List Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Switch%20List%20Cue.applescript) | QLab 5 | `View/Switch List Cue.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Jump to End](/Qlab-Scripts/docs/Jump-to-End/) · [Navigate Cues](/Qlab-Scripts/docs/Navigate-Cues/) · [Show Mode](/Qlab-Scripts/docs/Show-Mode/) · [Undo Go](/Qlab-Scripts/docs/Undo-Go/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
