[Home](Home) · [Scripts](Scripts) · [Compatibility](Compatibility)

# Devamp Beat Grid

QLab 5 only · Experimental · Devamp Beat Grid Recall · Edit mode · Utilities 1.15.1+

1. Duplicate one Audio or Video cue. Stop and unload it. Use rate 1, start time zero, no slices and no repeats.
2. Run the Devamp Beat Grid Recall. Choose Manual or Analyze (Python 3 and FFmpeg). Check for half or double tempo.
3. Enter constant BPM, grid origin in milliseconds from the file start and beats between cuts. For one bar in 4/4 use 4. The detector estimates a pulse. Locate the downbeat yourself.
4. Review the file and cut count before applying. Inspect the first and last slice and audition for drift. The script writes slice markers without loops.
