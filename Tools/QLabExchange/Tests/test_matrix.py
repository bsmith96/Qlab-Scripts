"""Run six file conversions in a temporary directory and check the saved sessions."""
import itertools
import subprocess
import sys
import tempfile
from pathlib import Path

from exchange import EXTENSIONS, inventory, workspace


def signature(path):
    version, _, _, _, archive = workspace(path.read_bytes())
    rows = inventory(archive)
    indexes = {row[0]: index for index, row in enumerate(rows)}
    return version, [(indexes.get(parent), order, kind, indexes.get(target))
                     for _, parent, order, kind, target in rows]


def main(paths):
    files = {signature(path)[0]: path for path in paths}
    if set(files) != {3, 4, 5}:
        sys.exit("Informe uma sessão nativa de cada versão.")
    with tempfile.TemporaryDirectory() as directory:
        for origin, target in itertools.permutations(files, 2):
            output = Path(directory) / f"{origin}-{target}{EXTENSIONS[target]}"
            cmd = [sys.executable, Path(__file__).resolve().parents[1] / "Engine/convert.py",
                   files[origin], files[target], output]
            subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL)
            if signature(output) != (target, signature(files[origin])[1]):
                raise ValueError(f"Estrutura divergente em {output.name}")
            saved = output.read_bytes()
            if subprocess.run(cmd, capture_output=True).returncode == 0 or output.read_bytes() != saved:
                raise ValueError("Falha na proteção contra sobrescrita")
            print(f"{origin} → {target} OK")


if __name__ == "__main__":
    main(list(map(Path, sys.argv[1:])))
