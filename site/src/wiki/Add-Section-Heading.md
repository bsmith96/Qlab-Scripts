---
title: "Add Section Heading"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Add Section Heading

Frame a section of the cue list with Memo cues.

## 🚀 Quick start

**Selection** — A contiguous range of cues in one list.

> [!WARNING]
> Check continue modes at both boundaries before using GO.

1. Select three adjacent cues.
2. Trigger **Add Section Heading** with the settings below.
3. Enter **Act II** when prompted.

**Expected result**

Two Memos bracket the selection. QLab 4 appends **(START)** and **(END)** to **Act II**. QLab 5 uses **Act II** for both.

![Add Section Heading in use](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Gravacao-182657.gif)

## How it works

The script records the first and last selected cues before inserting either heading. Check the continue mode at each boundary.

## 🧪 Examples and configuration

### Mark both ends of a scene

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Add Section Heading**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set HEADING_POSITION to "section"
set SECTION_NAME to "Act II"
set MEMO_AUTO_CONTINUE to false
```

Use **before** or **after** in place of **section** for a single Memo. Confirm that the original cues keep their order. Set `MEMO_AUTO_CONTINUE` to `true` only if the headings should advance automatically.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [Add Section Heading](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Section%20Heading.applescript)

## Troubleshooting

**Only one Memo appears.** Check the position setting and remove any leading comment marks from the assignment.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Add Section Heading](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Add%20Section%20Heading.applescript) | QLab 4 | `Tools/Add Section Heading.scpt` |
| [Add Section Heading](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Add%20Section%20Heading.applescript) | QLab 5 | `Tools/Add Section Heading.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Clean or Reset Cue Name](/Qlab-Scripts/docs/Clean-or-Reset-Cue-Name/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/) · [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/) · [Renumber select cues](/Qlab-Scripts/docs/Renumber-select-cues/) · [SET COLOR BY TYPE](/Qlab-Scripts/docs/SET-COLOR-BY-TYPE/) · [Sanitize Q Name](/Qlab-Scripts/docs/Sanitize-Q-Name/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/) · [Speaker Polarity Check](/Qlab-Scripts/docs/Speaker-Polarity-Check/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
