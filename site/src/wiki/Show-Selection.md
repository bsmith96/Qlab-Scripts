---
title: "Show Selection"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Show Selection

Select a show list or assign cast members to character controls.

## 🚀 Quick start

**Selection** — A configured workspace. List mode needs eligible cue lists. Cast mode uses the show’s character and cast groups.

> [!WARNING]
> Check a representative character before proceeding. Preserve status Notes when editing the template.

1. Use the list-mode copy below in Edit Mode.
2. Trigger **Show Selection** and choose a rehearsal list.
3. Confirm the current list before GO.

**Expected result**

The chosen list becomes current. The supplied cast preset remains available separately.

![Choosing cues in Show Selection](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Show%20Selection.gif)

## How it works

Mode A works with cue lists. Mode B updates control targets for the cast. The supplied Recall uses B and AUTO. Keep **Script Files**, **Show Select**, **Character**, **Cast** and **Current Cast** consistent with the template.

## 🧪 Examples and configuration

### Choose a list manually

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Show Selection**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set SHOW_SEL_MODE to "A"
set RUN_MODE_DEFAULT to "MANUAL"
set SHOW_CUE_INPUT_MODE to "PROMPT"
```

For cast changes switch to `"B"` and try one character. Verify the control target and status Memo. Use `"LIST"` for ShowCuePicker or `"MANUAL"` for cue-number entry where offered. Use `SHOW_EXCLUDED_LISTS` to hide utility lists.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Show Selection](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Selection.applescript)

Preset settings

- `SHOW_SEL_MODE` = `"B"`
- `RUN_MODE_DEFAULT` = `"AUTO"`

## Troubleshooting

**A show or actor is missing.** Check excluded lists, cast entries and schedule matching. Preserve the status Notes and the reserved `CAST.Current` group.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Show Selection](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Show%20Selection.applescript) | QLab 4 | `Tools/Show Selection.scpt` |
| [Show Selection](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Show%20Selection.applescript) | QLab 5 | `Tools/Show Selection.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) · [Clean or Reset Cue Name](/Qlab-Scripts/docs/Clean-or-Reset-Cue-Name/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/) · [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/) · [Renumber select cues](/Qlab-Scripts/docs/Renumber-select-cues/) · [SET COLOR BY TYPE](/Qlab-Scripts/docs/SET-COLOR-BY-TYPE/) · [Sanitize Q Name](/Qlab-Scripts/docs/Sanitize-Q-Name/) · [Speaker Polarity Check](/Qlab-Scripts/docs/Speaker-Polarity-Check/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
