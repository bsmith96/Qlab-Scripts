#!/bin/zsh
cd "${0:A:h}" || exit 1
source_file=$(/usr/bin/osascript -e 'POSIX path of (choose file with prompt "Escolha o projeto de origem (.cues, .qlab4 ou .qlab5)")') || exit 0
base_file=$(/usr/bin/osascript -e 'POSIX path of (choose file with prompt "Escolha uma base nativa da versão de destino.")') || exit 0
engine="QLab Exchange.app/Contents/Resources/engine.sh"
[[ -f "$engine" ]] || engine=Engine/engine.sh
/bin/bash "$engine" convert "$source_file" "$base_file"
result=$?
read -r "?Pressione Enter para fechar."
exit "$result"
