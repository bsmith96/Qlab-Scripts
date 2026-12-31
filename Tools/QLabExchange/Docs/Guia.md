# QLab Exchange 0.7.0

Conversor offline de sessões com Python 3.8+ e biblioteca padrão. No Mac, abra **Converter.command** e escolha primeiro a origem e depois uma sessão nativa da versão desejada. O novo arquivo fica junto à origem, com sufixo _QLab3, _QLab4 ou _QLab5. Se o nome existir, use outro destino pelo Terminal.

## Terminal

Na pasta do projeto, execute por exemplo

    python3 Engine/convert.py "Show.qlab5" "Base.qlab4" "Show convertido.qlab4"
    python3 Engine/convert.py "Show.qlab4" "Base.cues"
    python3 Engine/convert.py "Show.cues" "Base.qlab5"

Use uma base própria, de preferência do mesmo show, com exemplos dos tipos de cue usados. A versão é lida do conteúdo. A identidade, as permissões de rede, os templates e os ajustes sem correspondência vêm da base. As listas da origem substituem as da base na nova cópia. A mídia continua externa. Mantenha a estrutura de pastas. O programa não dispara cues nem executa scripts.

## Compatibilidade

Em 5 → 4, o Exchange transfere ajustes gerais, tamanho das linhas, layout, atalhos compartilhados, controles MIDI e OSC, limites de áudio e modo de exibição dos níveis de luz. Associa dispositivos de áudio, câmera e MIDI pela ordem dos patches com descrição compatível. Converte destinos OSC genéricos e QLab com um cliente em endereços numerados. Confira os patches de fabricantes, mapas de áudio, efeitos, superfícies de vídeo e patch de luz separadamente. O teste com 4.2.4 verifica o arquivo gravado pelo conversor. As outras cinco rotas são experimentais. Os testes estruturais não verificam abertura, efeitos ou reprodução no aplicativo.

3 usa .cues e IDs numéricos em texto. A saída para 3 renumera os cues e ajusta id_index. Na saída de 3 para 4 ou 5 são gerados UUIDs. O programa remapeia targets diretos. Revise IDs e nomes de aplicativos escritos dentro de scripts e mensagens OSC.

A base orienta a seleção de campos. Uma classe ausente pode conservar dados da origem incompatíveis. Na conversão para versões antigas, áudio sem patch correspondente pode receber patch 1. Em 5, o programa usa o patch de um exemplo de áudio da base quando disponível. Confira grupos Playlist, fades, efeitos, rede, vídeo, cart e roteamento. Uma base 5 com fades é necessária para converter fades antigos. O programa não implementa equivalência completa de recursos exclusivos de cada versão.

## Estrutura e testes

- exchange.py lê os dois arquivos NSKeyedArchiver, adapta os objetos, reconstrói referências compartilhadas e verifica o resultado.
- convert.py fornece a interface de linha de comando e publica um arquivo novo por hard link em volume compatível, como APFS.
- Converter.command abre os seletores nativos de arquivos no macOS.
- test_matrix.py gera as seis combinações em pasta temporária, compara tipo, ordem, hierarquia e targets e testa recusa de sobrescrita.

Para reproduzir os testes, forneça três sessões próprias

    PYTHONPATH=Engine python3 Tests/test_matrix.py "Base.cues" "Base.qlab4" "Base.qlab5"

Exemplo de versão 3 usado no desenvolvimento: Captain Slog, Two-act play, do [QLab Cookbook](https://qlab.app/cookbook/captain-slog/). Os projetos de teste e as mídias não estão no pacote.

## Aplicativo macOS

Abra **QLab Exchange.app**. Arraste um ou vários workspaces para a fila ou use **Adicionar…**. No macOS 13 ou superior, use também ⌘O. Você pode mudar a versão de destino sem perder a seleção. O botão × remove uma origem da fila sem apagar o arquivo.

Para um arquivo, escolha o nome de saída. Com vários, escolha uma vez a pasta de destino. Nomes repetidos recebem um número. Arquivos já na versão escolhida ficam na fila. Cada conversão bem-sucedida remove apenas a respectiva origem. Se ocorrer uma falha, confira o relatório e tente novamente.

No macOS 10.8 a 12, arraste ou selecione as origens, depois escolha uma base para o lote. As cópias ficam junto das origens. Se o destino já existir, a origem permanece na fila.

### Versões de destino

Na interface moderna, QLab 3 usa 3.2.15 e QLab 4 usa 4.7. Apenas o QLab 5 mostra subversões. O destino 5.6.6 utiliza o formato 5.6.5. O modelo 5.6.5 exige QLab 5.5 ou posterior.

Para a versão 5.0, o Exchange usa Modelos locais/5.0.qlab5. A conversão experimental de 5.6.5 para 5.0 transfere ajustes comuns, transforma as curvas de fade e adapta patches de rede de cliente único. Patches com vários clientes interrompem a conversão. Os cues de áudio usam o Patch 1 da base. Confira as saídas, a mídia externa, os comandos de rede e as permissões herdadas antes de executar qualquer cue. A abertura no QLab 5.0 requer teste no aplicativo.

Mantenha a pasta privada Modelos locais junto do app. Para QLab 3, o Exchange prefere Default v3.cues e aceita 3.2.15.cues na ausência dele. Carts tornam-se listas normais, conservando nomes e ordem dos cues. O conversor transfere atalhos compartilhados, comandos de criação, cue de abertura e demais ajustes gerais compatíveis. A base v3 não oferece o cue de fechamento. Confira os patches e scripts antes de usar a saída.

O app usa seletores de arquivos do macOS 10.8 ao 12 e SwiftUI a partir do 13.

O app inclui Python 3.11.9 universal e Python 3.7.3 com plistlib atualizado para o macOS 10.8. Use apenas sessões confiáveis. A compilação baixa os pacotes oficiais com verificação SHA-256. Para compilar offline, indique a pasta dos dois instaladores em PYTHON_PKG_DIR. Os alvos de compilação são 10.8 em Intel e 11 em Apple Silicon. Ainda falta testar a execução em sistemas antigos. Para recompilar, execute **build.command** com Swift, Clang e Python 3 instalados. A assinatura é local.
