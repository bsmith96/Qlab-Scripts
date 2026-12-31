---
title: "Media Convert"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Media Convert

Convert selected media or extract individual streams into the project.

## 🚀 Quick start

**Selection** — Audio or Video cues in a saved workspace. Use a backup with disposable media.

> [!WARNING]
> Conversion replaces file targets. Back up the workspace and media before converting.

1. Run **Media Convert** with its settings dialog enabled.
2. Choose **AUTO** and a compatible format.
3. Check the file target afterward.

**Expected result**

Conversion points each processed cue at the output file. Automatic formats are WAV for audio and MOV for video.

## How it works

Conversion changes file targets. Extraction preserves the source target. Install FFmpeg and FFprobe for video and extraction. Automatic audio conversion tries afconvert first. The project folders reuse identical files and number conflicting filenames.

## 🧪 Examples and configuration

### Extract audio without replacing the video

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Media Convert**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set MEDIA_POPUP to false
set MEDIA_MODE to "EXTRACT_AUDIO"
set TARGET_FORMAT to "auto"
set BIT_DEPTH to "auto"
set SAMPLE_RATE to "auto"
set PREFERRED_TOOL to "ffmpeg"
```

Run the copy on a video with an audio stream. Check for a new Audio cue per stream and verify the original Video cue still points to its source. Set `MEDIA_POPUP` to true to choose the next operation interactively.

### Choose an operation

| MEDIA_MODE | Result |
|---|---|
| AUTO | Convert according to cue type. Automatic formats are WAV and MOV. |
| AUDIO | Replace the Audio cue’s target. |
| VIDEO | Replace the Video cue’s target, including audio where available. |
| EXTRACT_AUDIO | Create an Audio cue per audio stream. |
| EXTRACT_VIDEO | Create a silent Video cue per video stream. |
| EXTRACT_SUBTITLES | Export supported subtitle streams. Each Memo contains the exported path. |
| DEMUX | Export audio, video and subtitle streams separately. The tool re-encodes media. |

Extraction preserves the input cue’s target. Subtitle Memos do not display timed captions. Test the resulting codecs on the playback Mac. Unsupported tracks can interrupt an export and already written files remain available.

### Engines and files

`PREFERRED_TOOL` accepts `"auto"`, `"afconvert"` or `"ffmpeg"`. Automatic audio conversion tries afconvert first. Install FFmpeg and FFprobe for video, extraction and fallback. Common audio outputs include WAV, AIFF, FLAC, ALAC, AAC and MP3. Video choices include MOV, MP4, MKV and WebM.

`SAMPLE_RATE` and `BIT_DEPTH` default to `"auto"`. Source precision is used when reported and supported. Unknown PCM precision defaults to 24 bits. Lossy codecs have their own constraints.

The tool uses the project’s audio and video folders. It reuses identical files and numbers conflicting filenames. To run unattended set `MEDIA_POPUP` to false and assign the mode, format and engine in the Recall.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Media Convert](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Media%20Convert.applescript)

Preset settings

- `MEDIA_POPUP` = `true`
- `MEDIA_MODE` = `"AUTO"`
- `TARGET_FORMAT` = `"auto"`
- `BIT_DEPTH` = `"auto"`
- `SAMPLE_RATE` = `"auto"`
- `PREFERRED_TOOL` = `"auto"`

## Troubleshooting

**An export stops partway through.** Check stream support and installed tools. Files already written can remain on disk. Test the resulting codecs on the playback Mac.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Media Convert](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Media%20Convert.applescript) | QLab 4 | `Cue/Inspector/Audio Level/Media Convert.scpt` |
| [Media Convert](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Media%20Convert.applescript) | QLab 5 | `Cue/Inspector/Audio Level/Media Convert.scpt` |
| [Audio Convert](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Audio%20Convert.applescript) | QLab 4 | `Cue/Inspector/Audio Level/Audio Convert.scpt` |
| [Audio Convert](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Audio%20Convert.applescript) | QLab 5 | `Cue/Inspector/Audio Level/Audio Convert.scpt` |

Credits · Antonio Nunes

</details>

## Related scripts

[Re-Target Files](/Qlab-Scripts/docs/Re-Target-Files/) · [Level Normalize](/Qlab-Scripts/docs/Level-Normalize/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
