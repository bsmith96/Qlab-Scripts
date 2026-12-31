---
title: "Apply Cue Template"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Apply Cue Template

Copy a routing template to multiple cues while controlling which levels change.

## 🚀 Quick start

**Selection** — Audio, Video or Mic cues in Edit Mode.

> [!WARNING]
> Mute outputs before changing routing. Check the destination patch after applying a template.

1. In **Script Files**, create a unique **Output channel count** Memo with the number of outputs in Notes.
2. Put a compatible template in **Routing templates**.
3. Select a destination cue, run **Apply Cue Template** and choose a template and routing mode.

**Expected result**

The destination matrix reflects the selected routing mode. Check the master and output assignments before playback.

![Applying a template to a selected cue](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Apply%20template.gif)

## How it works

Template groups can be nested. For example, **PA / Stereo** and **Monitors / Stereo** identify different templates. Full paths must be unique. Only the final name determines the ` (Mono)` convention.

## 🧪 Examples and configuration

### Copy routing while retaining the master

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Apply Cue Template**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set TARGET_LIST_NAME to "Script Files"
set TEMPLATE_GROUP_NAME to "Routing templates"
set TEMPLATE_POPUP to false
set ROUTING_MODE to "skip_master"
set AUTO_ADAPT_ROUTING to false
```

Leave exactly one eligible template in the group and its subgroups. Choose a destination with matching inputs and a different master. Run the copy and compare the [audio matrix](/Qlab-Scripts/docs/Recalls/#audio-matrix). The master should keep its original value. Other modes include `all`, `skip_outputs`, `skip_inputs_master` and `skip_crosspoints`. Review `PRESERVE_INPUT_LEVELS` and `COPY_GANGS` before a batch change.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Apply Cue Template](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Apply%20Cue%20Template.applescript)

Preset settings

- `TARGET_LIST_NAME` = `"Script Files"`
- `TEMPLATE_GROUP_NAME` = `"Routing templates"`

## Troubleshooting

**The script cannot choose a template.** Check the output count, list name and full template paths. Enable the template popup when multiple choices are intentional.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Apply Cue Template](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Apply%20Cue%20Template.applescript) | QLab 4 | `Cue/Inspector/Audio Level/Apply Cue Template.scpt` |
| [Apply Cue Template](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Apply%20Cue%20Template.applescript) | QLab 5 | `Cue/Inspector/Audio Level/Apply Cue Template.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Set Level](/Qlab-Scripts/docs/Set-Level/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
