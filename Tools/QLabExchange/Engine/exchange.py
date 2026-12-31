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


def fields(objects, node):
    return {objects[k.data]: v for k, v in zip(node.get("NS.keys", []), node.get("NS.objects", []))}


def map_workspace(source, base, warnings):
    src, dst = (p[1]["$objects"] for p in (source, base))
    old, new = source[3], base[3]
    settings = fields(src, src[old["settings"].data])
    target = fields(dst, dst[new["settings"].data])
    patches = {}
    count = 0

    def add(value):
        dst.append(value)
        return UID(len(dst) - 1)

    def clone(value):
        return copy_graph(value, src, dst, lambda obj, copy: copy(obj))

    def merge(values, node, collections=()):
        nonlocal count
        for i, key in enumerate(node.get("NS.keys", [])):
            name = dst[key.data]
            if name not in values:
                continue
            value = src[values[name].data]
            default = dst[node["NS.objects"][i].data]
            if isinstance(value, (bool, int, float, str)) and type(value) is type(default):
                node["NS.objects"][i] = add(value)
            elif name in collections and isinstance(value, dict) and isinstance(default, dict):
                node["NS.objects"][i] = clone(values[name])
            else:
                continue
            count += 1

    merge({"highlightRelatedCues": old["highlightRelatedCues"]} if "highlightRelatedCues" in old else {}, base[2])
    if "controller" in old and "controller" in new:
        merge(fields(src, src[old["controller"].data]), dst[new["controller"].data],
              ("cueListIDsOpenedInWindows", "cueIDsOpenedInInspectorWindows", "dashboardSubmasterIds"))
        # Preserve native icons and class names, including the older Titles cue.
        def commands(objects, controller):
            slot = fields(objects, controller).get("keyCommands", NULL)
            if slot.data:
                for ref in objects[slot.data].get("NS.objects", []):
                    command = objects[ref.data]
                    if "className" in command and "key" in command:
                        yield objects[command["className"].data], command

        keys = {kind: item["key"] for kind, item in commands(src, src[old["controller"].data])}
        for kind, command in commands(dst, dst[new["controller"].data]):
            if kind == "TitlesCue" and kind not in keys:
                kind = "TextCue"
            if kind in keys:
                command["key"] = clone(keys[kind])
                count += 1
    for section in ("General", "Audio", "MIDI Controls", "OSC Controls", "Light", "Key Map"):
        if section not in settings or section not in target:
            continue
        values = fields(src, src[settings[section].data])
        node = dst[target[section].data]
        if section == "General" and "cueRowDisplaySize" in values:
            values["displaySize"] = values["cueRowDisplaySize"]
        merge(values, node, ("midiTriggers", "commands"))
        if section == "Key Map":
            for key, ref in fields(dst, node).items():
                if key in values:
                    merge(fields(src, src[values[key].data]), dst[ref.data])

    if base[0] == 3:
        if "Fade" in target and "General" in settings:
            general = fields(src, src[settings["General"].data])
            if "doLiveFadePreview" in general:
                merge({"livePreview": general["doLiveFadePreview"]}, dst[target["Fade"].data])
        if source[0] == 4:
            for section in ("Audio", "Mic", "Camera", "MIDI", "MIDI File", "OSC", "Video"):
                if section in settings and section in target:
                    values = fields(src, src[settings[section].data])
                    allowed = ("names", "clientState") if section == "OSC" else ("patches", "channelNames")
                    merge(values, dst[target[section].data], allowed)
        warnings.add("QLab 3 não oferece cue de fechamento nesta base. Carts viram listas normais.")

    def items(section, key):
        group = fields(src, src[settings[section].data]) if section in settings else {}
        return src[group[key].data].get("NS.objects", []) if key in group else []

    if base[0] == 5:
        # 5.0 has one client per patch and a separate transport field.
        def adapt_network(obj, copy):
            if isinstance(obj, dict) and "NS.keys" in obj:
                data = fields(src, obj)
                if "deviceIdentifier" in data and "clientStates" in data:
                    clients = src[data["clientStates"].data]["NS.objects"]
                    if len(clients) != 1:
                        raise ValueError("QLab 5.0 exige um cliente por patch de rede.")
                    client = fields(src, src[clients[0].data])
                    if "useTcp" in client and src[client["useTcp"].data]:
                        warnings.add("Confira o transporte TCP do patch no QLab 5.0.")
                    converted = {k: copy(data[k]) for k in ("deviceIdentifier", "name", "uniqueID")}
                    converted.update(clientState=copy(clients[0]), networkTransport=transport)
                    return {"$class": copy(obj["$class"]), "NS.keys": [add(k) for k in converted],
                            "NS.objects": list(converted.values())}
                if "buildNumber" in data and "data" in data:
                    converted = copy(obj)
                    converted["NS.objects"][list(data).index("buildNumber")] = build
                    return converted
            return copy(obj)

        network = fields(dst, dst[target["Network"].data])
        refs = dst[network["networkPatches"].data]["NS.objects"]
        incoming = items("Network", "networkPatches")
        if incoming and refs:
            example = fields(dst, dst[refs[0].data])
            build = example["buildNumber"]
            transport = fields(dst, dst[example["data"].data])["networkTransport"]
            refs[:] = copy_graph(incoming, src, dst, adapt_network)
        warnings.add(f"{count} campos transferidos. Confira dispositivos, permissões da base e patches de rede.")
        return patches

    def replace(node, key, value):
        for i, ref in enumerate(node["NS.keys"]):
            if dst[ref.data] == key:
                node["NS.objects"][i] = add(value)
                return
        node["NS.keys"].append(add(key))
        node["NS.objects"].append(add(value))

    def record(values, keys):
        return {"$class": add({"$classname": "NSDictionary", "$classes": ["NSDictionary", "NSObject"]}),
                "NS.keys": [add(k) for k in keys], "NS.objects": [clone(values[k]) for k in keys]}

    for section, key, field, description, keys in (
        ("Audio", "audioOutputPatches", "audioOutputPatchID", "deviceDescription", ("name", "deviceUID")),
        ("MIDI", "midiPatches", "midiPatchID", "deviceDescription", ("name", "uniqueID", "longName")),
        ("Camera", "cameraPatches", "cameraPatchID", "serializedDescription", ("name", "uniqueID", "type", "size")),
    ):
        if section not in target:
            continue
        slot = fields(dst, dst[target[section].data]).get("patches")
        if not slot:
            continue
        for number, ref in enumerate(items(section, key), 1):
            patch = src[ref.data]
            info = fields(src, src[patch[description].data]) if patch.get(description, NULL).data else {}
            if not all(k in info for k in keys) or "uniqueID" not in patch:
                warnings.add(f"{section} {number} sem descrição completa. Confira o dispositivo.")
                continue
            replace(dst[slot.data], number, record(info, keys))
            patches[field, src[patch["uniqueID"].data]] = number

    if "OSC" in target:
        osc = fields(dst, dst[target["OSC"].data])
        number = 0
        for ref in items("Network", "networkPatches"):
            entry = fields(src, src[ref.data])
            if "data" not in entry or not all(k in osc for k in ("clientState", "names")):
                continue
            data = fields(src, src[entry["data"].data])
            clients = src[data["clientStates"].data].get("NS.objects", []) if "clientStates" in data else []
            if not clients and data.get("clientState", NULL).data:
                clients = [data["clientState"]]
            if len(clients) != 1 or not all(k in data for k in ("uniqueID", "name", "deviceIdentifier")):
                continue
            if src[data["deviceIdentifier"].data] not in ("com.figure53.oscmessage", "com.figure53.qlab.5"):
                warnings.add("Patches de fabricantes sem equivalente OSC mantêm a configuração da base.")
                continue
            client = fields(src, src[clients[0].data])
            keys = ("useTcp", "userData", "interface", "host", "port")
            if base[0] == 3:
                keys = ("useTcp", "userData", "host", "port")
            if not all(k in client for k in keys):
                continue
            states = dst[osc["clientState"].data]["NS.objects"]
            if number >= 16:
                warnings.add("Limite de 16 patches OSC atingido.")
                break
            number += 1
            state = add(record(client, keys))
            if number <= len(states):
                states[number - 1] = state
            else:
                states.append(state)
            replace(dst[osc["names"].data], number, src[data["name"].data])
            if "types" in osc:
                replace(dst[osc["types"].data], number, "address")
            patches["networkPatchID", src[data["uniqueID"].data]] = number
    warnings.add(f"{count} campos compatíveis transferidos. Confira dispositivos, níveis, vídeo e luz. Acesso remoto e templates vêm da base.")
    return patches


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
    legacy5 = version_of(base) == "5.0"
    patches = map_workspace(source, base, warnings) if origin > target or (legacy5 and origin == 5) else {}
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
        if legacy5 and "cueTarget" in obj:
            for field in ("buildNumber", "secondColorName", "skipIfDisarmed", "useSecondColor"):
                result.pop(field, None)
            result.setdefault("colorCondition", samples["GroupCue"]["colorCondition"])
            if kind == "AudioCue":
                for field in ("audioOutputPatchID", "lastSeenAudioOutputPatchInfo"):
                    result[field] = sample[field]
                warnings.add("Saídas de áudio direcionadas ao Patch 1 da base 5.0.")
            if kind == "OSCCue" and "path" not in result and "NetworkPath" in samples:
                points = dst[samples["NetworkPath"]["points"].data]
                result["path"] = append(dict(samples["NetworkPath"],
                                             points=append(dict(points, **{"NS.objects": []}))))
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
                if origin == 5:
                    for field in ("audioOutputPatchID", "networkPatchID", "midiPatchID", "cameraPatchID"):
                        if obj.get(field, NULL).data:
                            number = patches.get((field, src[obj[field].data]))
                            if number:
                                result["patch"] = append(number)
                            else:
                                warnings.add(f"Confira {field} sem correspondência em {kind}.")
                if kind == "AudioCue" and "patch" not in result:
                    result["patch"] = append(1)
                    warnings.add("Patch 1 aplicado a áudio sem correspondência na base.")
                if target == 3:
                    result["didLoadDefaults"] = False
                    if kind == "GroupCue":
                        mode = obj.get("groupMode", NULL)
                        if (src[mode.data] if isinstance(mode, UID) else mode) == 5:
                            result["groupMode"] = append(0)
                            for field in ("cart", "cartRows", "cartColumns"):
                                result.pop(field, None)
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
        if origin == target and kind != "Fade":
            return result
        if kind == "Fade" and "shapes" in obj and (target < 5 or legacy5):
            shapes = src[obj["shapes"].data]
            for field in ("domain", "upShape", "downShape"):
                result[field] = copy(shapes[field])
            mode = obj["fadeType"]
            if isinstance(mode, UID):
                mode = src[mode.data]
            result["fadeType"] = append("relative" if mode == 1 else "absolute")
            for field in ("shapes", "repeater", "path", "fadeMode"):
                result.pop(field, None)
        elif kind == "Fade" and target == 5 and not legacy5 and "shapes" not in obj:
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
