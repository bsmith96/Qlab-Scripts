import uuid
import plistlib
from collections import defaultdict

UID = plistlib.UID
NULL = UID(0)


def archive_dump(value):
    return plistlib.dumps(value, fmt=plistlib.FMT_BINARY)


def workspace(data):
    archive = plistlib.loads(data)
    objects = archive["$objects"]
    root = objects[archive["$top"]["root"].data]
    slots = dict(zip((objects[key.data] for key in root["NS.keys"]), root["NS.objects"]))
    version = objects[slots["QLabShortVersionString"].data]
    major = int(version.split(".")[0])
    if major not in (3, 4, 5):
        raise ValueError(f"Versão incompatível: {version}")
    inner = plistlib.loads(objects[slots["cueLists"].data]["NS.data"])
    return major, archive, root, slots, inner


def class_name(objects, obj):
    return objects[obj["$class"].data]["$classname"]


def inventory(archive):
    objects = archive["$objects"]
    rows = []
    seen = set()

    def walk(ref, parent):
        cue = objects[ref.data]
        children = objects[cue["cues"].data]["NS.objects"]
        for position, child_ref in enumerate(children):
            child = objects[child_ref.data]
            key = objects[child["uniqueID"].data]
            if key in seen:
                raise ValueError(f"Duplicate cue ID: {key}")
            seen.add(key)
            target = child["cueTarget"]
            target_id = objects[objects[target.data]["uniqueID"].data] if target.data else None
            rows.append((key, parent, position, class_name(objects, child), target_id))
            if "cues" in child:
                walk(child_ref, key)
    walk(archive["$top"]["root"], None)
    return rows


def copy_graph(root, source, destination, transform):
    refs = {0: NULL}

    def copy(value):
        if isinstance(value, UID):
            index = value.data
            if index not in refs:
                slot = len(destination)
                refs[index] = UID(slot)
                destination.append(None)
                destination[slot] = transform(source[index], copy)
            return refs[index]
        if isinstance(value, dict):
            return {key: copy(item) for key, item in value.items()}
        if isinstance(value, list):
            return [copy(item) for item in value]
        return value
    return copy(root)



EXTENSIONS = {3: ".cues", 4: ".qlab4", 5: ".qlab5"}


def version_of(parsed):
    _, archive, _, slots, _ = parsed
    return archive["$objects"][slots["QLabShortVersionString"].data]


def convert(source_data, base_data, name):
    source = workspace(source_data)
    origin, _, _, _, source_archive = source
    base = workspace(base_data)
    target, outer, root, slots, base_archive = base
    if version_of(source) == version_of(base):
        raise ValueError("Escolha uma base de outra versão")
    src = source_archive["$objects"]
    dst = base_archive["$objects"]
    rows = inventory(source_archive)
    if not rows:
        raise ValueError("Origem sem listas")
    ids = {}
    for index, (key, *_) in enumerate(rows):
        if target == 3:
            ids[key] = str(index)
        elif origin == 3:
            ids[key] = str(uuid.uuid4()).upper()
        else:
            ids[key] = key
    expected = [(ids[key], ids.get(parent), position, kind, ids.get(link, link))
                for key, parent, position, kind, link in rows]
    samples = {}
    schema = defaultdict(set)
    native_cues = {}
    for obj in dst:
        if not isinstance(obj, dict) or "$class" not in obj:
            continue
        kind = class_name(dst, obj)
        samples.setdefault(kind, obj)
        schema[kind].update(obj)
        if "cueTarget" in obj and "uniqueID" in obj and 3 not in (origin, target):
            native_cues[dst[obj["uniqueID"].data]] = obj
    warnings = set()
    if origin == target:
        warnings.add("Conversão experimental entre subversões. Confira os recursos e patches no destino.")
    if 3 in (origin, target):
        warnings.add("IDs remapeados. Confira referências literais em scripts e OSC.")
    if any(row[3] == "ScriptCue" for row in rows):
        warnings.add("Scripts mantidos como texto. Confira a versão do aplicativo nos scripts.")
    if any(row[3] == "OSCCue" for row in rows):
        warnings.add("Confira patches, comandos e parâmetros de rede no destino.")

    def append(value):
        dst.append(value)
        return UID(len(dst) - 1)

    def translate(obj, copy):
        if not isinstance(obj, dict) or "$class" not in obj:
            return copy(obj)
        kind = class_name(src, obj)
        sample = samples.get(kind, {})
        keys = schema.get(kind, set(obj))
        if kind.startswith("NS"):
            return copy(obj)
        if not sample:
            warnings.add(f"Classe sem exemplo na base: {kind}")
        if kind == "WaitCue" and not sample and "MemoCue" in schema:
            keys = schema["MemoCue"] | {"duration"}
        result = {key: copy(value) for key, value in obj.items() if key in keys}
        if "cueTarget" in obj:
            key = src[obj["uniqueID"].data]
            previous = native_cues.get(key, {})
            if previous and class_name(dst, previous) == kind:
                for field in keys - obj.keys():
                    if field in previous:
                        result[field] = previous[field]
            if key in ids and ids[key] != key:
                result["uniqueID"] = append(ids[key])
            link = obj.get("cueTarget", NULL)
            if link.data:
                target_key = src[src[link.data]["uniqueID"].data]
                if target_key not in ids:
                    raise ValueError(f"Target fora da sessão: {target_key}")
                if ids[target_key] != target_key:
                    result["cueTargetUniqueID"] = append(ids[target_key])
            elif obj.get("cueTargetUniqueID", NULL).data:
                target_key = src[obj["cueTargetUniqueID"].data]
                if target_key in ids:
                    result["cueTargetUniqueID"] = append(ids[target_key])
                else:
                    warnings.add(f"Target pendente em {key}")
            if origin == target:
                return result
            if target < 5:
                result["savedToDisk"] = True
                alias = src[obj.get("fileTarget", NULL).data]
                if origin == 5:
                    path = alias.get("relativePath", NULL) if isinstance(alias, dict) else NULL
                    result["relativePath"] = copy(path)
                if kind == "AudioCue" and "patch" not in result:
                    result["patch"] = append(1)
                    warnings.add("Patch 1 aplicado a áudio sem correspondência na base.")
                if target == 3:
                    result["didLoadDefaults"] = False
            else:
                for field in ("buildNumber", "secondColorName", "skipIfDisarmed", "useSecondColor"):
                    default = sample.get(field, samples["GroupCue"].get(field))
                    if default is not None:
                        result.setdefault(field, default)
                if kind == "AudioCue":
                    for field in ("audioOutputPatchID", "audioMapID", "lastSeenAudioOutputPatchInfo"):
                        if field in sample:
                            result.setdefault(field, sample[field])
                    warnings.add("Confira o patch de áudio herdado da base 5.")
                if obj.get("fileTarget", NULL).data and obj.get("relativePath", NULL).data:
                    alias = dst[result["fileTarget"].data]
                    dst.append(dict(alias, relativePath=copy(obj["relativePath"])))
                    result["fileTarget"] = UID(len(dst) - 1)
            if kind == "OSCCue" and target == 3 and origin == 5 and obj.get("oscString", NULL).data:
                result["rawString"] = copy(obj["oscString"])
                result.setdefault("messageType", append(2))
                result.setdefault("patch", append(1))
            if kind == "OSCCue" and target == 5 and obj.get("rawString", NULL).data:
                result["oscString"] = copy(obj["rawString"])
        if origin == target:
            return result
        if kind == "Fade" and origin == 5:
            shapes = src[obj["shapes"].data]
            for field in ("domain", "upShape", "downShape"):
                result[field] = copy(shapes[field])
            mode = obj["fadeType"]
            if isinstance(mode, UID):
                mode = src[mode.data]
            result["fadeType"] = append("relative" if mode == 1 else "absolute")
            for field in ("shapes", "repeater", "path", "fadeMode"):
                result.pop(field, None)
        elif kind == "Fade" and target == 5:
            if "FadeShapesFunction" not in samples:
                raise ValueError("Use uma base QLab 5 com um Fade configurado")
            shapes = dict(samples["FadeShapesFunction"])
            for field in ("domain", "upShape", "downShape"):
                shapes[field] = copy(obj[field])
            result["shapes"] = append(shapes)
            mode = int(src[obj["fadeType"].data] == "relative")
            result["fadeType"] = append(mode) if isinstance(sample["fadeType"], UID) else mode
            for field in ("fadeMode", "path", "repeater"):
                if field in sample:
                    result.setdefault(field, NULL if field != "fadeMode" else sample[field])
            warnings.add("Confira o modo e as curvas dos fades no QLab 5.")
        elif kind == "F53Effect" and origin == 5:
            result = {"$class": copy(obj["$class"]), "state": copy(obj["state"]),
                      "uniqueID": copy(obj["identifier"]), "uniqueIDofCopySource": NULL}
        elif kind == "F53Effect" and target == 5:
            result = {"$class": copy(obj["$class"]), "state": copy(obj["state"]),
                      "identifier": copy(obj["uniqueID"]),
                      "frameIdentifier": append("Audio-" + str(uuid.uuid4()).upper())}
        elif kind == "AudioLevelMatrix" and target < 5:
            result.setdefault("channelNames", NULL)
            result.setdefault("name", NULL)
        return result

    imported = copy_graph(source_archive["$top"], src, dst, translate)
    compacted = [dst[0]]
    top = copy_graph(imported, dst, compacted, lambda obj, copy: copy(obj))
    inner = dict(base_archive, **{"$top": top, "$objects": compacted})
    objects = outer["$objects"]
    objects[slots["cueLists"].data]["NS.data"] = archive_dump(inner)
    metadata = {"workspaceName": name, "totalCues": len(expected),
                "selectedCueListID": expected[0][0], "id_index": len(expected) + 1}
    for i, key in enumerate(root["NS.keys"]):
        field = objects[key.data]
        if field in metadata:
            root["NS.objects"][i] = UID(len(objects))
            objects.append(metadata[field])
    data = archive_dump(outer)
    parsed = workspace(data)
    if version_of(parsed) != version_of(base) or inventory(parsed[-1]) != expected:
        raise ValueError("Falha na verificação de IDs, tipos, hierarquia ou targets")
    return data, expected, sorted(warnings)
