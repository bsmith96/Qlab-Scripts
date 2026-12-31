---
title: "Set Color"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Set Color

Choose a color for several cues or the current cue list.

## 🚀 Quick start

**Selection** — Select cues to color them. With an empty selection the current list is the target.

> [!WARNING]
> Use `EXTENDED_COLORS` for the expanded palette. Check available colors on each QLab version.

1. Select two rehearsal cues.
2. Trigger **Set color**, choose a color and compare their labels.

**Expected result**

The selected cues share the chosen color. Other cues keep their labels.

![Set Color in use](/Qlab-Scripts/wiki/Imagens/Captura%20de%20Tela%202026-12-31%20a%CC%80s%2000.02.49.png)

## How it works

The picker uses the palette supported by the current version. The empty-selection fallback can affect the list itself.

## 🧪 Examples and configuration

### Use the standard palette

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Set color**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set EXTENDED_COLORS to false
```

Run the copy and choose a basic color. To test the expanded palette, set `EXTENDED_COLORS` to `true` and compare the choices on the playback Mac.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Set color](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20color.applescript)

## Troubleshooting

**The list changed color.** Check that the cues are selected when the Recall runs. Restore the list color with an empty selection.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Set Color](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Set%20Color.applescript) | QLab 4 | `Cue/Inspector/Basics/Set Color.scpt` |
| [Set Color](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Set%20Color.applescript) | QLab 5 | `Cue/Inspector/Basics/Set Color.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[QLab Multi Toggle](/Qlab-Scripts/docs/QLab-Multi-Toggle/) · [Re-Target Files](/Qlab-Scripts/docs/Re-Target-Files/) · [Reveal target audio file in finder](/Qlab-Scripts/docs/Reveal-target-audio-file-in-finder/) · [Skip Disarmed Cues](/Qlab-Scripts/docs/Skip-Disarmed-Cues/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
