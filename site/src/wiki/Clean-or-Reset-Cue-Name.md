---
title: "Clean or Reset Cue Name"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Clean or Reset Cue Name

Clean invalid characters and restore QLab’s default name when a label is unusable.

## 🚀 Quick start

**Selection** — One or more cues with editable names.

> [!WARNING]
> Reset can discard intentional labels. For file extensions use Sanitize Q Name.

1. Duplicate two Audio cues.
2. Name one **Rain/Close** and the other **?**.
3. Run **Clean or Reset Cue Name**.

**Expected result**

The slash becomes a space and the one-character label falls back to the default name.

## How it works

The script evaluates each name automatically. It replaces forbidden characters and checks for empty or unusable results. Save meaningful short labels first.

## 🧪 Examples and configuration

### Keep meaningful short labels

Test a two-character abbreviation alongside a single letter. The installed script uses `MIN_VALID_LENGTH` of 2. Exclude intentional one-letter names from the selection. The replacement character and minimum length are implementation properties, outside the Recall.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Clean or Reset Cue Name](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Clean%20or%20Reset%20Cue%20Name.applescript)

## Troubleshooting

**A label disappeared.** Compare it with the default name. Use **Sanitize Q Name** for file extensions and underscores.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Clean or Reset Cue Name](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Clean%20or%20Reset%20Cue%20Name.applescript) | QLab 4 | `Tools/Clean or Reset Cue Name.scpt` |
| [Clean or Reset Cue Name](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Clean%20or%20Reset%20Cue%20Name.applescript) | QLab 5 | `Tools/Clean or Reset Cue Name.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/) · [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/) · [Renumber select cues](/Qlab-Scripts/docs/Renumber-select-cues/) · [SET COLOR BY TYPE](/Qlab-Scripts/docs/SET-COLOR-BY-TYPE/) · [Sanitize Q Name](/Qlab-Scripts/docs/Sanitize-Q-Name/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/) · [Speaker Polarity Check](/Qlab-Scripts/docs/Speaker-Polarity-Check/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
