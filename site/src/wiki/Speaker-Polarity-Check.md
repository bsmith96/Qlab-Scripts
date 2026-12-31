---
title: "Speaker Polarity Check"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Speaker Polarity Check

Compare normal and inverted test samples in a prepared QLab 4 workspace.

## 🚀 Quick start

**Selection** — The numbered test cues and **SPC** control in the polarity template. No cue selection is needed.

> [!WARNING]
> This can play test audio. Stop the sample before switching the output path.

1. Mute the outputs and verify routing.
2. Run **Speaker Polarity Check**, choose **80 Hz** and decline inversion.
3. Use **STOP** before switching paths.

**Expected result**

The normal selection addresses cue **n80**. Confirm the intended output before listening at a controlled level.

## How it works

The sample determines the cue number suffix. Normal polarity uses the prefix **n** and inverted polarity uses **i**. The stop option addresses **SPC**.

## 🧪 Examples and configuration

### Compare the same sample twice

Check that **n80** and **i80** exist and share the intended route. Repeat the 80 Hz test with inversion enabled. Verify **i80**, then stop the test.

## 🔗 Recall

Run the QLab 4 implementation directly. The suite does not include a Recall for this script.

## Troubleshooting

**The wrong sample starts.** Check the cue numbers, the **SPC** group and the selected frequency. Stop the test before changing routing.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Speaker Polarity Check](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Speaker%20Polarity%20Check.applescript) | QLab 4 | `Tools/Speaker Polarity Check.scpt` |

Credits · Ben Smith

</details>

## Related scripts

[Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) · [Clean or Reset Cue Name](/Qlab-Scripts/docs/Clean-or-Reset-Cue-Name/) · [Create Line Check Cues](/Qlab-Scripts/docs/Create-Line-Check-Cues/) · [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/) · [Renumber select cues](/Qlab-Scripts/docs/Renumber-select-cues/) · [SET COLOR BY TYPE](/Qlab-Scripts/docs/SET-COLOR-BY-TYPE/) · [Sanitize Q Name](/Qlab-Scripts/docs/Sanitize-Q-Name/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
