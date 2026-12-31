---
title: "Set Color by Type"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Set Color by Type

Apply a consistent color scheme to selected cues by type.

## 🚀 Quick start

**Selection** — One or more cues. Test with a Group, an Audio cue and a Memo.

> [!WARNING]
> Existing color conventions may be overwritten. Use Set Color for a manual choice.

1. Select the test cues in Edit Mode.
2. Trigger **SET COLOR BY TYPE**.
3. Inspect their colors in the cue list.

**Expected result**

The Group is green, the Audio cue purple and the Memo yellow.

## How it works

The mapping is defined in the implementation. Common control cues such as Start and Stop use gray. Arm, Disarm and Wait use orange. MIDI and Script cues use blue.

## 🧪 Examples and configuration

### Color a sequence while preserving exceptions

Select just the cues that should inherit the palette. Run the Recall, then use **Set Color** to apply a manual exception. Exclude the exception next time to preserve its color.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [SET COLOR BY TYPE](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/SET%20COLOR%20BY%20TYPE.applescript)

## Troubleshooting

**A custom color was replaced.** Restore the intended color manually. The Recall does not keep a history of earlier colors.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [SET COLOR BY TYPE](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/SET%20COLOR%20BY%20TYPE.applescript) | QLab 4 | `Tools/SET COLOR BY TYPE.scpt` |
| [SET COLOR BY TYPE](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/SET%20COLOR%20BY%20TYPE.applescript) | QLab 5 | `Tools/SET COLOR BY TYPE.scpt` |

Credits · Unknown

</details>

## Related scripts

[Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) · [Clean or Reset Cue Name](/Qlab-Scripts/docs/Clean-or-Reset-Cue-Name/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/) · [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/) · [Renumber select cues](/Qlab-Scripts/docs/Renumber-select-cues/) · [Sanitize Q Name](/Qlab-Scripts/docs/Sanitize-Q-Name/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/) · [Speaker Polarity Check](/Qlab-Scripts/docs/Speaker-Polarity-Check/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
