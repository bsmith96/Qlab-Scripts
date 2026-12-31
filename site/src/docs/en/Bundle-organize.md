[Home](Home)  ›  [Scripts](Scripts)

# 📁 Bundle & organize

Copies or moves workspace media into organized folders.

`QLab 4` `QLab 5` · `v1.2.0` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | Workspace media |
| ▶️ Entry | [Bundle & organize](Recalls) · Edit only |
| ⚙️ Separate Process | true |
| 📦 Requires | See the implementation table below for each QLab version. |

## Filename conflicts

The tool compares the contents of files with matching names. It reuses identical files and adds a numbered suffix for different files. For media moved inside the project, it updates the cue targets and verifies the copy before sending the misplaced original to the Trash.

## 🚀 Quick start

1. Save a duplicate and work with copies of the media. Review destination folders.
2. Choose copy for the first pass. Reopen the duplicate and inspect audio, video and MIDI paths.

> ⚠️ Moving media can break other workspaces sharing the source files.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Bundle & organize](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Bundle%20%26%20organize.applescript) | Edit only | Library or script defaults |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Files/Bundle%20%26%20organize.applescript) | 1.2.0 | true | Automation (QLab), Read/write access to project files | Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3 |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Files/Bundle%20%26%20organize.applescript) | 1.2.0 | true | Automation (QLab), Read/write access to project files | Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3 |

Author credits · Antonio Nunes

Installed file · `Files/Bundle & organize.scpt`

</details>

## 🔗 Related

[Import and export csv](Import-and-export-csv) · [Label files in use](Label-files-in-use) · [Save New Version](Save-New-Version)

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)

## Optional Bundle Manager

The installed V4 and V5 action is 1.2.0. The separate [Bundle Manager](Optional-Tools) directory contains a QLab 5 candidate (2.1.1) with copy verification and collision handling. The normal Recall still calls 1.2.0.
