[Home](Home)  ›  [Guide index](Contents)

# 🔗 Create a Recall

For a first contribution, make a **Set level -3** preset.

1. Copy `Scripts/Recall Script/Set level -2.5.applescript` in your fork. Rename the copy and keep the loader and version check.
2. Replace the existing settings for the master matrix position, delta and relative mode.

```applescript
set LEVEL_MATRIX_LIST to {{0, 0}}
set LEVEL_DB to -3
set RELATIVE_MODE to true
```

3. Keep `utils's runRecall("Cue:Inspector:Audio Level:Set Level.scpt")`. For another implementation, use its installed path with colon separators. Update the description, dependency and supported majors.
4. Install from your local folder with Recalls enabled. [Import](Import) the new source. A −10 dB master should become −13 dB after one run. Confirm a second run gives −16 dB.

Choose a unique basename to avoid import collisions. Include a row in the [catalog](Recalls) and a test result in the [pull request](Contributing).
