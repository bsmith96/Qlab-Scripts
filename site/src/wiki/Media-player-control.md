---
title: "Media player control"
type: script
category: Control
status: in-review
tags: [qlab, script, control]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Control](/Qlab-Scripts/docs/Scripts/#control)

# 🎛️ Media player control

Control an external player from a QLab Script Cue.

## 🚀 Quick start

**Selection** — No cue selection. Open the intended player and verify its output device.

> [!WARNING]
> Volume ranges and available actions vary by player. Check the output device before playback.

1. Change the supplied Toggle action to Pause as shown below.
2. Start a test track at a safe level.
3. Trigger **Universal QLab Media Controller**.

**Expected result**

The selected player pauses. A second Pause should leave it paused.

## How it works

The Recall passes the player and action to a player-specific handler. Toggle depends on the current transport state. Menu names, volume ranges and available actions vary by player.

## 🧪 Examples and configuration

### Use a predictable pause command

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Universal QLab Media Controller**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set USER_APP to "Spotify"
set ACTION_TO_PERFORM to "pause"
```

Try the command both during playback and while paused. Use `"Toggle"` only when the same control should alternate between play and pause. For playlist actions, check `SPOTIFY_ARG` or `PLAYLIST_NAME`. Other player-specific options include `SHUFFLE_PLAYLIST`, `REPEAT_PLAYLIST`, `SET_VOLUME` and `ENABLE_EQ`. For TIDAL menu labels, check `SCRIPT_LANG`. The supplied preset also sets `USER_MODE` to `"complete"` and `FADE_TIME` to 30.

## 🔗 Recall

**Execution mode** — Workspace policy.

Recall source · [Universal QLab Media Controller](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Universal%20QLab%20Media%20Controller.applescript)

Preset settings

- `USER_APP` = `"Spotify"`
- `USER_MODE` = `"complete"`
- `ACTION_TO_PERFORM` = `"Toggle"`
- `FADE_TIME` = `30`

## Troubleshooting

**The player does not respond.** Check the app name, the supported action and Automation permissions. Menu-driven controls may also need Accessibility access.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Media player control](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Control/Applications/Media%20player%20control.applescript) | QLab 4 | `Control/Applications/Media player control.scpt` |
| [Media player control](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Control/Applications/Media%20player%20control.applescript) | QLab 5 | `Control/Applications/Media player control.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Record logic](/Qlab-Scripts/docs/Record-logic/) · [Show Mode](/Qlab-Scripts/docs/Show-Mode/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
