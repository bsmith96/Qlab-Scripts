"""Read-only QLab V4/V5 source comparison. Python 3.8+."""
import argparse
import difflib
from pathlib import Path
import re


def source(path, major):
    data = path.read_bytes()
    encoding = "utf-16" if data.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"
    result = []
    for line in data.decode(encoding).splitlines():
        line = line.strip()
        if not line or line.startswith("--"):
            continue
        # Restrict substitutions to known syntax. Preserve case and quoted data.
        line = re.sub(r'(?i)(application\s+id\s+)"com\.figure53\.qlab\.' + major + '"',
                      r'\1"QLab.VERSION"', line)
        line = re.sub(r'(?i)^(property\s+QLAB_COMPATIBILITY\s*:\s*)"' + major + '"',
                      r'\1"VERSION"', line)
        line = re.sub(r"(?i)^(set QS_CONTEXT to \w+'s beginExecution\()" + major + ",",
                      r"\1VERSION,", line)
        result.append(line)
    return result


def compare(root, detail=False):
    trees = []
    for major in ("4", "5"):
        folder = root / ("V" + major)
        if not folder.is_dir():
            raise ValueError(f"Pasta ausente: {folder}")
        trees.append({p.relative_to(folder): p for p in folder.rglob("*.applescript") if p.is_file()})
    left, right = trees
    pairs = left.keys() & right.keys()
    changes = []
    for name in sorted(pairs):
        a, b = source(left[name], "4"), source(right[name], "5")
        if a != b:
            changes.append(name)
            print(f"Revisar  {name}")
            if detail:
                print("\n".join(difflib.unified_diff(a, b, f"V4/{name}", f"V5/{name}", lineterm="")))
    for name in sorted(left.keys() ^ right.keys()):
        print(f"Só V{4 if name in left else 5}   {name}")
    print(f"{len(pairs)} pares, {len(changes)} divergentes, "
          f"{len(left.keys() ^ right.keys())} sem par")
    return changes


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--diff", action="store_true", help="Mostrar trechos divergentes")
    parser.add_argument("--scripts", type=Path, default=Path(__file__).resolve().parents[2] / "Scripts")
    options = parser.parse_args()
    try:
        compare(options.scripts, options.diff)
    except (OSError, UnicodeError, ValueError) as exc:
        parser.error(str(exc))
