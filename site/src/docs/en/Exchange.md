[Home](Home)  ›  [Guide index](Contents)

# 🔄 QLab Exchange

**0.2 · Experimental conversion** · Use Python 3.8+ and the standalone `QLabExchange` folder. Manager does not install this tool.

Open `Converter.command` on macOS. Choose a source and a native base workspace for the destination version. For an explicit output, run from the converter folder.

```sh
python3 convert.py "Show.qlab5" "Base.qlab4" "Show converted.qlab4"
```

Use a fresh destination. The result inherits the base workspace identity, patches, templates and network configuration. Media remains external. Include representative group, fade and audio cues in the base.

Open the copy offline. Verify direct targets, literal IDs in scripts or OSC, routing, effects and group behavior. A structural conversion does not prove playback equivalence. See the [converter source](https://github.com/antoniondc/Qlab-Scripts/tree/master/QLabExchange).
