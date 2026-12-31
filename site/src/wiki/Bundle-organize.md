---
title: "Bundle & organize"
type: script
category: Files
status: in-review
tags: [qlab, script, files]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Files](/Qlab-Scripts/docs/Scripts/#files)

# 📁 Bundle & organize

Collect referenced media into the project’s audio, video and MIDI folders.

## 🚀 Quick start

**Selection** — A saved workspace and disposable copies of its media. The operation covers the workspace.

> [!WARNING]
> Moving media can break other workspaces sharing the source files.

1. Save a duplicate in a test folder.
2. Run **Bundle & organize** and review the destinations.
3. Reopen the copy and inspect its file targets.

**Expected result**

Organized cues point to project media that QLab can locate.

## How it works

The script checks files by content. It can retarget misplaced project media and send the previous copy to the Trash after verification. Keep shared originals backed up.

## 🧪 Examples and configuration

### Resolve duplicate filenames

Use two different recordings named `Intro.wav` in separate test folders. Reference both, run the Recall and inspect the audio folder. Different content gets a numbered suffix. Identical content can reuse one file. Audition both cues in the copy.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Bundle & organize](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Bundle%20%26%20organize.applescript)

## Troubleshooting

**A file is missing.** Check the source volume and folder permissions before rerunning. Restore missing media from the backup.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Bundle & organize](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Files/Bundle%20%26%20organize.applescript) | QLab 4 | `Files/Bundle & organize.scpt` |
| [Bundle & organize](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Files/Bundle%20%26%20organize.applescript) | QLab 5 | `Files/Bundle & organize.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Import and export csv](/Qlab-Scripts/docs/Import-and-export-csv/) · [Label files in use](/Qlab-Scripts/docs/Label-files-in-use/) · [Save New Version](/Qlab-Scripts/docs/Save-New-Version/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
