---
title: AutoSave
type: script
category: Files
status: in-review
tags: [qlab, script, files]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Files](/Qlab-Scripts/docs/Scripts/#files)

# 📁 AutoSave

Save the current QLab 4 workspace and create a timestamped backup beside it. Run the Recall before a rehearsal or a batch of edits.

## 🚀 Quick start

**Selection** — No cue selection is required. AutoSave works on the current QLab 4 workspace.

> [!CAUTION]
> AutoSave saves changes to the open workspace first. Finder deletes older matching backups above the retention limit. Keep an independent copy of any version you need to preserve.

1. Open a saved rehearsal copy in a writable folder.
2. Trigger **AutoSave** once. Allow Finder automation if prompted.
3. In Finder, open the `backup` folder beside the workspace and check the newest filename.

**Expected result**

The folder contains a copy with the workspace name, date, time and original extension. The open workspace keeps its original name.

## How it works

Each run saves the workspace, creates the backup folder if needed and copies the file. Finder sorts files that share the workspace name prefix and extension by creation date. The default limit is ten matching files.

## 🧪 Examples and configuration

### Verify a backup before rehearsal

For `Opening.qlab4`, a backup might be named `backup/Opening_20261231-183000.qlab4`. Copy it to a separate test folder, open that copy in QLab 4 and check a recent edit. Keep the original backup intact.

### Keep 20 rehearsal backups in a separate folder

The standard Recall uses the installed script’s properties. To change them, edit a copy of **AutoSave.applescript** in Script Editor. Replace the two existing property declarations near the top.

```applescript
property BACKUP_FOLDER_NAME : "rehearsal-backups"
property BACKUP_KEEP_LIMIT : 20
```

Compile the copy and test it with a saved rehearsal workspace in an isolated folder. Run the edited copy directly. The standard Recall still calls the installed script. Check for a timestamped file in `rehearsal-backups` beside the workspace.

When a 21st matching backup appears, Finder deletes the oldest one. To restore the original settings in the copy, use `"backup"` and `10`.

## 🔗 Recall

[AutoSave](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/AutoSave.applescript) creates one backup per trigger. The separate **Open** and **Close** helpers reference `AutoSave_DEMO.app`. Verify that application and its location separately before using those helpers.

## Troubleshooting

- **No backup appears.** Verify that the workspace has a saved location, that the volume is mounted and that you can create files in the parent folder.
- **Older files remain.** Check Finder automation permissions and compare the filename prefix and extension with the workspace name.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation path</strong></summary>

Source files · [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Files/AutoSave.applescript)

Author credits · Antonio Nunes

Installed file · `Files/AutoSave.scpt`

</details>

## Related scripts

- [Save New Version](/Qlab-Scripts/docs/Save-New-Version/) — Create a new workspace version.
- [Startup Scripts](/Qlab-Scripts/docs/Startup-Scripts/) — Review actions that run when a workspace opens.

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
