---
title: "Skip Disarmed Cues"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Skip Disarmed Cues

Send GO and advance past disarmed cues in the current list.

## 🚀 Quick start

**Selection** — The active cue list and playback position. For the first test link selection to playback.

> [!WARNING]
> This sends GO. The playhead can differ from the current selection. Avoid a second binding that also sends GO.

1. Place an armed Memo, a disarmed Memo and another armed Memo in a test list.
2. Set the playhead on the first.
3. Trigger **Skip Disarmed Cues** once.

**Expected result**

The first Memo runs. The traversal skips the disarmed Memo and stops at the next armed entry.

## How it works

QLab 4 moves the selection after GO. QLab 5 reads and moves the playback position directly. With independent selection, the highlighted cue and playhead can differ.

## 🧪 Examples and configuration

### Check an independent playhead

In a rehearsal copy unlink selection and playback. Repeat the three-Memo test and compare both indicators. In QLab 4 restore linked selection before relying on the next GO.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [Skip Disarmed Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Skip%20Disarmed%20Cues.applescript)

## Troubleshooting

**Two cues run unexpectedly.** Remove any duplicate GO binding from the trigger and check auto-continue and auto-follow settings.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Skip Disarmed Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Skip%20Disarmed%20Cues.applescript) | QLab 4 | `Cue/Inspector/Basics/Skip Disarmed Cues.scpt` |
| [Skip Disarmed Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Skip%20Disarmed%20Cues.applescript) | QLab 5 | `Cue/Inspector/Basics/Skip Disarmed Cues.scpt` |

Credits · Mic Pool / Refactored by Antonio Nunes

</details>

## Related scripts

[QLab Multi Toggle](/Qlab-Scripts/docs/QLab-Multi-Toggle/) · [Re-Target Files](/Qlab-Scripts/docs/Re-Target-Files/) · [Reveal target audio file in finder](/Qlab-Scripts/docs/Reveal-target-audio-file-in-finder/) · [Set Color](/Qlab-Scripts/docs/Set-Color/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
