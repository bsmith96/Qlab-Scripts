---
title: Marker Tools
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Marker Tools

Export, import or shift slice markers on an Audio or Video cue. Start with an export so you have a record of the original positions and play counts.

## 🚀 Quick start

**Selection** — Exactly one Audio or Video cue. To export existing markers, choose a cue with slices.

> [!WARNING]
> Import replaces the marker list. Clear removes all markers. Export to a new file before editing. The CSV contains only positions and play counts.

1. In Edit Mode, stop and unload the selected cue. Trigger **Marker Tools**.
2. Choose **Export CSV**. CSV operations require Python 3 to run `ShowControl.py`.
3. Save to a new file and open it in a text editor.

**Expected result**

The first line reads `ms,playCount`. Each marker has one row with its time in milliseconds and its play count. Export leaves the cue unchanged.

## How it works

For marker edits, review the cue name and the old and new marker counts before choosing **Apply**. The script checks the workspace, selection, cue state, time range, rate and original markers again before writing.

## 🧪 Examples and configuration

### Move every marker 250 ms later

On a rehearsal copy, select a cue with markers and trigger **Marker Tools**. Choose **Offset**, enter `250` in **Offset (ms)**, review the marker count and click **Apply**. A marker at 1,000 ms moves to 1,250 ms. The play count stays the same. All positions must remain inside the cue.

### Import two markers

Use up to 2,000 markers. Enter positive integer milliseconds in strictly increasing order, after the cue start and before its end. Use a positive integer for the play count or `-1` for infinite looping.

Use a cue that starts at zero and ends after 3.5 seconds. Save the following text as a CSV file, choose **Import CSV** and select the file.

```csv
ms,playCount
1000,1
3500,2
```

After applying, verify the markers at 1.0 and 3.5 seconds with play counts of one and two.

### Create a reference timeline

Use the two markers from the import example and set the cue’s playback rate to 1. Choose **Markers to Memos**, replace `Mark` with `Verse` in **Memo prefix** and click **Apply** after reviewing the operation. Check the disarmed timeline for **Verse 1** and **Verse 2** at 1.0 and 3.5 seconds relative to the cue start.

## 🔗 Recall and actions

One [Marker Tools](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Marker%20Tools.applescript) Recall opens a menu.

| Action | Result |
|---|---|
| **Export CSV** | Save positions and play counts. |
| **Import CSV** | Replace the current markers from a file. |
| **Offset** | Shift all markers by a signed number of milliseconds. |
| **Clear** | Remove all markers after confirmation. |
| **Beat Grid** | Open [Devamp Beat Grid](/Qlab-Scripts/docs/Devamp-Beat-Grid/). |
| **Markers to Memos** | Create a disarmed reference timeline. This requires existing markers and a playback rate of 1. |

## Troubleshooting

- **An offset is rejected.** Check the first and last shifted times against the cue boundaries.
- **The cue changed.** Select the original cue, stop and unload it, then run the Recall again. Keep the same workspace in front until you finish.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation path</strong></summary>

Source files · [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Marker%20Tools.applescript) · [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Marker%20Tools.applescript)

Author credits · Antonio Nunes

Installed file · `Tools/Marker Tools.scpt`

</details>

## Related scripts

- [Devamp Beat Grid](/Qlab-Scripts/docs/Devamp-Beat-Grid/) — Work with a beat grid.
- [Loop Cue](/Qlab-Scripts/docs/Loop-Cue/) — Review loop behavior.

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
