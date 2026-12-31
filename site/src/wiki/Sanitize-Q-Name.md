---
title: "Sanitize Q Name"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Sanitize Q Name

Turn file-derived cue labels into readable names.

## 🚀 Quick start

**Selection** — Cues with a display name. Start with a copy named **01_RAIN__LOOP.wav**.

> [!WARNING]
> Leave optional renumbering off when another system depends on cue numbers.

1. Apply the settings below and run **Sanitize Q Name**.
2. Check the resulting name and number.

**Expected result**

The example becomes **Rain Loop** and retains its cue number.

## How it works

The script removes recognized trailing extensions and replaces underscores with spaces. The optional formatting pass capitalizes each word. A separate renumbering step can add prefixes and suffixes.

## 🧪 Examples and configuration

### Clean names without renumbering

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Sanitize Q Name**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set FORBIDDEN_EXTENSIONS to {".wav", ".mp3", ".mp4"}
set REMOVE_DOUBLE_SPACES to true
set REMOVE_LEADING_NUMBERS to true
set NORMALIZE_TO_LOWER to true
set ADD_PREFIX_SUFFIX to false
```

To preserve capitalization such as **DJ**, set `NORMALIZE_TO_LOWER` to `false`. Keep `ADD_PREFIX_SUFFIX` off to skip the renumbering step. If enabled, `APPLY_TO` chooses `"q name"` or `"q number"`.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Sanitize Q Name](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Sanitize%20Q%20Name.applescript)

## Troubleshooting

**An extension remains.** Check that the suffix includes its leading dot and occurs at the end of the display name.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Sanitize Q Name](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Sanitize%20Q%20Name.applescript) | QLab 4 | `Tools/Sanitize Q Name.scpt` |
| [Sanitize Q Name](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Sanitize%20Q%20Name.applescript) | QLab 5 | `Tools/Sanitize Q Name.scpt` |

Credits · Antonio Nunes / Based on Sam Schloegel's work

</details>

## Related scripts

[Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) · [Clean or Reset Cue Name](/Qlab-Scripts/docs/Clean-or-Reset-Cue-Name/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/) · [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/) · [Renumber select cues](/Qlab-Scripts/docs/Renumber-select-cues/) · [SET COLOR BY TYPE](/Qlab-Scripts/docs/SET-COLOR-BY-TYPE/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/) · [Speaker Polarity Check](/Qlab-Scripts/docs/Speaker-Polarity-Check/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
