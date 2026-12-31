---
title: "Import and export csv"
type: script
category: Files
status: in-review
tags: [qlab, script, files]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Files](/Qlab-Scripts/docs/Scripts/#files)

# 📁 Import and export csv

Export workspace cue data as comma-separated or tab-separated text.

## 🚀 Quick start

**Selection** — A saved workspace. The exporter reads the workspace rather than a selection.

> [!WARNING]
> Keep leading zeros and delimiter choices intact in spreadsheet editors.

1. Run **Import and export csv**.
2. Choose **CSV (comma)** or the tab-separated option.
3. Choose a folder if prompted and open the exported file.

**Expected result**

The export contains a header row and cue data including numbers, types, names and targets.

## How it works

Despite the Recall name, the current QLab 4 and 5 scripts export only. Editing the file does not update QLab.

## 🧪 Examples and configuration

### Keep leading zeros in a cue sheet

Give a test cue the number `001` and a name containing a comma. Choose tab-separated output. In the spreadsheet import dialog select Tab and set the Number column to text. Verify the name occupies one cell and the number still reads `001`.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Import and export csv](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Import%20and%20export%20csv.applescript)

## Troubleshooting

**Columns are shifted.** Import again with the delimiter used for export. Check the original text before saving spreadsheet edits.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Import and export csv](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Files/Import%20and%20export%20csv.applescript) | QLab 4 | `Files/Import and export csv.scpt` |
| [Import and export csv](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Files/Import%20and%20export%20csv.applescript) | QLab 5 | `Files/Import and export csv.scpt` |

Credits · Antonio Nunes, ChatGPT

</details>

## Related scripts

[Bundle organize](/Qlab-Scripts/docs/Bundle-organize/) · [Label files in use](/Qlab-Scripts/docs/Label-files-in-use/) · [Save New Version](/Qlab-Scripts/docs/Save-New-Version/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
