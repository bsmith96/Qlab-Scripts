---
title: "Show Mode"
type: script
category: View
status: in-review
tags: [qlab, script, view]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [View](/Qlab-Scripts/docs/Scripts/#view)

# 👁️ Show Mode

Switch between Edit Mode and Show Mode with an optional preflight review.

## 🚀 Quick start

**Selection** — The front workspace. No cue selection is required.

> [!WARNING]
> The mode switch bypasses the usual execution policy so that you can return to Edit Mode.

1. Stop rehearsal playback.
2. From Edit Mode run **Show Mode**, review the checks and confirm entry.
3. Run it again to return to editing.

**Expected result**

The workspace enters Show Mode after confirmation and returns to Edit Mode without another preflight.

## How it works

The mode switch bypasses the normal execution policy so you can return to editing. Both versions can report broken and disarmed cues. QLab 5 adds patch information when available.

## 🧪 Examples and configuration

### Review the show before entry

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Show Mode**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set SHOW_MODE_CHECK to true
```

In the preflight dialog press Escape to cancel or Return to confirm. In QLab 5 compare live and saved levels, mutes and routing with the **Output channel count** Memo. Verify sound at the desk. Setting the flag to false skips preflight.

## 🔗 Recall

[Show Mode](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Mode.applescript) can switch back to Edit Mode while the workspace is in Show Mode.

## Troubleshooting

**QLab 5 levels are unavailable.** Check ShowControl.py, Python 3 and local OSC TCP port 53000. Verify levels manually. The separate playhead command uses local UDP port 53535.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Show Mode](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Show%20Mode.applescript) | QLab 4.7+ | `View/Show Mode.scpt` |
| [Show Mode](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Show%20Mode.applescript) | QLab 5 | `View/Show Mode.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Jump to End](/Qlab-Scripts/docs/Jump-to-End/) · [Navigate Cues](/Qlab-Scripts/docs/Navigate-Cues/) · [Switch List Cue](/Qlab-Scripts/docs/Switch-List-Cue/) · [Undo Go](/Qlab-Scripts/docs/Undo-Go/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
