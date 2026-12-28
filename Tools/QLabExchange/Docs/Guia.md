# QLab Exchange 0.3

Conversor offline de sessões com Python 3.8+ e biblioteca padrão. No Mac, abra **Converter.command** e escolha primeiro a origem e depois uma sessão nativa da versão desejada. O novo arquivo fica junto à origem, com sufixo _QLab3, _QLab4 ou _QLab5. Se o nome existir, use outro destino pelo Terminal.

## Terminal

Na pasta do projeto, execute por exemplo

    python3 Engine/convert.py "Show.qlab5" "Base.qlab4" "Show convertido.qlab4"
    python3 Engine/convert.py "Show.qlab4" "Base.cues"
    python3 Engine/convert.py "Show.cues" "Base.qlab5"

Use uma base própria, de preferência do mesmo show, com exemplos dos tipos de cue usados. A versão é lida do conteúdo. A saída herda configurações, identidade do workspace, permissões de rede, patches e templates da base. As listas da origem substituem as da base na nova cópia. A mídia continua externa. Mantenha a estrutura de pastas. O programa não dispara cues nem executa scripts.

## Compatibilidade

5 → 4 reproduziu o resultado binário do conversor anterior no teste com a Vibre. O arquivo convertido pelo método anterior abriu no QLab 4.7. As outras cinco rotas são experimentais. Os testes estruturais não verificam abertura, efeitos ou reprodução no aplicativo.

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

Abra **QLab Exchange.app** e selecione a origem. O app identifica a versão pelo conteúdo. Ao selecionar a família, o menu começa na versão mais recente do catálogo local. O catálogo é fixo. Destinos 5.6.6 e 4.6.11–12 usam respectivamente formatos 5.6.5 e 4.6.10, sem alterar o número interno. Se a origem já tiver esse formato, o app oferece uma cópia. Teste a compatibilidade antes do uso.

Os modelos Default 4.7 e 5.6.5 vêm de Templates. Mantenha a pasta privada Modelos locais junto do app para os formatos 3.2.15.cues e 4.6.10.qlab4. Esses modelos locais não são versionados. Confira as permissões de rede, scripts e patches herdados antes de usar qualquer saída.

O pacote inclui o motor Python e requer macOS 13+ e /usr/bin/python3 com plistlib.UID (Command Line Tools da Apple). Para recompilar na arquitetura local, execute **build.command** com Swift e Python 3 instalados. A assinatura é local.
