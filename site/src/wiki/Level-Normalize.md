---
title: "Level Normalize"
type: script
category: Cue
status: in-review
tags: [qlab, script, cue]
---

[Home](/Qlab-Scripts/docs/Home/) › [Scripts](/Qlab-Scripts/docs/Scripts/) › [Cue](/Qlab-Scripts/docs/Scripts/#cue)

# 🎬 Level Normalize

Measure loudness and apply a gain adjustment to selected matrix positions.

## 🚀 Quick start

**Selection** — Audio cues in QLab 4. QLab 5 also supports Video cues with measurable audio.

> [!WARNING]
> Mute outputs before applying gain. Check headroom and the selected matrix positions before listening.

1. Mute outputs.
2. Select a short test cue and trigger **Level normalization** with the settings below.
3. Inspect Notes and the audio matrix.

**Expected result**

The measurement and gain correction appear in Notes for a successfully analyzed cue.

![Level Normalize in use](/Qlab-Scripts/wiki/Imagens/QLab%20GIFs/Gravacao-230355.gif)

## How it works

Audio measurement calls `/usr/local/bin/r128x-cli`. Check that exact path. QLab 5 uses FFmpeg for video analysis. Analysis may require a decoded WAV. The implementation reads `AUTO_CONVERT_AUDIO` for conversion. The supplied Recall exposes the reference level and matrix positions. Check the original target and leave headroom for peaks.

## 🧪 Examples and configuration

### Normalize a stereo cue to −24 LUFS

In a rehearsal workspace, [duplicate the Recall](/Qlab-Scripts/docs/Recalls/#customize-a-preset) **Level normalization**. In the **Script** tab, edit these settings above the library call. Remove the leading `--` from commented assignments and compile the copy.

```applescript
set REFERENCE_LEVEL to -24
set LEVEL_MATRIX_LIST to {{1, 0}, {2, 0}}
```

For a measurement of −20 LUFS the correction is −4 dB. Inspect input rows 1 and 2 and compare the `LUFS::` and `Adjust::` entries. Decimal separators follow the Mac locale. In QLab 5, use `{{0, 0}}` to address the master instead. QLab 4 delegates gain changes to Set Level. Check the affected cells before a batch run.

## 🔗 Recall

**Execution mode** — Edit Mode only.

Recall source · [Level normalization](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Level%20normalization.applescript)

Preset settings

- `LEVEL_MATRIX_LIST` = `{{1, 0}, {2, 0}}`

## Troubleshooting

**No measurement appears.** Check the analysis executable, file access, audio stream and available signal. Silent material may have no usable measurement.

## 🛠️ Source files and credits

<details>
<summary><strong>View source files, credits and installation paths</strong></summary>

| Source | Platform | Installed file |
|---|---|---|
| [Level Normalize](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Level%20Normalize/Level%20Normalize.applescript) | QLab 4.7+ | `Cue/Inspector/Audio Level/Level Normalize/Level Normalize.scpt` |
| [Level Normalize](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Level%20Normalize/Level%20Normalize.applescript) | QLab 5 | `Cue/Inspector/Audio Level/Level Normalize/Level Normalize.scpt` |

Credits · Mic Pool (refactored by Antonio)

</details>

## Related scripts

[Set Level](/Qlab-Scripts/docs/Set-Level/) · [Media Convert](/Qlab-Scripts/docs/Media-Convert/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
