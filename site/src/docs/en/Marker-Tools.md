[Scripts](Scripts)

# Marker Tools

Select a cue with slices and run the Marker Tools Recall. Export a CSV to a new file before replacing, shifting or clearing markers. Review the operation before confirming.

```csv
ms,playCount
1000,1
3500,2
```

Use up to 2,000 strictly increasing positive millisecond positions within the cue. Use a positive integer for play count or -1 for infinite looping. The CSV stores positions and counts only.

Markers to Memos creates a disarmed timeline for reference. Beat Grid opens Devamp Beat Grid. CSV operations require Utilities 1.18.0+, ShowControl.py and Python 3.
