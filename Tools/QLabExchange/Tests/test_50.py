"""Run with PYTHONPATH=Engine python3 Tests/test_50.py and the local QLab 5.0 base."""
from pathlib import Path

from exchange import class_name, convert, fields, inventory, version_of, workspace

root = Path(__file__).resolve().parents[1]
base = (root / "Modelos locais/5.0.qlab5").read_bytes()


def scripts(parsed):
    z = parsed[-1]["$objects"]
    return {z[x["uniqueID"].data]: z[x["source"].data] for x in z
            if isinstance(x, dict) and "source" in x and "cueTarget" in x}


def check(source, output):
    old = workspace(source)
    result = workspace(output)
    assert version_of(result) == "5.0"
    _, archive, _, slots, cues = result
    objects = archive["$objects"]
    minimum = objects[slots["QLabRequireMinimumVersion"].data]
    assert objects[minimum["versionString"].data] == "5.0"
    assert objects[slots["QLabBuildNumber"].data] == minimum["buildNumber"] == 5000
    assert inventory(old[-1]) == inventory(cues)
    assert scripts(old) == scripts(result)

    def dictionary(ref):
        return fields(objects, objects[ref.data])

    settings = dictionary(slots["settings"])
    patches = dictionary(settings["Network"])["networkPatches"]
    network_ids = set()
    for item in objects[patches.data]["NS.objects"]:
        patch = dictionary(item)
        data = dictionary(patch["data"])
        assert "clientState" in data and "clientStates" not in data
        assert objects[patch["buildNumber"].data] == 5000
        network_ids.add(objects[data["uniqueID"].data])
    outputs = dictionary(settings["Audio"])["audioOutputPatches"]
    audio_ids = {objects[objects[t.data]["uniqueID"].data] for t in objects[outputs.data]["NS.objects"]}
    z = cues["$objects"]
    for x in z:
        if not isinstance(x, dict) or "$class" not in x:
            continue
        kind = class_name(z, x)
        if kind == "Fade":
            assert "shapes" not in x and {"upShape", "downShape", "domain"} <= x.keys()
            assert z[x["fadeType"].data] in ("absolute", "relative")
        if kind == "OSCCue":
            assert z[x["networkPatchID"].data] in network_ids
        if kind == "AudioCue":
            assert z[x["audioOutputPatchID"].data] in audio_ids
            assert "audioMapID" not in x
    print(len(inventory(cues)), "entries,", len(scripts(result)), "scripts OK")


if __name__ == "__main__":
    for name in ("Default v5", "Default v5_Free"):
        source = (root.parents[1] / "Templates" / (name + ".qlab5")).read_bytes()
        check(source, convert(source, base, name)[0])
