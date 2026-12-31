---
title: "Nudge"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Nudge

Review an existing workspace’s inline Nudge cues in QLab 5.

## 🚀 Quick start

**Selection** — Only workspaces that already contain the inline Script Cues. The current repository has no Nudge implementation or Recall.

> [!WARNING]
> This workflow cannot be verified against the current source tree. Test only on a rehearsal copy.

1. Open a rehearsal copy.
2. Inspect the embedded Script Cue and confirm its offset, OSC settings and playback behavior before triggering it.
3. Use a stopped or paused test cue away from the boundaries.

**Expected result**

For a five-second forward nudge, check whether a paused cue at ten seconds moves to fifteen seconds and stays paused.

## How it works

This is a legacy workflow description. The documented variant skips Script Cues, pauses running targets, requests a load position from elapsed time minus pre-wait plus the offset, then resumes previously running targets. The embedded source is authoritative.

## 🧪 Examples and configuration

### Verify an existing offset

Check the local Script Cue for −10, −5, +5 or +10 seconds. The documented variant uses local OSC port 53535 without a passcode and leaves **Run in separate process** off. Check its [Utilities](/Qlab-Scripts/docs/Utilities/) dependency. Keep your workspace access policy intact.

## 🔗 Recall

This page describes existing inline cues. There is no bundled Recall.

## Troubleshooting

**The position does not change.** Check the actual inline code and OSC authorization. Verify paused and running states separately. There is no bundled installer for these cues.

## 🛠️ Source files and credits

Inspect the Script tab in the original workspace. No standalone source file is included in this repository.

## Related scripts

[Jump to End](/Qlab-Scripts/docs/Jump-to-End/) · [Playhead controls](/Qlab-Scripts/docs/Playhead/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
