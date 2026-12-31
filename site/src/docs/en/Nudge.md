[Home](Home) · [Script reference](Scripts)

# Nudge

Move the playback position of selected cues by **−10, −5, +5 or +10 seconds** in QLab 5. Choose the matching script in [Workspace Scripts](https://github.com/antoniondc/Qlab-Scripts/tree/master/Tools/Workspace%20Scripts/Locais). These are inline Script Cues, outside the Recall catalog.

Select the targets and trigger one Nudge. The script skips Script Cues, pauses running targets, sends an OSC `loadActionAt` command using elapsed time minus pre-wait plus the chosen offset, then resumes targets that were running.

Use the local OSC port 53535. The command does not supply a workspace passcode. The scripts require [Utilities](Utilities).

**Run in separate process** defaults to off. Test on a rehearsal copy before show use. Verify the position and playback state for paused and running targets, especially near the beginning and end of a cue. A failed OSC command may leave the position unchanged.
