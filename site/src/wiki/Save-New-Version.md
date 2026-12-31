---
title: "Save New Version"
type: script
category: Files
status: in-review
tags: [qlab, script, files]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Files](/Qlab-Scripts/docs/Scripts/#files)

# 📁 Save New Version

Save the workspace under a new versioned name.

## 🚀 Quick start

**Selection** — A saved workspace with a name such as **Show v1.0**. No cue selection is needed.

> [!WARNING]
> Confirm that the original version remains available before continuing edits.

1. Use a disposable copy.
2. Save pending edits, run **Save New Version** and choose the minor increment.
3. Enter **Dress** as the note.

**Expected result**

Look for **Show v1.1 - Dress** in the original folder. Verify which document is active before editing.

## How it works

The script separates the project name at a space followed by v, reads the major and minor numbers and adds the optional note after a spaced hyphen.

## 🧪 Examples and configuration

### Start a major revision

From a fresh **Show v1.0** copy, choose the proposed major version and inspect the new filename in Finder. Keep the old version until the new workspace reopens successfully.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Save New Version](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Save%20New%20Version.applescript)

## Troubleshooting

**The new version does not reopen.** Check Finder before retrying. The QLab 5 implementation explicitly appends `.qlab4` when reopening. Verify the saved file’s actual extension and open the correct copy manually.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Save New Version](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Files/Save%20New%20Version.applescript) | QLab 4 | `Files/Save New Version.scpt` |
| [Save New Version](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Files/Save%20New%20Version.applescript) | QLab 5 | `Files/Save New Version.scpt` |

Credits · Ben Smith

</details>

## Related scripts

[Bundle organize](/Qlab-Scripts/docs/Bundle-organize/) · [Import and export csv](/Qlab-Scripts/docs/Import-and-export-csv/) · [Label files in use](/Qlab-Scripts/docs/Label-files-in-use/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
