[Home](Home)  ›  [Guide index](Contents)

# 📤 Import Script Cues

## QLab 5 · Manager

Save a rehearsal copy, switch to Edit mode, stop active cues and select the destination list.

1. Choose **Workspace → Review Recalls**. Check the workspace name. New presets and changed Script Cues appear together. Manager matches SCRIPT_ID when available and uses the cue name for sources without an ID.
2. For one new item choose **Preview preset** and **Import preset…**. For an existing cue use **Show difference** and **Replace + Update**. Replacement overwrites customized assignments.
3. Choose **Ignore** to skip an item until the next review. **Protect** excludes a preset from import and update across workspaces. Use **Unprotect** to enable it again.
4. **Import New** creates eligible missing presets. **Update All** replaces eligible existing sources. Check the confirmation list and destination before proceeding.
5. Verify the Script Cues and Separate Process settings, then save in QLab.

For a file outside the preset catalog, enable **Settings → Show Import Files in Workspace** and choose **Import Files…**.

| File | What goes into the cue |
|---|---|
| Recall `.applescript` | Editable preset calling the installed library |
| Main `.applescript` | Complete local copy of the implementation |
| `.scpt` | Loader that reads the compiled file on execution |

Manager skips existing Script Cue names across the workspace. It backs up the last saved file when available. Unsaved edits are outside that backup. It sends no GO and leaves saving to you. If creation stops, inspect all created cues including the last one.

## QLab 4 · Manual Recall setup

Install the QLab 4 package. Open the desired `.applescript` from `Recall Script` in Script Editor. Copy the complete source into a new QLab Script Cue, compile it and check the Inspector against the [reference](Scripts). Use a distinct name and [shortcut](Shortcuts). Save and test in a duplicate. Repeat manually when adopting a newer preset.

Check [compatibility](Compatibility) before using shared Recalls. Presence in the folder alone does not guarantee a matching implementation.
