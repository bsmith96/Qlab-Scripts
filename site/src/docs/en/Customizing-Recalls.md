[Home](Home)  ›  [Guide index](Contents)

# 🎚 Customize a Recall

Create **Rain – 10s fade** from [Add Cue](Add-Cue).

1. Duplicate the imported **Add Cue - Fade Out** Script Cue. Give the copy a distinct name and remove any duplicated trigger.
2. In its script editor, replace the existing duration assignment. Keep the original declarations, target settings, loader and version check.

```applescript
set FADE_DURATION to 10
```

3. Compile. Assign a unique [shortcut](Shortcuts), select a rehearsal Audio cue and trigger the copy. Inspect the resulting ten-second Fade.
4. Keep the source in your fork or a separate backup. [Protect](Updates) the corresponding installed Recall before bulk replacement where appropriate.

![QLab Script Inspector with a ten-second Fade preset compiled successfully](/Imagens/Screenshots/recall.svg)

*This is a custom example. Compiling checks syntax. Test the result separately in a rehearsal workspace.*

A renamed cue can appear missing by its original name. Review the scan instead of automatically importing another copy.

For a new preset, start with the closest existing source and follow [Creating a Recall](Creating-a-Recall).
