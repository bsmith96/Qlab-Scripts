---
title: "Label files in use"
type: script
category: Files
status: in-review
tags: [qlab, script, files]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Files](/Qlab-Scripts/docs/Scripts/#files)

# 📁 Label files in use

Label referenced media in Finder from a QLab 4 workspace.

## 🚀 Quick start

**Selection** — Workspace Audio and Video files. Individual cue selection does not limit the operation.

> [!WARNING]
> This changes Finder metadata on the referenced files. Check shared media first.

1. Open a test workspace containing copies of media.
2. Run **Label files in use** from the QLab 4 library.
3. Pick a color and check Finder.

**Expected result**

Accessible referenced Audio and Video files receive the chosen Finder label.

## How it works

The script sets each file’s Finder label index. The change is visible to other projects using the same file.

## 🧪 Examples and configuration

### Mark a test project’s media

Choose **Green** and inspect a referenced recording and an unrelated file. Only the referenced file should change. **No color** clears the label and cannot recover its previous value.

## 🔗 Recall

Run the QLab 4 implementation directly. The suite does not include a Recall for this script.

## Troubleshooting

**A label did not change.** Verify the target exists, the volume is writable and Finder automation is allowed.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Label files in use](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Files/Label%20files%20in%20use.applescript) | QLab 4 | `Files/Label files in use.scpt` |

Credits · Ben Smith

</details>

## Related scripts

[Bundle organize](/Qlab-Scripts/docs/Bundle-organize/) · [Import and export csv](/Qlab-Scripts/docs/Import-and-export-csv/) · [Save New Version](/Qlab-Scripts/docs/Save-New-Version/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
