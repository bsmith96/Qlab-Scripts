[Scripts](Scripts) → Ferramentas → Show Logger

Use o Show Logger para revisar ensaios, comparar a duração das cenas ou investigar uma cue que não disparou. O gravador acompanha um workspace pelo UUID. O relatório HTML exibe os eventos gravados sem reproduzir áudio nem enviar comandos ao espetáculo.

## Gravar uma primeira sessão

1. Salve o workspace no QLab 5. Ative o acesso OSC View no Mac local. O gravador se conecta a `127.0.0.1` pela porta TCP `53000`. Verifique se o Python 3.9 ou posterior está disponível.
2. Na pasta `Tools/Show Logger` da cópia local do projeto, execute `Instalar.command`. Mantenha a pasta Scripts no lugar. Com o workspace em primeiro plano, execute `Configurar Workspace.command` uma vez. O instalador cria uma lista de cues **Show Logger** ou preserva a lista existente com esse nome.
3. Execute **Show Logger - Start**. Durante o ensaio, dispare uma cue conhecida e execute **Report**. Confira o GO e a atividade esperada da cue. Uma conexão ativa confirma apenas a comunicação.
4. Execute **Marker** na mudança de cena. Use **Status** para atualizar o resumo da sessão. Execute **Stop** e aguarde os arquivos HTML e CSV de tempos na pasta **Show Logs** ao lado do projeto salvo.
5. Abra o HTML. Replay começa em pausa. Pressione **K** para reproduzir e clique em **Sequence** para abrir **Timeline** e examinar os eventos.

### Cues do operador

| Cue do Show Logger | Quando usar |
| --- | --- |
| Start | Inicie a gravação antes da primeira ação que deseja analisar. |
| Marker | Registre um ponto com nome. Para reutilizar um nome, defina `LOG_LABEL` em uma cópia do Recall Marker. |
| Create Marks | Crie cues de marcador numeradas com antecedência. Use a opção de pares para medir seções. |
| Status | Atualize o grupo Show Log e as cues Memo de cada sessão, inclusive das gravações anteriores. |
| Report | Gere uma prévia durante a gravação ou exporte a última sessão quando o gravador estiver parado. |
| Stop | Solicite o encerramento. Aguarde o fim da gravação antes de mover os arquivos. |

**Status altera o workspace.** O comando identifica o grupo pelo número de cue `LOG.History`, mesmo que você o mova ou renomeie. Reserve esse número para o grupo. Na ausência dele, Status cria o grupo em **Script Files** e, se necessário, cria a lista. Evite listas duplicadas com esse nome. Atualizações posteriores reutilizam o Memo da sessão e preservam o nome da cue Status. A ferramenta [Show Selection](Show-Selection) usa `CAST.Current` para Current Cast.

O título do Memo mostra `YY/MM/DD - HH:MM:SS` e a duração arredondada para cima. As linhas do relatório preservam os milissegundos. Use **SHOW START** e **SHOW END** para medir o espetáculo dentro de uma gravação mais longa. Combine **Act 1 START** e **Act 1 END** para medir esse trecho. Repita os mesmos nomes nas demais sessões para comparar tempos. Sem um marcador de início correspondente, a duração fica indeterminada.

### Alternativa terminal

Executar o `Iniciar.command`, selecione o workspace e digite uma nota seguida do Return para adicionar um marcador. Pressione Control+C para terminar. Para um workspace protegido, execute o seguinte na pasta de ferramentas e digite o código de acesso na linha de comandos oculta.

```sh
python3 logger.py --workspace UUID --passcode
```

Para captura opcional MIDI, listar entradas com `swift midi.swift` e passar o índice escolhido para o gravador com `--midi 0` para a primeira entrada.

## Reveja a gravação

Clique em **Sequence** no Replay ou em **Events** na Timeline detalhada para alternar as visualizações. A aba **Timeline** mostra a sequência filtrada em ordem cronológica. **Triggers** reúne os comandos gravados, como GO, mensagens de gatilhos e cues de controle compatíveis. O gatilho por si só não identifica quem apertou o botão. **Workspace** exibe a hierarquia salva das cues quando disponível.

![Segundo GO e áudio em execução no Replay](/Imagens/Screenshots/show-logger-replay.png)

### Linha do Tempo e Eventos

O título **Timeline** acima de **Events** identifica a tabela detalhada. Leia em conjunto o número do evento, a hora local em formato de 24 horas, o tempo decorrido, a origem, o evento, a cue e os detalhes. Um GO pode iniciar uma cue de controle com uma cue de áudio como alvo. Confira os eventos `cue/start` e `cue/stop` da própria cue de áudio. Uma mudança do cursor só indica onde a próxima cue foi posicionada. As cues esmaecidas estão desarmadas. Em sessões antigas, associações de marcadores classificadas como prováveis são estimativas.

![Timeline com o botão Events e as cues em ordem cronológica](/Imagens/Screenshots/show-logger-timeline.png)

| Preset | O que verificar |
| --- | --- |
| Essential | Marcos do espetáculo, ações principais, início e fim de cues Wait |
| Media | Atividade e alvos das cues de mídia |
| Controls | Cues e comandos de operação do espetáculo |
| Diagnostics | Estado do gravador e eventos de conexão |
| All | Todos os eventos, inclusive mensagens técnicas |

As duas visualizações compartilham os filtros e o modo compacto. Refine cada preset por origem, evento, tipo de cue ou texto. Quando há armazenamento local, o navegador lembra as escolhas por preset. Clique na contagem de **Events** para voltar a All. O total inclui todos os eventos correspondentes, mesmo durante o carregamento em lotes. O modo compacto fixa a altura das linhas e oculta controles extras. Restaure os controles para expandir o texto selecionado ou escolher outra lista do workspace.

### Navegação

| Gesto | Timeline detalhada | Replay |
| --- | --- | --- |
| ← / → | Marcador anterior ou seguinte, inclusive de PANIC e falhas | GO anterior ou seguinte |
| ↑ / ↓ | Percorrer as linhas visíveis | Percorrer os registros individuais |
| Space ou K | — | Reproduzir ou pausar |
| J / L | — | Voltar ou avançar dois segundos |
| Shift + ← / → | — | Reduzir ou aumentar a velocidade |
| Shift + arrastar o controle | Selecionar um intervalo de tempo | Selecionar um intervalo de tempo |
| Shift + Option + arrastar | Ajustar a seleção aos eventos | Mover devagar para aumentar a precisão |
| Shift + clique duplo no controle | Limpar o intervalo | Limpar o intervalo |

Passe o ponteiro sobre marcadores próximos para escolher pelo nome e horário. Clique duas vezes no controle deslizante ou na duração da sessão para digitar o tempo decorrido ou a hora local dentro dos limites exibidos. Ao soltar o controle, Replay retoma a reprodução se ela estava ativa ou permanece em pausa.

Na tabela detalhada, use Shift + clique ou arraste para selecionar um intervalo. Command + clique alterna linhas individuais. Command + A seleciona as linhas visíveis. Escape limpa a seleção sem mudar a posição. Command + Z desfaz alterações nos filtros e na seleção. Shift + Command + Z refaz essas alterações.

### Ler o workspace

Os contadores GO e PANIC refletem as ações gravadas. A barra lateral acompanha o áudio ativo ou interrompido recentemente. **◆ Playhead** indica a última posição informada, **GO** marca o último GO e **▶** indica atividade. Se não houver posição registrada, o playhead pode ser desconhecido. Auto acompanha a lista relevante. Use o menu para inspecionar outra lista.

Leia os campos na ordem das cues, de Number, Type, Cue e Target até Pre Wait, Duration, Post Wait e Continue. O recuo indica o grupo. A cor e o sombreamento das cues desarmadas refletem a versão salva. A seta para baixo indica auto-continue e a seta com bandeira indica auto-follow. O sinal ≈ indica duração aproximada, ∞ indica reprodução infinita e um traço indica valor indisponível.

### Cues de grupo

![Cinco modos de grupo, cues filhas, alvos salvos e playhead no workspace de demonstração](/Imagens/Screenshots/show-logger-workspace.png)

Clique na linha de um Group para recolher ou expandir as cues filhas. Com a linha em foco, use Return ou Space. O contorno delimita o grupo inteiro. **Continue** mostra o modo salvo junto à seta de continuação. **Target** mostra referências a cues e arquivos. Compare os dois grupos azuis do exemplo.

| Modo | Contorno | O que acontece ao pressionar GO |
| --- | --- | --- |
| Timeline | Verde, reto | As cues filhas começam juntas, respeitando as esperas. |
| Playlist | Laranja, reto | As cues filhas seguem a ordem e as configurações da Playlist. |
| Start first and enter | Azul, arredondado | A primeira cue filha inicia e o playhead entra no grupo. |
| Start first | Azul, reto | A primeira cue filha inicia e o playhead avança para depois do grupo. |
| Start random | Roxo, reto | O QLab escolhe uma cue filha ao acaso. |

Replay acompanha os eventos gravados sem executar a lógica de Playlist nem fazer outro sorteio. Consulte a [referência de Group cues do QLab](https://qlab.app/docs/v5/fundamentals/group-cues/).

Relatórios antigos podem não registrar os modos dos grupos. **Mode unknown** indica essa ausência. Em arquivos reconstruídos, **≈** indica que os salvamentos anterior e posterior registram o mesmo modo para o mesmo ID de cue. Ainda pode ter ocorrido uma alteração nesse intervalo.

**Só há acesso às alterações salvas.** Passe o ponteiro sobre o UUID do workspace para conferir a origem e o horário. Na exportação final, o logger lê os projetos salvos e as cópias compatíveis localmente. Procura o mesmo ID de workspace em **Backups** e na pasta **… backups** do projeto. Usa a versão válida mais recente até o início da sessão e as revisões válidas durante a sessão. A data de modificação aproxima o momento da alteração. Não é possível recuperar edições não salvas nem eventos ausentes do playhead. Por isso, duas gravações do mesmo espetáculo podem mostrar listas diferentes.

A captura ao vivo e a pesquisa automática do projeto usam o QLab 5. Para reconstruir um relatório de uma gravação SQLite arquivada, forneça explicitamente um projeto QLab 3, 4 ou 5. Preservar o relatório original antes de reexportar.

```sh
python3 logger.py --export "/path/to/session.sqlite" --workspace-file "/path/to/show.qlab5"
```

## Investigar uma interrupção

Clique em **Failures** para isolar os registros sinalizados. Passe o ponteiro sobre o contador para ver os tempos de fila, inicialização e escrita. As faixas vermelhas marcam interrupções e não podem ser arrastadas. Enquanto o estado gravado for incerto, Replay escurece e exibe um aviso listrado com um ponto de interrogação.

| Indicação | O que verificar em seguida |
| --- | --- |
| gap or offline | Localize a última resposta e a próxima conexão. A lacuna, isoladamente, não comprova uma falha do QLab. |
| overflow | Verifique se houve perda de registros. Considere incompletas as contagens desse intervalo. |
| denied or failed operation | Leia os detalhes do evento e verifique a permissão ou a operação indicada. |
| media_skipped, media_timeout or media_pending | Confira a disponibilidade dos metadados do alvo. Confirme a reprodução pelos eventos da cue. |
| PANIC | Examine a ação e as paradas seguintes. PANIC pode ter sido intencional. |

Para um teste reprodutível, registre as versões QLab e macOS, resultado esperado, sintoma observado, tempo decorrido e marcador mais próximo. Mude para **All** e salve as linhas imediatamente antes e após o incidente. Mantenha a gravação original para comparação.

Quando uma paragem tem um início correspondente, a Linha de Tempo detalhada mostra o intervalo decorrido e o número da linha inicial. Este intervalo inclui quaisquer pausas. Use os Controlos ou Tudo para inspeccionar cues não- média. Uma paragem isolada não distingue um fim natural de uma interrupção manual.

## Histórico e exportações

Clique em **QLab Show Logger** no breadcrumb para o histórico local agrupado por projeto. Clique no nome do projeto para as gravações do show. O histórico mostra uma contagem de falhas apenas quando positivo. A ligação UUID pode abrir o projeto através do lançador instalado. **Opening a workspace may automatically trigger cues.** Verifique o caminho antes de confirmar ou pressione Escape para cancelar.

Mantenha um item de histórico para começar a selecionar, então arraste entre os itens. O Shift- click seleciona um intervalo e o Command- click alterna os itens. Use o comando + A ou o controle de seleção para toda a lista. Escape limpa a seleção. A barra de ferramentas de exportação permanece disponível brevemente após a deseleção. Escolha **Combined** para um resultado ou **Individual** para sessões separadas.

Use o **Export** numa sessão para escolher os dados de que necessita. O Timing CSV resume as divisões. O CSV completo preserva os detalhes dos eventos, incluindo o estado armado e as associações inferidas. Um campo armado em branco significa desconhecido. O JSON mantém os dados estruturados. O QLab Media Log estima o uso dos media da atividade gravada.

### Notas da sessão

Execute **Show Logger - Stop** fora de Show Mode. Ao terminar a gravação e a exportação, escolha **Save** ou **Skip**. Escape pula a nota. Show Mode sempre oculta essa pergunta. Para desativá-la nos demais modos, defina `ASK_FOR_NOTES` como `false` em `~/Library/Application Support/QLab Show Logger/exports.json`. O padrão é true.

Clique no balão de texto em Replay, Timeline ou no histórico para ler a nota. **Edit in database** abre o editor nativo no Mac da gravação. Salve até 3.000 caracteres ou apague o texto e salve para excluir a nota. Recarregue o HTML. Notas antigas salvas apenas no navegador aparecem como rascunhos no navegador original. Copie-as para o editor nativo para transferi-las.

O banco SQLite interno guarda a nota separadamente dos eventos. Ao salvar, o sistema também atualiza o HTML correspondente e a exportação SQLite existente. Para ler a nota em outro computador, copie o HTML atualizado. Cópias já compartilhadas não mudam automaticamente. Se o destino estava indisponível, exporte novamente a partir do SQLite.

**Privacidade** — O HTML e o SQLite incluem a nota salva mesmo com a opção de PDF desativada. Confira o conteúdo antes de compartilhar.

### Produção PDF

Abra **Export**, escolha todos os eventos, os filtros atuais ou as linhas selecionadas e, se quiser, inclua notas de produção. Clique em **Print / Save PDF** e escolha **Save as PDF**. Desative cabeçalhos e rodapés do navegador para omitir o caminho local. As notas exclusivas do PDF ficam nesta aba e são perdidas ao recarregar. As contagens e os marcadores respeitam a seleção. A integridade do gravador e a duração das interrupções abrangem toda a sessão.

O tempo de execução vive em `~/Library/Application Support/QLab Show Logger/`. Defina `EXPORT_SQLITE` ou `EXPORT_JSONL` para true em `exports.json` antes de Relatório ou Stop para cópias adicionais. Gravações SQLite Internas permanecem sob `Sessions/<UUID>/Recordings` para recuperação, mesmo quando a exportação SQLite está desligada.

Reveja os arquivos antes de compartilhar. Os relatórios podem conter caminhos locais, identificadores, notas de operador e cues salvos que nunca foram executados. A repetição visual não requer a mídia original.


## Instalação do Manager

Use o Manager 0.1.25 com o repositório completo. O tempo de execução é gerenciado na biblioteca; Sessões existentes e exportações personalizadas.json são preservadas. QLab 5 somente; configure OSC e teste o gravador por workspace.
