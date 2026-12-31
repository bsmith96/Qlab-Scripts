[Home](Home)  ›  [Scripts](Scripts)

# 🎛️ Media player control

Controls playback in the selected media player.

`QLab 4` `QLab 5` · `v2.6.1` · [Unclassified](Compatibility)

| Before you run | Setup |
|---|---|
| 🎯 Scope | External player |
| ▶️ Entry | [Universal QLab Media Controller](Recalls) |
| ⚙️ Separate Process | false |
| 📦 Requires | See the implementation table below for each QLab version. |

## 🚀 Quick start

1. Choose the player in `USER_APP` and a supported action in `ACTION_TO_PERFORM`.
2. Test pause on a stopped rehearsal playlist before trying a fade or playback.

> ⚠️ Volume ranges and available actions vary by player. Check the output device before playback.


<details>
<summary><strong>🔗 Recall settings · 1</strong></summary>

| Source | Policy | Explicit values |
|---|---|---|
| [Universal QLab Media Controller](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Universal%20QLab%20Media%20Controller.applescript) | Inherited | `USER_APP="Spotify", USER_MODE="complete", ACTION_TO_PERFORM="Toggle", FADE_TIME=30` |

</details>

<details>
<summary><strong>⚙️ Configuration</strong></summary>

[Library defaults](Configuration) for shared keys. A script or Recall can override them. Check the preset above before editing.

| Key | Library value | Purpose |
|---|---|---|
| `USER_APP` | `"None"` | Player to control |
| `USER_MODE` | `"complete"` | Simple or complete control interface |
| `ACTION_TO_PERFORM` | `"fadein"` | Player command such as play, pause or fadein |
| `FADE_TIME` | `3` | Player fade duration |
| `SPOTIFY_ARG` | `""` | Media URI, file or URL for the selected action |
| `SEARCH_TERM` | `""` | Player search query |
| `PLAYLIST_NAME` | `"My Top Rated"` | Playlist to open |
| `ENABLE_EQ` | `false` | Enable player equalization where available |
| `SHUFFLE_PLAYLIST` | `true` | Request shuffled playback |
| `REPEAT_PLAYLIST` | `true` | Request playlist repeat |
| `SET_VOLUME` | `0` | Player volume value |
| `SCRIPT_LANG` | `"pt"` | Language for supported script prompts |

</details>

<details>
<summary><strong>🛠️ Implementation and requirements</strong></summary>

| Source | Version | Separate | Permissions | Dependencies |
|---|---|---|---|---|
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Control/Applications/Media%20player%20control.applescript) | 2.6.1 | false | Automation (QLab), Automation (System Events), Accessibility, Automation (Spotify, TIDAL, VLC or Music) | Applescript Utilities.scpt 1.11.0+, Spotify, TIDAL, VLC or Music |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Control/Applications/Media%20player%20control.applescript) | 2.6.1 | false | Automation (QLab), Automation (System Events), Accessibility, Automation (Spotify, TIDAL, VLC or Music) | Applescript Utilities.scpt 1.11.0+, Spotify, TIDAL, VLC or Music |

Author credits · Antonio Nunes

Installed file · `Control/Applications/Media player control.scpt`

Initializers · `initMediaConfig()`

</details>

[Running scripts](Running-Scripts) · [Configuration](Configuration) · [Troubleshooting](Troubleshooting) · [Contribute](Contributing)
