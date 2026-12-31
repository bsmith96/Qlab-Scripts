---
title: "Architecture"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 🧩 Architecture

- **Repository · Scripts** → Manager
- **Manager** → Applescript Utilities.scpt
- **Manager** → Compiled implementation
- **Manager** → Recall source
- **Recall source** → import Script Cue in a workspace
- **Script Cue in a workspace** → runRecall Applescript Utilities.scpt
- **Applescript Utilities.scpt** → runLinked Compiled implementation
- **Compiled implementation** → QLab workspace by ID

Manager combines common files and one major-version tree. A source such as `Scripts/V5/Cue/Add Cue.applescript` is dispatched as `Cue:Add Cue.scpt` within the selected version. Recall source remains editable.

At entry, Utilities captures a workspace context. A linked call passes it to the implementation, which checks the major, workspace and [execution policy](/Qlab-Scripts/docs/Recalls/#edit-and-show-mode). Use the captured workspace for subsequent actions. A second workspace can gain focus during a dialog.

See [AppleScript Utilities](/Qlab-Scripts/docs/Utilities/), [coding standards](/Qlab-Scripts/docs/Coding-Standards/) and [Manager internals](/Qlab-Scripts/docs/Manager/).
