---
title: "Quick Start"
type: guide
status: in-review
---
[Home](/Qlab-Scripts/docs/Home/) › [All guides](/Qlab-Scripts/docs/Contents/)

# 🚀 Quick Start

Create a six-second Fade Out without starting playback.

You’ll need the [installed library](/Qlab-Scripts/docs/Installation/) and a [keyboard shortcut](/Qlab-Scripts/docs/Templates/#keyboard-shortcuts-and-triggers) for **Add Cue - Fade Out**. If the Recall is missing, [import it first](/Qlab-Scripts/docs/Installation/#embedded-recalls-in-qlab).

## 1. Select an Audio cue

In a rehearsal workspace, switch to **Edit Mode**. Select one Audio cue with a file attached. We’ll call it **DEMO**. You can keep your own cue name.

![DEMO selected in Time & Loops with the Recall above it](/Qlab-Scripts/wiki/Imagens/DEMO/01-demo.png)

## 2. Trigger the Recall

Keep **DEMO** selected. Press your **Add Cue - Fade Out** shortcut and accept **6 seconds** in the dialog.

You should see one new Fade cue. The audio stays stopped.

## 3. Check the result

Select the new Fade. In the Inspector, confirm that it targets **DEMO** before you try playback.

| Setting | What to check |
|---|---|
| **Basics** | Target **DEMO** · Duration **6 seconds** |
| **Fade mode and levels** | Choose **Absolute** for a fixed destination of **−120 dB** on the master. |
| **Curve** | **Stop target when done** is enabled. |

![Inspecting a manually configured Fade in Basics, Levels and Curve](/Qlab-Scripts/wiki/Imagens/DEMO/02-check-fade.gif)

[Basics](/Qlab-Scripts/wiki/Imagens/DEMO/03-target.png) · [Levels](/Qlab-Scripts/wiki/Imagens/DEMO/04-level.png) · [Curve](/Qlab-Scripts/wiki/Imagens/DEMO/05-curve.png)

*This reference Fade was set up manually. The Levels screenshot shows the fader at its minimum (−INF). The Recall requests −120 dB.*

<details>
<summary>Watch Add Cue create several cue types</summary>

The recording uses an Audio cue called **Demo**. Look for **FadeOut and Stop**. The other cues come from separate presets.

![Add Cue presets creating several cues from Demo, including FadeOut and Stop](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Add%20Cue.gif)

</details>

## 🧪 Make it your own

Want a slower fade? Duplicate the Recall and open the copy’s **Script** tab. Replace the six-second setting with this line.

```applescript
set FADE_DURATION to 10
```

![Changing FADE_DURATION from 6 to 10 in the Script tab](/Qlab-Scripts/wiki/Imagens/DEMO/08-change-duration.gif)

Compile the copy, give it a different shortcut and try it on **DEMO**. The new shortcut should suggest **10 seconds**.

[Learn how to customize a preset →](/Qlab-Scripts/docs/Recalls/#customize-a-preset)

## Where to go next

| I want to… | Explore |
|---|---|
| Create other cue types | [Add Cue](/Qlab-Scripts/docs/Add-Cue/) |
| Adjust audio levels | [Set Level](/Qlab-Scripts/docs/Set-Level/) |
| Organize a scene | [Add Section Heading](/Qlab-Scripts/docs/Add-Section-Heading/) |
| Work faster | [Keyboard shortcuts](/Qlab-Scripts/docs/Templates/#keyboard-shortcuts-and-triggers) |
| Find another task | [Browse all scripts](/Qlab-Scripts/docs/Scripts/) |
