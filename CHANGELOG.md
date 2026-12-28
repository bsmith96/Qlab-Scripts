# Histórico de alterações

## Não publicado

### Novidades

- O QLab Remote permite selecionar um workspace e compartilhar uma aba de controle pelo navegador.
- O Show Logger registra a execução de espetáculos e oferece opções de exportação.
- O Show Selection 1.3.0 permite selecionar listas de cues, personagens e elenco. O seletor mantém as escolhas ao pesquisar e mostra a ordem de seleção. Pelo Remote, é possível informar os números das cues manualmente.
- O QLab 5 ganha ferramentas para ajustar o volume principal, trabalhar com marcadores e controlar a expiração de cues.
- Novos scripts Recall permitem criar uma cue do tipo Script, navegar entre fades e alternar a opção Skip If Disarmed.

### Alterações

- O seletor de modelos de áudio mostra o caminho dos modelos dentro dos subgrupos.
- Os scripts do QLab 4 e 5 receberam ajustes na criação e navegação de cues, no controle de níveis e na conversão de mídia.
- O QLab Exchange passa a incluir o código do conversor, a interface nativa, testes e um comando de compilação.
- Os modelos Default do QLab 4 e 5 e o Default Free do QLab 4 foram atualizados. Backups, registros de espetáculos, áudio de exemplo e o modelo de desenvolvimento saíram do versionamento.
- Foi adicionado um hook de pré-commit que verifica os modelos em busca de caminhos locais, e-mails, referências a áudio e arquivos inesperados.

### Atualização de instalações existentes

- Para usar o [Show Selection](Docs/Show-Selection.md), selecione o repositório completo no Manager e execute **Install / Update** para instalar as bibliotecas e o ShowCuePicker. Se o workspace contém uma cópia do Recall de Show Selection, atualize-a também.
- Atualize referências diretas de `Scripts/MediaTools.py` para `Tools/Shared/MediaTools.py`.
