#!/bin/zsh
cd "${0:A:h}" || exit 1
source_file=$(/usr/bin/osascript -e 'POSIX path of (choose file with prompt "Escolha o projeto de origem (.cues, .qlab4 ou .qlab5)")') || exit 0
base_file=$(/usr/bin/osascript -e 'POSIX path of (choose file with prompt "Escolha uma base nativa da versão de destino. O resultado herdará as configurações dela.")') || exit 0
if ! command -v python3 >/dev/null; then
    print "Instale o Python 3.8 ou superior."
    exit 1
fi
python3 Engine/convert.py "$source_file" "$base_file"
result=$?
read -r "?Pressione Enter para fechar."
exit "$result"
