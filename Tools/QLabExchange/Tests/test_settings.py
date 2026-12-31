"""Run with PYTHONPATH=Engine python3 Tests/test_settings.py."""
from pathlib import Path
from exchange import convert, fields, workspace, class_name

root = Path(__file__).resolve().parents[1]
templates = root.parents[1] / "Templates"
source = (templates / "Default v5.qlab5").read_bytes()


def read(data):
    _, archive, _, slots, cues = workspace(data)
    objects = archive["$objects"]

    def decode(ref):
        obj = objects[ref.data]
        if isinstance(obj, dict):
            if "NS.keys" in obj:
                return {k: decode(v) for k, v in fields(objects, obj).items()}
            if "NS.objects" in obj:
                return list(map(decode, obj["NS.objects"]))
        return obj
    return decode(slots["settings"]), decode(slots["controller"]), cues["$objects"]


old, layout, _ = read(source)
for path in [templates / "Default v4.qlab4", *root.glob("Modelos locais/*.qlab4")]:
    base = path.read_bytes()
    initial, _, _ = read(base)
    data, _, _ = convert(source, base, "Teste")
    settings, controller, cues = read(data)
    for key in ("panicDuration", "startCueNumber", "closeCueNumber", "autoLoad"):
        assert settings["General"][key] == old["General"][key], key
    assert settings["General"]["displaySize"] == old["General"]["cueRowDisplaySize"]
    assert controller["heightOfDeck"] == layout["heightOfDeck"]
    assert settings["Key Map"]["go"] == old["Key Map"]["go"]
    assert settings["MIDI Controls"] == old["MIDI Controls"]
    assert settings["OSC Controls"]["useOSC"] == initial["OSC Controls"]["useOSC"]
    assert settings["Audio"]["patches"][1]["deviceUID"] == "BuiltInSpeakerDevice"
    assert settings["MIDI"]["patches"][1]["name"] == "Bus 1"
    for cue in cues:
        if isinstance(cue, dict) and "$class" in cue and class_name(cues, cue) == "OSCCue":
            assert cues[cue["patch"].data] in settings["OSC"]["names"]
    print(path.name, "OK")
