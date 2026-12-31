[Home](Home)  ›  [Guide index](Contents)

# 📥 Install the suite

Open `Tools/QLab Advanced Scripts Manager 0.1.25.app` or [build the Manager](Building). Choose the same QLab major version you will use to run the scripts. Both versions share one installation folder.

![Manager Settings with QLab 5 detected and Recall sources enabled](/Imagens/Screenshots/settings.svg)

## Before installing

Use a Mac with QLab, Script Editor and the macOS command-line tools required by the package. GitHub installation uses Git. Compilation uses `osacompile`. Check Script Cue availability under your QLab license. Grant Automation access only to trusted applications that need to control QLab.

1. Open the bundled Manager app from the [project](https://github.com/antoniondc/Qlab-Scripts). Open **Settings**.
2. Choose **GitHub** for a repository, refresh and select a branch or tag. For a local checkout or extracted archive, choose **Local Folder** and select the repository root or `Scripts`. Local installation includes uncommitted edits.
3. Verify **Package version**. Disable automatic detection if it selects the wrong major. Enable **Include Recall Scripts**.
4. Choose **Overview → Install / Update**. Read the [plan](Update-Plan). Resolve missing dependencies before accepting a partial installation.
5. Choose **Apply Reviewed Update → Apply**. Avoid running scripts while files change. Check **Refresh status**.

In Finder use **Go → Go to Folder** and enter `~/Library/Script Libraries/Qlab/`. Look for `Applescript Utilities.scpt`, `Cue/Add Cue.scpt` and `Recall Script/Add Cue - Fade Out.applescript`. Then [import into a workspace](Import).

The previous installer is **Legacy**. New installations and upgrades use Manager. Downloading the script package does not update the Manager app itself.
