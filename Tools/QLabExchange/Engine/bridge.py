import sys
from pathlib import Path
from exchange import workspace, version_of, convert, EXTENSIONS
from convert import save_new


def inspect(data):
    parsed = workspace(data)
    return version_of(parsed)


def main(args):
    source = Path(args[0]).read_bytes()
    origin = inspect(source)
    if len(args) == 1:
        print(origin)
        return
    output = Path(args[2])
    destination = args[5]
    if origin == args[3] == args[4] and destination != origin:
        if output.suffix.lower() != EXTENSIONS[int(origin[0])]:
            raise ValueError("Extensão incorreta para o destino.")
        save_new(output, source)
        print(f"Cópia salva no formato {origin} para testar no QLab {destination}.")
        return
    base = Path(args[1]).read_bytes()
    target = inspect(base)
    output = Path(args[2])
    if [origin, target] != args[3:5]:
        raise ValueError("Versão alterada. Selecione novamente os arquivos.")
    if output.suffix.lower() != EXTENSIONS[int(target[0])]:
        raise ValueError("Extensão incorreta para o destino.")
    data, rows, warnings = convert(source, base, output.stem)
    save_new(output, data)
    print(f"QLab {origin} → {target}  ·  {len(rows)} entradas verificadas")
    if destination != target:
        print(f"Compatibilidade com QLab {destination} ainda não verificada.")
    for warning in warnings:
        print("•", warning)


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except FileExistsError:
        sys.exit("Este arquivo já existe. Escolha um nome novo.")
    except Exception as error:
        sys.exit(f"Não foi possível processar o workspace. {error}")
