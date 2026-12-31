---
title: "QLab Exchange"
type: application
category: Applications
status: in-review
tags: [qlab, application, applications]
---

[Home](/Qlab-Scripts/docs/Home/) › [Applications](/Qlab-Scripts/docs/Home/#applications)

# 🖥️ QLab Exchange

Convert a copy of a workspace offline between QLab 3 (`.cues`), QLab 4 (`.qlab4`) and QLab 5 (`.qlab5`).

## 🚀 Quick start

**Selection** — A source workspace and a fresh destination. Keep the original workspace with its media.

> [!WARNING]
> The converter does not collect media. Open the copy offline and check routing before connecting outputs.

1. On macOS 13 or later, open `Tools/QLabExchange/QLab Exchange.app`. The bundled engine uses `/usr/bin/python3` with `plistlib.UID` from Apple Command Line Tools.
2. Select the source workspace. Exchange reads the format from the file contents. Choose the destination family and check the proposed version.
3. Keep `Modelos locais` beside the app. The private 3.2.15 and 4.6.10 models are outside version control. If a model is unavailable, use your own native workspace with the command below.
4. Save to a fresh destination. The local catalog uses 5.6.5 for 5.6.6 and 4.6.10 for 4.6.11–12. When the formats already match, the app offers a copy.

**Expected result**

A separate workspace is written for the chosen version. Open it in the target QLab release and confirm the expected cue list.

![QLab Exchange in use](/Qlab-Scripts/wiki/Imagens/Captura%20de%20Tela%202026-12-30%20a%CC%80s%2023.13.18.png)

## How it works

Exchange reads the source format from the file. A target model supplies the destination structure. Matching formats can be copied directly.

## 🧪 Examples and configuration

### Use your own base workspace

Open `Converter.command` and choose the source first, then a native base from the target version. The default output sits beside the source with a version suffix. To specify a different output, run this example in `Tools/QLabExchange` with Python 3.8 or later.

```sh
python3 Engine/convert.py "Show.qlab5" "Base.qlab4" "Show converted.qlab4"
```

Use a fresh destination. The result inherits the base workspace identity, patches, templates and network configuration. Media remains external. Include representative group, fade and audio cues in the base.

Open the copy offline. Verify direct targets, literal IDs in scripts or OSC, routing, effects and group behavior. A structural conversion does not prove playback equivalence. See the [converter source](https://github.com/antoniondc/Qlab-Scripts/tree/master/Tools/QLabExchange).

For older fades going to QLab 5, include a Fade in the base. When converting to an older release, check for audio routes that fell back to patch 1. QLab 3 uses numeric IDs, so review scripts and OSC messages that embed identifiers after conversion.

The six conversion directions have structural tests. Only the 5 → 4 route has a documented comparison with an earlier conversion opened in QLab 4.7. Rehearse the converted copy in its target version before use.

## Troubleshooting

**No model is available.** Create a native base workspace in the destination release. Include representative cues and patch settings, then try the command above.

**Media is offline.** Keep the media folders with the project and check file targets in the converted copy.

## 🛠️ Source files and credits

[Application source and documentation](https://github.com/antoniondc/Qlab-Scripts/tree/master/Tools/QLabExchange)

## Related scripts

[Re-Target Files](/Qlab-Scripts/docs/Re-Target-Files/) · [Apply Cue Template](/Qlab-Scripts/docs/Apply-Cue-Template/)

---

[Script reference](/Qlab-Scripts/docs/Scripts/) · [Customize a preset](/Qlab-Scripts/docs/Recalls/#customize-a-preset) · [Troubleshooting](/Qlab-Scripts/docs/Recovery/) · [Compatibility](/Qlab-Scripts/docs/Compatibility/)
