---
title: "Documentation"
type: "developer"
---

[Home](/Qlab-Scripts/docs/Home/) › [Contents](/Qlab-Scripts/docs/Contents/) › Development

# 📝 Write a script reference

Use English and one page per function across majors. Lead with the result, required selection and shortest reproducible action. Include a concrete expected result and warnings for playback, file changes or replacement.

1. Keep page information in YAML (title, type, category, status and tags). Link to the source file for each supported QLab version. The AppleScript properties are the source of truth for script metadata. Explain what users need to do, including any setup specific to a Recall.
2. Link to [installation](/Qlab-Scripts/docs/Installation/) or [import](/Qlab-Scripts/docs/Installation/#embedded-recalls-in-qlab) instead of repeating setup. Put preset overrides and implementation details inside expandable sections.
3. Document each preset once on its [script reference page](/Qlab-Scripts/docs/Scripts/). Link to the [Recall guide](/Qlab-Scripts/docs/Recalls/) for shared instructions. Use the dispatch path to identify the called script. Check actual assignments against the description.
4. Use a real rehearsal screenshot with personal paths removed or a Mermaid diagram with labeled arrows. Add descriptive alt text.
5. Check navigation, source paths and version claims. Record untested behavior explicitly.

## Capture a QLab example

Keep the Recall first with empty Notes and select **DEMO** before triggering it. Check for conflicting shortcuts. Use **Triggers** for the shortcut, **Script** for assignments, **Time & Loops** for waveforms, **Basics** for targets and durations, **Levels** for gain and **Curve** for the stop setting. Label manually prepared examples. Only show a Recall creating a cue when you captured the actual result.

Use [Add Cue](/Qlab-Scripts/docs/Add-Cue/) as a detailed example and [Jump to End](/Qlab-Scripts/docs/Jump-to-End/) as a short one.
