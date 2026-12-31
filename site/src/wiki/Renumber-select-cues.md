---
title: "Renumber select cues"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Renumber select cues

Build a numbered sequence across the selection.

## 🚀 Quick start

**Selection** — Cues in the intended order. Start with ungrouped copies.

> [!WARNING]
> Update external OSC commands and scripts that refer to literal cue numbers.

1. Select three test cues.
2. Run **Renumber Select Cues**.
3. Choose a starting value of 10 and an increment of 10 with the settings below.

**Expected result**

The cue numbers read 10, 20 and 30 when no prefix or suffix is applied.

![Renumber select cues in use](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Gravacao-000020.gif)

## How it works

The script can write either cue numbers or cue names. Group suffixes change how children are numbered. Check external controls that refer to literal numbers.

## 🧪 Examples and configuration

### Leave room between cues

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Renumber Select Cues**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set APPLY_TO to "q number"
set DEFAULT_INCREMENT to 10
set INCREMENT_POPUP to true
set PREFIX_POPUP to false
set SUFFIX_POPUP to false
set USE_GROUP_SUFFIX to false
```

Insert a fourth cue between 10 and 20 and number it 15. If only labels should change, set `APPLY_TO` to `"q name"` in a separate copy.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Renumber Select Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Renumber%20Select%20Cues.applescript)

## Troubleshooting

**Names changed instead of numbers.** Check the destination property and restore the original labels from the rehearsal copy.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Renumber select cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Renumber%20select%20cues.applescript) | QLab 4 | `Tools/Renumber select cues.scpt` |
| [Renumber select cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Renumber%20select%20cues.applescript) | QLab 5 | `Tools/Renumber select cues.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) · [Clean or Reset Cue Name](/Qlab-Scripts/docs/Clean-or-Reset-Cue-Name/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/) · [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/) · [SET COLOR BY TYPE](/Qlab-Scripts/docs/SET-COLOR-BY-TYPE/) · [Sanitize Q Name](/Qlab-Scripts/docs/Sanitize-Q-Name/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/) · [Speaker Polarity Check](/Qlab-Scripts/docs/Speaker-Polarity-Check/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
