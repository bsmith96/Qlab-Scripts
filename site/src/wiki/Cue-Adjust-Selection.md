---
title: "Cue Adjust Selection"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Cue Adjust Selection

Change one property across a batch of cues using the adjustment menu.

## 🚀 Quick start

**Selection** — At least one cue. Available properties depend on cue type.

> [!WARNING]
> Text replacement and clearing Notes can remove metadata. Save the original text first.

1. Select two armed test cues.
2. Trigger **Cue Adjust Selection**.
3. Choose **Armed**, then **Disarmed**.
4. Finish the adjustment session.

**Expected result**

Both selected cues are disarmed. Unselected cues retain their state.

## How it works

The menu can apply multiple operations in one session. The all-cues option expands the scope beyond the original selection. Back up Notes before changing text.

## 🧪 Examples and configuration

### Restore the test selection

Keep the same two cues selected. Choose **Armed** and then **Armed** again in the value list. Confirm both states in the Inspector. Use the menu to choose Auto-load or Continue Mode for other edits.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [Cue Adjust Selection](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Cue%20Adjust%20Selection.applescript)

## Troubleshooting

**Unexpected cues changed.** Check whether processing all cues was enabled. Restore the test workspace before continuing.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Cue Adjust Selection](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Cue%20Adjust%20Selection.applescript) | QLab 4 | `Cue/Inspector/Cue Adjust Selection.scpt` |
| [Cue Adjust Selection](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Cue%20Adjust%20Selection.applescript) | QLab 5 | `Cue/Inspector/Cue Adjust Selection.scpt` |

Credits · Unknown

</details>

## Related scripts

[QLab Multi Toggle](/Qlab-Scripts/docs/QLab-Multi-Toggle/) · [Set Color](/Qlab-Scripts/docs/Set-Color/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
