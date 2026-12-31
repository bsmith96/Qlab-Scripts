---
title: "Move to Cut List"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Move to Cut List

Move cues out of a running order and restore them later.

## 🚀 Quick start

**Selection** — One or more cues in their original list, or previously moved cues in the cut list.

> [!WARNING]
> Keep the `ORIG_` fields in Notes. Verify the original list, number and triggers after restoration.

1. In a duplicate workspace select a numbered cue between two known neighbors.
2. Run **Move to Cut List**.
3. Find the cue in **Cut List** and inspect Notes.

**Expected result**

The cue moves to the cut list with restoration data in its Notes.

![Move to Cut List in use](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Gravacao-231010.gif)

## How it works

The script records the original list, parent and neighboring cues. Preserve `ORIG_` fields, including the stored armed and trigger states.

## 🧪 Examples and configuration

### Use a dedicated list for rehearsal cuts

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Move to Cut List**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set TARGET_LIST_NAME to "Rehearsal cuts"
set COLOR_NAME to "red"
```

Use the same configured Recall to move and restore a test cue. Select the moved cue in **Rehearsal cuts** and run it again. Check the original list, number, group and triggers. Restoration uses the following sibling, preceding sibling or stored index.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Move to Cut List](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Move%20to%20Cut%20List.applescript)

Preset settings

- `TARGET_LIST_NAME` = `"Cut List"`

## Troubleshooting

**A cue stays in the cut list.** Check for a missing parent group or a number already used in the destination. Preserve the original Notes while resolving the conflict.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Move to Cut List](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Move%20to%20Cut%20List.applescript) | QLab 4 | `Tools/Move to Cut List.scpt` |
| [Move to Cut List](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Move%20to%20Cut%20List.applescript) | QLab 5 | `Tools/Move to Cut List.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) · [Clean or Reset Cue Name](/Qlab-Scripts/docs/Clean-or-Reset-Cue-Name/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/) · [Renumber select cues](/Qlab-Scripts/docs/Renumber-select-cues/) · [SET COLOR BY TYPE](/Qlab-Scripts/docs/SET-COLOR-BY-TYPE/) · [Sanitize Q Name](/Qlab-Scripts/docs/Sanitize-Q-Name/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/) · [Speaker Polarity Check](/Qlab-Scripts/docs/Speaker-Polarity-Check/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
