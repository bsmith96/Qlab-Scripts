---
title: "Installation and updates"
type: guide
status: in-review
---

[Home](/Qlab-Scripts/docs/Home/) › [All guides](/Qlab-Scripts/docs/Contents/)

# 📥 Installation and updates

**Installing the library** puts scripts on this Mac. **Importing a Recall** adds a Script Cue to a workspace. For the [Quick Start](/Qlab-Scripts/docs/Quick-Start/), you only need **Add Cue - Fade Out**. Check whether your template already includes it before importing.

## Before installing

- Install the QLab version you plan to use and check that your setup supports Script Cues.
- Keep the complete project folder together, including `Scripts`, `Tools` and `Templates`.
- Connect to the internet for the first setup. Manager downloads Python, FFmpeg and FFprobe even when you choose **Local Folder**.
- Open **QLab Advanced Scripts Manager** in `Tools`.

## Install the library

1. Open **Settings**. Choose **GitHub** and refresh the branch or tag list, or choose **Local Folder** and select the complete project folder. Local installs include uncommitted changes.
2. Check **Package version** and enable **Include Recall Scripts**. If automatic detection picks the wrong version, select it manually.
3. Choose **Overview → Install / Update**. Review **Compilation** and **Dependencies** in the [update plan](#read-the-update-plan).
4. Stop any Show Logger recording and avoid running scripts during the update. Choose **Apply Reviewed Update → Apply**, then **Refresh status**.

If you use both QLab versions, repeat the installation for the other major version. The library has separate `V4` and `V5` folders and shares Utilities and Recall sources.

<details>
<summary>See Overview, Settings and the update plan</summary>

![Manager Overview with library status and Install / Update](/Qlab-Scripts/wiki/Imagens/Manager%20print/EN/01-overview.png)

![Manager settings for source, QLab version and Recalls](/Qlab-Scripts/wiki/Imagens/Manager%20print/EN/04-settings.png)

![Manager update plan with proposed library changes](/Qlab-Scripts/wiki/Imagens/Manager%20print/EN/02-plano.png)

</details>

**Next** · [Import your first Recall](#embedded-recalls-in-qlab) or [create a workspace from a template](/Qlab-Scripts/docs/Templates/).

## Read the update plan

Check which files will change. If you see a conflict or a failed compilation, resolve it before depending on the new scripts.

<details>
<summary>What each status means</summary>

| Status | Effect of Apply |
|---|---|
| NEW | Install the new item |
| UPDATE | Replace the unmodified managed copy |
| UNCHANGED | Reuse the existing item |
| ADOPT | Register an identical unmanaged copy |
| LEGACY | Preserve unless you explicitly choose **Adopt legacy…**, which permits replacement |
| CONFLICT | Keep the locally modified managed file |
| ARCHIVE | Remove a verified retired item from the active library on Apply. Keep its previous copy in the transaction backup. Clear stale records for missing items. |
| RETIRED | Preserve other managed files that are absent from the selected source. |
| EXCLUDED | Keep previously installed Recalls excluded this time |
| COMPILE_FAILED | Keep any previous copy. A new failed script remains absent |

Check **Compilation** and **Dependencies** before applying a partial result. A new caller may depend on a newer library than the retained copy. Fix missing tools, refresh the local snapshot and prepare again.

Choose **Keep staged** to review or **Discard plan** to start over. If the library changes after preparation, prepare again. See [Update a show](/Qlab-Scripts/docs/Installation/#update-a-show).

Automatic archival covers the V5 AutoSave app and script, the legacy `Audio convertion` Recall and the QLab 5 `Route cues to template` alias. The latter two require their replacements in the plan. Modified files are protected. A saved plan retains the decisions made during preparation. Discard and prepare again to refresh the classifications.

</details>

## Update a show

Save a duplicate of the workspace first. Updating the library can change what a Recall does even when its embedded settings stay the same.

### Library on this Mac

Repeat the [installation steps](#install-the-library) with a fresh plan. Verify the selected QLab version and test a familiar Recall in the duplicate.

### Embedded Recalls in QLab

1. Open a saved rehearsal copy, stop active cues and switch to Edit Mode. Select the destination cue list.
2. In Manager, choose **Workspace → Review Recalls**. Check the workspace name and preview the preset.
3. For the first exercise, find **Add Cue - Fade Out**. If it is already present, inspect it instead of adding a duplicate. Otherwise, choose **Import preset…**.
4. Verify the Script Cue in QLab and save the workspace. [Assign a shortcut](/Qlab-Scripts/docs/Templates/#keyboard-shortcuts-and-triggers) and [try your first Fade](/Qlab-Scripts/docs/Quick-Start/).

If workspace review is unavailable, compare the embedded code with the installed Recall source and reapply custom settings manually. In QLab 4, check **Run in separate process** in the Inspector.

![Workspace review of embedded Recalls](/Qlab-Scripts/wiki/Imagens/Manager%20print/EN/03-workspace.png)

### Review existing presets

> [!WARNING]
> **Update All** replaces eligible embedded code, including custom settings. Save a copy of any edits before continuing.

| Result | Decision |
|---|---|
| Matching | Keep the current code |
| UPDATE | Compare with the verified previous source |
| REVIEW | Inspect differing code, especially custom parameters |
| New Recall preset | Preview and import individually or use Import New |
| Other | Maintain unrelated Script Cues separately |


**Ignore** lasts until the next scan. **Protect** blocks imports and updates and follows the relative Recall path across workspaces. Manage it in **Settings → Protected Recalls**.

Keep personal Notes outside the metadata block beginning with `SCRIPT_VERSION`. Check the operation log for backups of code and Notes. If a batch stops, earlier changes may remain. Review the affected cues, scan again and save manually.

[Recovery and troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Manager guide](/Qlab-Scripts/docs/Manager/)
