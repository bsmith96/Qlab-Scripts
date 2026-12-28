"""QLab Exchange • Python 3.8+"""
import argparse
import os
import plistlib
import sys
import tempfile
from pathlib import Path

from exchange import EXTENSIONS, convert, workspace


def save_new(path, data):
    with tempfile.NamedTemporaryFile(dir=path.parent) as file:
        file.write(data)
        file.flush()
        os.link(file.name, path)


def main():
    parser = argparse.ArgumentParser(description="QLab Exchange • versões 3, 4 e 5")
    parser.add_argument("source", type=Path, help="Sessão de origem")
    parser.add_argument("base", type=Path, help="Sessão nativa da versão de destino")
    parser.add_argument("output", nargs="?", type=Path, help="Novo arquivo de saída")
    args = parser.parse_args()
    source = args.source.read_bytes()
    base = args.base.read_bytes()
    origin = workspace(source)[0]
    target = workspace(base)[0]
    extension = EXTENSIONS[target]
    output = args.output or args.source.with_name(f"{args.source.stem}_QLab{target}{extension}")
    if output.suffix.lower() != extension:
        parser.error(f"O destino precisa da extensão {extension}")
    data, rows, warnings = convert(source, base, output.stem)
    save_new(output, data)
    print(f"QLab {origin} → {target} | {len(rows)} entradas | {sum(r[4] is not None for r in rows)} targets")
    print(output)
    for warning in warnings:
        print("•", warning)


if __name__ == "__main__":
    try:
        main()
    except FileExistsError:
        sys.exit("Destino existente. Escolha um novo nome.")
    except (OSError, ValueError, TypeError, KeyError, IndexError, RecursionError,
            AttributeError, plistlib.InvalidFileException) as error:
        sys.exit(f"Falha na conversão: {error}")
