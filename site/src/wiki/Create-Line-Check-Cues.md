---
title: "Create Line Check Cues"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Create Line Check Cues

Build a line check sequence from the configured output names.

## 🚀 Quick start

**Selection** — A saved test workspace. For audio mode, select an Audio or Video cue or a cue that directly targets one. Speech uses generated files.

> [!WARNING]
> Check the test level and stop action before unmuting. Never assume the patch matches the venue.

1. Mute the outputs.
2. Check the output names below.
3. Trigger **Create Line Check Cues** and choose the advance and fade options when prompted.
4. Inspect the group before unmuting.

**Expected result**

The group contains a sequence for the configured channels. Check the first and last routes against the patch.

![Creating a set of line check cues](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Check%20line.gif)

## How it works

Enter comma-separated names such as `Left,Right` in the Notes of **Output channel names** in **Script Files**. Both implementations initialize the output and sub levels to 0. The code that reads level Memos is commented out. Audio mode builds controls and fades. Speech mode generates channel announcements.

## 🧪 Examples and configuration

### Adjust the pace of a check

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Create Line Check Cues**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set SOUNDCHECK_MODE to "audio"
set TARGET_LIST_NAME to ""
set LINE_CHECK_POPUP to true
set FADE_DURATION to 1
set FOLLOW_WAIT to 2
```

Choose automatic advance for a test with two outputs. Inspect the one-second fades and two-second advance setting. Verify the stop action and the actual routing at the desk before playback.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Create Line Check Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Create%20Line%20Check%20Cues.applescript)

Preset settings

- `FADE_DURATION` = `1`
- `FOLLOW_WAIT` = `2`

## Troubleshooting

**No sequence appears.** Check the channel names Memo, destination list and selected source media.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Create Line Check Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Create%20Line%20Check%20Cues.applescript) | QLab 4 | `Tools/Create Line Check Cues.scpt` |
| [Create Line Check Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Create%20Line%20Check%20Cues.applescript) | QLab 5 | `Tools/Create Line Check Cues.scpt` |

Credits · Antonio Nunes / Based on Ben Smith & Rich Walsh

</details>

## Related scripts

[Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) · [Clean or Reset Cue Name](/Qlab-Scripts/docs/Clean-or-Reset-Cue-Name/) · [Move to Cut List](/Qlab-Scripts/docs/Move-to-Cut-List/) · [Renumber select cues](/Qlab-Scripts/docs/Renumber-select-cues/) · [SET COLOR BY TYPE](/Qlab-Scripts/docs/SET-COLOR-BY-TYPE/) · [Sanitize Q Name](/Qlab-Scripts/docs/Sanitize-Q-Name/) · [Show Selection](/Qlab-Scripts/docs/Show-Selection/) · [Speaker Polarity Check](/Qlab-Scripts/docs/Speaker-Polarity-Check/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
