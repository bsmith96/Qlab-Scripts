[Home](Home) · [Scripts](Scripts) · [Compatibility](Compatibility)

# Media Convert

QLab 4 and 5 · Edit mode · Utilities 1.16.0 · Python 3 · MediaTools.py

The Media Convert Recall uses `SEPARATE_PROCESS = false`.

Save the workspace and select Audio or Video cues. Run **Media Convert**. The Recall opens the settings when `MEDIA_POPUP` is true. Choose an operation and a compatible format. Conversion automatically replaces the selected cue’s file target. Keep a project backup.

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

## Engines and files

`PREFERRED_TOOL` accepts `"auto"`, `"afconvert"` or `"ffmpeg"`. Automatic audio conversion tries afconvert first. Install FFmpeg and FFprobe for video, extraction and fallback. Common audio outputs include WAV, AIFF, FLAC, ALAC, AAC and MP3. Video choices include MOV, MP4, MKV and WebM.

`SAMPLE_RATE` and `BIT_DEPTH` default to `"auto"`. Source precision is used when reported and supported. Unknown PCM precision defaults to 24 bits. Lossy codecs have their own constraints.

The tool uses the project’s audio and video folders. It reuses identical files and numbers conflicting filenames. To run unattended set `MEDIA_POPUP` to false and assign the mode, format and engine in the Recall.
