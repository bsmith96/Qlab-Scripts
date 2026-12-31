---
title: "Building"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 🏗️ Build and test Manager

Build Manager from the source directory below. Use a new output path. The interface requires the QLab 5 dictionary at `/Applications/QLab.app`.

The Manager directory name ends with a space. Keep it inside the quotes. From the repository root, inspect `Build.sh` and run the relevant commands.

```sh
cd "Tools/QLab Advanced Scripts Manager /Source"
bash Tests/settings-and-git.sh
bash Tests/source-and-templates.sh
bash Tests/partial-compilation.sh
bash Tests/workspace-versions.sh
bash Build.sh "$(mktemp -d)/QLab Advanced Scripts Manager.app"
```

| File | Responsibility |
|---|---|
| Main Manager AppleScript | AppKit interface, preferences, reviews and workspace edits |
| `ManagerBackend.sh` | Fetch, snapshot, stage, compare, apply, uninstall and rollback |
| `ImportNotes.applescript` | Read metadata through Utilities and return rows to Manager |
| `Build.sh` | Assemble the app and resources |

Use the test scripts for fixture validation. Check the actual app separately against a disposable workspace. Verify the packaged backend matches the reviewed source.
