---
title: "Record Logic"
type: script
category: Control
status: in-review
tags: [qlab, script, control]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Control](/Qlab-Scripts/docs/Scripts/#control)

# 🎛️ Record Logic

Send the record shortcut to Logic Pro and return focus to QLab.

## 🚀 Quick start

**Selection** — No QLab selection. Use a test Logic project with the intended input and track armed.

> [!WARNING]
> This sends a keyboard shortcut. Verify focus and Accessibility access on the test Mac first.

1. Allow Accessibility and Automation access.
2. Open the Logic project and trigger **Record_logic** once.
3. Inspect the Logic transport.

**Expected result**

Logic receives the record shortcut if its window comes to the front. Confirm recording in Logic before proceeding.

## How it works

The script activates Logic Pro X and sends the R key through System Events. The result depends on Logic’s key commands and transport state.

## 🧪 Examples and configuration

### Verify a recording shortcut

Check that R invokes Record in Logic. Record a short rehearsal take, stop it in Logic and inspect the new region. This Recall has no track selector. Choose the track in Logic.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Record_logic](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Record_logic.applescript)

## Troubleshooting

**Nothing records.** Check focus, key assignments, the record-enabled track and input permissions. Avoid repeated triggers while troubleshooting.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Record_logic](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Control/Applications/Logic%20Pro/Record_logic.applescript) | QLab 4 | `Control/Applications/Logic Pro/Record_logic.scpt` |
| [Record_logic](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Control/Applications/Logic%20Pro/Record_logic.applescript) | QLab 5 | `Control/Applications/Logic Pro/Record_logic.scpt` |

Credits · Unknown

</details>

## Related scripts

[Media player control](/Qlab-Scripts/docs/Media-player-control/) · [Show Logger](/Qlab-Scripts/docs/Show-Logger/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
