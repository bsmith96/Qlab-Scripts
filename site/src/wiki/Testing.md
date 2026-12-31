---
title: "Testing"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 🧪 Test before deployment

Use a saved duplicate, copied media and isolated outputs. Record macOS, QLab major and build, Utilities version, source revision and invocation method.

| Test | Expected evidence |
|---|---|
| Compile from a clean source | Intended files appear in the plan. No hidden dependency failures |
| Empty, single, multiple and mixed selection | Supported cases produce the documented count. Invalid cases leave unrelated cues untouched |
| Cancel each dialog | No unintended edits or playback |
| Switch focus with two projects open | Operation stays with the captured workspace or stops safely |
| Edit and Show Mode | Results match the preset policy |
| Trigger a Recall by keyboard | The selected list and intended target stay in focus. Check for shortcuts that also switch lists |
| Run twice | Repeats, toggles or skips as documented |
| Save, reopen and inspect | Targets, Notes, patches and triggers remain valid |
| Update a customized Recall | Protect and Ignore behave as documented. Check the prior source in the backup |

For every supported major, record **passed**, **failed** or **not tested** separately. A successful compile alone is insufficient for a Stable label.

[Build checks](/Qlab-Scripts/docs/Building/) · [Report results](/Qlab-Scripts/docs/Contributing/)
