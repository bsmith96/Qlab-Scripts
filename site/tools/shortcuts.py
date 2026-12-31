"""Extract enabled hotkeys from the two Default templates. Run from site/."""
import json
import plistlib
from pathlib import Path

scripts = json.loads(Path("src/scripts.json").read_text())
aliases = {s.lower(): s for s in scripts}
aliases.update({"level normalization": "Level Normalize", "toggle arm": "QLab Multi Toggle",
                "toggle autoload": "QLab Multi Toggle", "toggle flag": "QLab Multi Toggle",
                "toggle skip if disarmed": "QLab Multi Toggle"})
prefixes = {"add cue - ": "Add Cue", "switch list cue ": "Switch List Cue",
            "navigate": "Navigate Cues", "set level ": "Set Level"}
keys = {}

def scan(value, version):
    if isinstance(value, bytes) and value.startswith(b"bplist00"):
        scan(plistlib.loads(value), version)
    elif isinstance(value, list):
        for item in value:
            scan(item, version)
    elif isinstance(value, dict):
        objects = value.get("$objects", [])
        for obj in objects:
            if not isinstance(obj, dict) or "hotKey" not in obj:
                continue
            def read(field):
                ref = obj.get(field)
                return objects[ref.data] if isinstance(ref, plistlib.UID) else ref
            key = read("hotKey")
            name = read("name")
            if not read("useHotKey") or not isinstance(name,str) or not isinstance(key,dict):
                continue
            normalized = name.lower()
            title = aliases.get(normalized) or next((v for k,v in prefixes.items() if normalized.startswith(k)),None)
            char = key.get("QLActionKeyKeyCharacter",0)
            if not title or not char:
                continue
            mods = "".join(symbol for mod,symbol in [("Control","⌃"),("Option","⌥"),("Shift","⇧"),("Command","⌘")] if key.get("QLActionKey"+mod))
            cap = {32:"Space",33:"1",38:"7",123:"[",125:"]",43:"="}.get(char,chr(char).upper())
            if 63236 <= char <= 63254:
                cap = f"F{char-63235}"
            keys.setdefault(title,{}).setdefault(name,{})[version] = mods+cap
        for item in value.values():
            scan(item,version)

for v in (4,5):
    scan(plistlib.loads(Path(f"../Templates/Default v{v}.qlab{v}").read_bytes()),v)
Path("src/hotkeys.json").write_text(json.dumps(keys,ensure_ascii=False,indent=2)+"\n")
