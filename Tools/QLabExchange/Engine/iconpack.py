import struct
import sys
from pathlib import Path

def chunk(tag, data):
    return tag.encode() + struct.pack(">I", len(data)+8) + data

icons = []
for size, tags in [(16, ("icp4","ic11")), (32, ("icp5","ic12")), (128, ("ic07","ic13")), (256, ("ic08","ic14")), (512, ("ic09","ic10"))]:
    for suffix, tag in zip(("", "@2x"), tags):
        path = Path(sys.argv[1]) / f"icon_{size}x{size}{suffix}.png"
        icons.append(chunk(tag, path.read_bytes()))
Path(sys.argv[2]).write_bytes(chunk("icns", b"".join(icons)))
