---
title: "Show Logger"
type: script
category: Tools
status: in-review
tags: [qlab, script, tools]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Tools](/Qlab-Scripts/docs/Scripts/#tools)

# 🛠️ Show Logger

Record a rehearsal, compare scene timings and investigate a missed cue without replaying media.

## 🚀 Quick start

**Selection** — A saved QLab 4.7 or QLab 5 workspace. Install the matching runtime and enable local OSC View access.

> [!WARNING]
> Reports can contain workspace details and private session notes. Review them before sharing.

1. Save the workspace in QLab 4.7 or QLab 5. Enable OSC View access on the local Mac. The recorder connects to `127.0.0.1` over TCP port `53000`. Check that Python 3.9 or later is available.
2. Choose one installation method. With [Manager](/Qlab-Scripts/docs/Manager/), install the runtime for your QLab version from the complete repository. For a standalone QLab 5 installation, use `Tools/QLabLogger/Instalar.command`. Keep managed installations under Manager. For the QLab 5 helper, with the intended workspace in front, run `Configurar Workspace.command` from the Logger folder once. It creates the **Show Logger** list and preserves an existing list of that name.
3. Run **Show Logger - Start**. During rehearsal, trigger a known cue and run **Report**. Check for the GO and the expected cue activity. A connection alone only confirms communication.
4. Run **Marker** at a scene change. Use **Status** to update the session summary. Run **Stop** and wait for the final HTML and timing CSV in **Show Logs** beside the saved project.
5. Open the HTML. Replay starts paused. Press **K** to play, then click **Sequence** to open **Timeline** to inspect the underlying events.

**Expected result**

The HTML report and timing CSV appear in **Show Logs** beside the project after finalization. Verify a recorded event, not just the connection.

## How it works

The recorder follows one workspace by UUID. HTML replay displays recorded events without sending commands to QLab.

## 🧪 Examples and configuration

### Time a scene with two markers

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Show Logger - Marker**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set LOG_ACTION to "marker"
set LOG_LABEL to "Act 1 START"
```

Use **Show Logger - Marker**. Duplicate the configured Recall and change the second label to `"Act 1 END"`. Trigger the pair at the scene boundaries, then generate a report. Compare the measured section across runs.

**Status writes to the workspace.** It locates the group by cue number `LOG.History` even if you move or rename it. Keep that number unique. If the group is missing, Status creates it in **Script Files**, creating the list if necessary. Avoid duplicate lists with that name. Repeated updates reuse the session Memo and leave the Status cue name intact. The separate [Show Selection](/Qlab-Scripts/docs/Show-Selection/) tool uses `CAST.Current` for Current Cast.

A Memo title shows `YY/MM/DD - HH:MM:SS` with duration rounded up. Report rows retain milliseconds. Use **SHOW START** and **SHOW END** to measure the performance within a longer recording. Pair **Act 1 START** with **Act 1 END** to measure that section. Reuse labels across runs to compare splits. A missing matching start leaves the duration unknown.

### Terminal alternative

For a session without operator cues, open `Tools/QLabLogger/Iniciar.command`, select the workspace and type a note followed by Return to add a marker. Verify that a test cue produces start and stop events. Press Control+C to finish. Look in **Show Logs** beside the project, or `~/Documents/QLab Logs` if that destination is unavailable. For a protected workspace, run the following from the tool directory and enter the passcode at the hidden prompt.

```sh
python3 Engine/logger.py --workspace UUID --passcode
```

For optional MIDI capture, list inputs with `swift Native/midi.swift` and pass the chosen index to the recorder with `--midi 0` for the first input.

## Review the recording

The main button reads **Sequence** in Replay and **Events** in the detailed Timeline. Click it to switch views. Its **Timeline** tab follows the filtered sequence in time order. **Triggers** isolates recorded actions such as GO, trigger messages and eligible control cues when available. A trigger alone cannot establish who pressed a button. **Workspace** shows the saved cue hierarchy when available.

![Replay with the second GO and active audio in the example session](/Qlab-Scripts/wiki/Imagens/Screenshots/show-logger-replay.png)

### Timeline and Events

The **Timeline** heading above **Events** identifies the detailed table. Read the event number, local 24-hour clock, elapsed time, source, event, cue and details together. A GO can start a control cue that targets an Audio cue. Look for the Audio cue’s own `cue/start` and `cue/stop` to check its reported activity. A playhead change only tells you where the next cue was positioned. Dimmed cues indicate a disarmed state. Older marker associations labelled probable are estimates.

![Timeline with the Events button and chronological cue activity](/Qlab-Scripts/wiki/Imagens/Screenshots/show-logger-timeline.png)

| Preset | Use it to inspect |
|---|---|
| Essential | Show milestones, key actions and Wait starts and stops |
| Media | Media activity and targets |
| Controls | Cues and commands that operate the show |
| Diagnostics | Recorder health and connection events |
| All | The complete event stream, including technical messages |

Both views share filters and compact mode. Narrow a preset by source, event, cue type or search text. The browser remembers choices per preset where local storage is available. Click the **Events** count to return to All. The count shows all matching events immediately, even while the table loads rows in batches. Compact mode keeps rows at a fixed height and hides extra controls. Restore controls to expand selected text or choose a workspace list manually.

### Navigation

| Gesture | Detailed Timeline | Replay |
|---|---|---|
| ← / → | Previous or next pin, including panic and failure pins | Previous or next GO |
| ↑ / ↓ | Step through visible rows | Step through individual entries |
| Space or K | — | Play or pause |
| J / L | — | Back or forward two seconds |
| Shift + ← / → | — | Decrease or increase speed |
| Shift-drag on the slider | Select a time range | Select a time range |
| Shift + Option-drag | Snap the selection to events | Move slowly for precise positioning |
| Shift-double-click the slider | Clear the range | Clear the range |

Hover over nearby pins to choose one by name and time. Double-click the slider or session duration to enter elapsed or local time within the displayed limits. Scrubbing during playback resumes when you release the slider. Scrubbing while paused keeps Replay paused.

In the detailed table, Shift-click or drag to select a range and Command-click to toggle individual rows. Command+A selects visible rows. Escape clears selection while keeping the current time. Command+Z undoes filter and selection changes. Shift+Command+Z redoes them.

### Read Workspace

The GO and PANIC counters follow recorded actions. The sidebar tracks active and recently stopped audio. **◆ Playhead** identifies the last reported position, **GO** marks the last GO and **▶** shows activity. If no position was recorded, the playhead may be unknown. Auto follows the relevant cue list. Use the list menu to inspect a different list.

Read number, type, cue, target, pre-wait, duration, post-wait and continue in cue order. Indentation shows group membership. Cue colors and disarmed shading reflect the saved version. A down arrow means auto-continue and a flagged arrow means auto-follow. An approximate duration carries ≈, infinite playback uses ∞ and unavailable values use a dash.

### Group cues

![Five group modes with their child cues, saved targets and playhead in a demo workspace](/Qlab-Scripts/wiki/Imagens/Screenshots/show-logger-workspace.png)

Click a Group row to collapse or expand its children. With the row focused, use Return or Space. The outline encloses the whole group. **Continue** shows the saved group mode alongside any continuation arrow. **Target** stays available for cue and file references. Compare the two blue groups in the example.

| Mode | Outline | What happens on GO |
|---|---|---|
| Timeline | Green, square | Children start together, subject to their waits. |
| Playlist | Orange, square | Children play in sequence according to playlist settings. |
| Start first and enter | Blue, rounded | The first child starts and the playhead moves into the group. |
| Start first | Blue, square | The first child starts and the playhead moves past the group. |
| Start random | Purple, square | QLab chooses a child at random. |

Replay follows recorded events. It does not run playlist logic or draw a new random choice. See the [QLab Group cue reference](https://qlab.app/docs/v5/fundamentals/group-cues/).

Older reports may lack group modes. **Mode unknown** preserves that uncertainty. In reconstructed archives, **≈** before a mode indicates matching values for the same cue ID in surrounding saves. A change between those saves remains possible.

**Only saved changes are available.** Hover over the workspace UUID to check the source and timestamp. At final export the logger reads compatible saved projects and backups offline. It checks **Backups** and the project’s **… backups** folder for matching workspace IDs. It uses the latest eligible version at or before session start and eligible revisions during the session. File modification times approximate when changes took effect. Unsaved edits and missing playhead events cannot be recovered. Two recordings of one show can therefore display different cue lists.

Use the matching QLab 4.7 or QLab 5 runtime for live capture. To rebuild a report from an archived SQLite recording, supply a matching saved QLab 3, 4 or 5 project explicitly. Preserve the original report before re-exporting.

```sh
python3 Engine/logger.py --export "/path/to/session.sqlite" --workspace-file "/path/to/show.qlab5"
```

## Investigate an interruption

Click **Failures** to isolate flagged entries. Hover over the counter for queue, startup and write timings. Red bands mark interruption intervals and cannot be dragged. Replay dims and shows a striped warning with a question mark while the recorded state is uncertain.

| Evidence | What to check next |
|---|---|
| gap or offline | Locate the last response and the next connection. A gap alone cannot establish a QLab crash. |
| overflow | Check for dropped records. Treat event counts in that interval as incomplete. |
| denied or failed operation | Read the event details and check the permission or operation named there. |
| media_skipped, media_timeout or media_pending | Check whether target metadata was available. Confirm playback separately using cue events. |
| PANIC | Inspect the action and following stops. PANIC can be intentional. |

For a reproducible test, record the QLab and macOS versions, expected result, observed symptom, elapsed time and nearest marker. Switch to **All** and save the rows immediately before and after the incident. Keep the original recording for comparison.

When a stop has a matching start, the detailed Timeline shows the elapsed interval and starting row number. This interval includes any pauses. Use Controls or All to inspect non-media cues. A stop alone does not distinguish a natural end from a manual interruption.

## History and exports

Click **QLab Show Logger** in the breadcrumb for local history grouped by project. Click the project name for that show’s recordings. History displays a failure count only when positive. The UUID link can open the project through the installed launcher. **Opening a workspace may automatically trigger cues.** Check the path before confirming or press Escape to cancel.

Hold a history entry to start selecting, then drag across entries. Shift-click selects a range and Command-click toggles entries. Use Command+A or the select-all control for the whole list. Escape clears selection. The export toolbar stays available briefly after deselection. Choose **Combined** for one output or **Individual** for separate sessions.

Use **Export** in a session to choose the data you need. Timing CSV summarizes splits. Full CSV preserves event details, including armed state and inferred associations. A blank armed field means unknown. JSON retains structured data. QLab Media Log estimates media use from recorded activity.

### Session notes

Run **Show Logger - Stop** outside Show Mode. Once recording and export finish, the launcher offers **Save** or **Skip**. Escape skips the note. Show Mode always suppresses this prompt. To disable it elsewhere, set `ASK_FOR_NOTES` to `false` in `~/Library/Application Support/QLab Show Logger/exports.json`. This setting defaults to true.

Use the speech bubble in Replay, Timeline or history to read a note. **Edit in database** opens the native editor on the recording Mac. Save up to 3,000 characters or clear the text and save to delete it. Reload the HTML after saving. Previous browser-only notes appear as drafts in their original browser. Copy them into the native editor to transfer them.

The internal SQLite recording stores the note separately from events. Saving also updates the matching HTML and existing SQLite export. Copy the refreshed HTML for offline reading on another computer. Previously shared copies do not update automatically. Re-export from SQLite to produce a fresh report if a destination was offline.

**Privacy** — The HTML and SQLite contain the saved note even when the PDF option is off. Check its contents before sharing.

### Production PDF

Open **Export**, choose all events, current filters or selected rows, then add optional production notes. Click **Print / Save PDF** and choose **Save as PDF** in the print dialog. Turn off browser headers and footers to omit the local path. PDF-only production notes stay in this tab and are lost on reload. Counts and markers follow the selected scope. Recorder health and interruption lengths describe the entire session.

The runtime lives in `~/Library/Application Support/QLab Show Logger/`. Set `EXPORT_SQLITE` or `EXPORT_JSONL` to true in `exports.json` before Report or Stop for additional copies. Internal SQLite recordings remain under `Sessions/<UUID>/Recordings` for recovery even when SQLite export is off.

Review files before sharing. Reports may contain local paths, identifiers, operator notes and saved cues that never ran. The visual replay does not require the original media.


## 🔗 Recall presets

| Recall | Action | Execution mode | Preset settings |
| --- | --- | --- | --- |
| [Show Logger - Create Marks](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Logger%20-%20Create%20Marks.applescript) | Create numbered markers or timed pairs. | Edit Mode only | `LOG_ACTION="create_marks"`<br>`LOG_LABEL=""` |
| [Show Logger - Marker](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Logger%20-%20Marker.applescript) | Insert a named event. | Edit or Show Mode | `LOG_ACTION="marker"`<br>`LOG_LABEL="Marcador"` |
| [Show Logger - Report](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Logger%20-%20Report.applescript) | Preview or export a recording. | Edit or Show Mode | `LOG_ACTION="report"`<br>`LOG_LABEL=""` |
| [Show Logger - Start](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Logger%20-%20Start.applescript) | Begin recording. | Edit or Show Mode | `LOG_ACTION="start"`<br>`LOG_LABEL=""` |
| [Show Logger - Status](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Logger%20-%20Status.applescript) | Refresh session Memos. | Edit or Show Mode | `LOG_ACTION="status"`<br>`LOG_LABEL=""` |
| [Show Logger - Stop](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Logger%20-%20Stop.applescript) | Finalize the session and write reports. | Edit or Show Mode | `LOG_ACTION="stop"`<br>`LOG_LABEL=""` |

## Troubleshooting

**The report contains no cue events.** Check the selected UUID, OSC View access and the runtime for the active QLab version. Test a known GO before recording a full rehearsal.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Show Logger](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Show%20Logger.applescript) | QLab 4.7+ | `Tools/Show Logger.scpt` |
| [Show Logger](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Show%20Logger.applescript) | QLab 5 | `Tools/Show Logger.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Show Selection](/Qlab-Scripts/docs/Show-Selection/) · [Show Mode](/Qlab-Scripts/docs/Show-Mode/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
