"""Bind legacy command paths only inside an isolated Manager snapshot."""
import shlex
import sys
from pathlib import Path

snapshot, runtime = map(Path, sys.argv[1:])
binary = runtime / "bin"


def command(name):
    return shlex.quote(str(binary / name)).replace("\\", "\\\\").replace('"', '\\"')


def bind(path):
    raw = path.read_bytes()
    encoding = "utf-16" if raw.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8"
    original = raw.decode(encoding)
    text = original.replace("PATH=/opt/homebrew/bin:/usr/local/bin:", "PATH=" + command("") + ":")
    text = text.replace("/usr/bin/python3 -B ", command("python3") + " -B ")
    text = text.replace("/usr/local/bin/r128x-cli ", command("measure-lufs") + " ")
    text = text.replace("'/usr/bin/swift',str(resource('Native', 'midi.swift'))", "str(resource('Native', 'midi'))")
    if text != original:
        path.write_bytes(text.encode(encoding))


scripts = snapshot / "Scripts"
for path in scripts.rglob("*.applescript"):
    if path.name in {"Applescript Utilities.applescript", "Devamp Beat Grid.applescript",
                     "Show Logger.applescript", "Level Normalize.applescript",
                     "Trim Audio Silence.applescript"} and path.relative_to(scripts).parts[0] not in {"Recall Script", "Recall Scripts"}:
        bind(path)
for name in ("logger.py", "OpenProject.applescript"):
    path = snapshot / "Show Logger Runtime Source" / name
    if path.is_file():
        bind(path)
