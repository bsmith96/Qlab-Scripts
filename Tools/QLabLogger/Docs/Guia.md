# Show Logger · QLab 5

Manager 0.1.21 can install the complete runtime in the managed library. The existing standalone installer remains available; do not use it to update a managed runtime. Recordings and exports.json remain in Application Support. Configure OSC per workspace; installation does not start recording.

Gravador local e independente para reconstruir a sequência de operação de um workspace. Usa a porta TCP 53000 em 127.0.0.1. Não altera o showfile, as notas, o playhead ou a reprodução.

## Uso

1. Abra o projeto no QLab 5 com acesso OSC de leitura (View). Use macOS com Python 3.9 ou superior. Não há pacotes Python externos.
2. Abra **Iniciar.command** e escolha o projeto pelo número. O gravador fica vinculado ao UUID escolhido mesmo se outro projeto vier para a frente.
3. Confira **connected**. Para ver **active_snapshot**, marque o evento no filtro do HTML. A conexão confirma o heartbeat. Antes do espetáculo, confira em ensaio se uma cue de teste gera **cue/start** e **cue/stop**. Use o formato padrão de eventos OSC do QLab.
4. Para marcar um incidente, digite uma nota no Terminal e pressione Enter. Apenas o texto enviado nesse Terminal é registrado.
5. Use **Ctrl+C** para encerrar e abra o HTML em **Show Logs**, ao lado do arquivo .qlab5. O arquivo contém a linha do tempo com filtros. O CSV de tempos acompanha o relatório.

Para projetos protegidos, use o comando abaixo na pasta da ferramenta. Substitua UUID pelo ID real e digite a senha apenas no prompt oculto.

    python3 Engine/logger.py --workspace UUID --passcode

## Destino, filtros e formatos

A pasta Show Logs fica no diretório do projeto salvo. O nome inclui a data, a hora e parte do UUID do workspace. Se o workspace ainda não tiver sido salvo ou o destino estiver indisponível, o Logger tenta Documentos/QLab Logs. O parâmetro --folder do Terminal tem prioridade. LOG.Report gera uma prévia durante a gravação e revela o arquivo no Finder em Edit.

O relatório HTML permite combinar fontes, eventos, tipos de cue, texto e horário local. Marque vários itens do mesmo grupo para incluir qualquer um deles. Selecione Sem tipo para incluir registros sem tipo de cue. Para atravessar a meia-noite, use um horário inicial maior que o final. A exportação filtrada inclui todos os resultados, mesmo em páginas ainda ocultas. Limpar filtros recupera o conjunto completo.

HTML e CSV são padrão. Para ativar as cópias adicionais, altere o arquivo **~/Library/Application Support/QLab Show Logger/exports.json** e salve antes de Stop ou Report. Use true ou false sem aspas. A configuração vale para todos os workspaces e é preservada ao reinstalar.

```json
{
  "EXPORT_SQLITE": false,
  "EXPORT_JSONL": false
}
```

O SQLite interno mantém a recuperação após falhas, inclusive com a exportação desligada. Os bancos ficam em ~/Library/Application Support/QLab Show Logger/Sessions/UUID/Recordings. A limpeza é manual. Arquivos já exportados permanecem onde estavam. Não mova o banco durante a gravação.

## Fontes opcionais

- MIDI no macOS com Swift e CoreMIDI. Execute `swift Native/midi.swift` para listar entradas. Use `python3 Engine/logger.py --midi 0` para observar a entrada de índice 0. Confira o nome no evento source. Registra bytes e ticks de pacotes, exceto clock e active sensing isolados. Não comprova entrega ao QLab. Após mudança de dispositivos confira a origem e reinicie se necessário.
- OSC espelhado. Use `python3 Engine/logger.py --mirror 53120` e configure o controlador local para duplicar mensagens de operação em 127.0.0.1 UDP 53120. Envie apenas mensagens simples sem credenciais ou conteúdo sensível. Pacotes duplicados não são encaminhados. Não há captura automática de rede. Qualquer processo local pode enviar mensagens a essa porta.
- Combine as opções para observar ambas as fontes. Para registrar dois Macs, execute uma instância em cada Mac. O campo UTC ajuda na comparação se os relógios estiverem sincronizados. Não há sincronização automática.

## Interpretação e recuperação

A sequência é a ordem de processamento local. elapsed_ms usa relógio monotônico e utc é o horário de coleta, não o instante físico de execução. Uma nota, um pacote MIDI ou uma cópia OSC não demonstram causalidade. GO e cue/start são eventos distintos. A consulta media_target retorna o arquivo configurado após o início quando disponível. Não mede a saída real de áudio ou vídeo. active_snapshot mostra mudanças no conjunto de cues ativas ou pausadas consultado a cada dez segundos, sem distinguir todas as transições individuais.

Cada evento é persistido em SQLite. Heartbeats ficam registrados a cada dez segundos aproximadamente. gap indica interrupção detectada. O gravador tenta reconectar ao mesmo UUID após três segundos e solicita a assinatura novamente. Eventos durante indisponibilidade podem ser perdidos. Uma recusa de acesso exige intervenção. Sem session_end, trate o final como incompleto. Preserve os arquivos auxiliares -wal e -shm junto do banco. Para gerar novamente os relatórios, sobrescrevendo os três derivados, execute

    python3 Engine/logger.py --export "/caminho/sessao.sqlite"

O banco e os relatórios podem conter nomes, caminhos e notas. O operador gerencia retenção e espaço disponível. Valide a carga no equipamento de ensaio antes de usar em produção, especialmente com MIDI intenso. Não inicia no login, não intercepta teclado global, não monitora a saída física, nem coleta todos os eventos internos do QLab.

## Testes

Execute `PYTHONPATH=Engine python3 -m unittest discover -s Tests` nesta pasta para simular eventos sem abrir o QLab. Para um teste de leitura de cinco segundos, use `python3 Engine/logger.py --seconds 5`. Referência técnica no [dicionário OSC do QLab 5](https://qlab.app/docs/v5/scripting/osc-dictionary-v5/).

## Recalls e Workspace Open Cue no QLab 5

Execute **Instalar.command** após instalar Applescript Utilities 1.13.0 ou superior. O instalador copia os seis Recalls e a ação V5 para a biblioteca do usuário e os arquivos Python para ~/Library/Application Support/QLab Show Logger. Requer /usr/bin/python3. Para início automático use acesso OSC View sem senha no ambiente já autorizado. Se a sessão exige senha, inicie pelo Terminal com --passcode. Não armazene senhas em Script Cues.

1. Com o projeto em Edit e sem cues em execução, use **Configurar Workspace.command** e escolha pelo nome e UUID. O configurador cria uma lista Show Logger com seis Script Cues e restaura a lista anterior. Não salva o projeto. Interrompe se a lista ou algum número já existir.
2. Em **Workspace Settings → General**, habilite **When workspace opens, start cue number** com **LOG.Start**. Se já houver uma cue de abertura, mantenha-a e inclua na sequência existente uma Start Cue apontando para LOG.Start. Respeite o prompt de abertura do QLab, se habilitado.
3. Salve e reabra. Em Edit, **LOG.Status** mostra a última atualização por notificação. **LOG.Marker** insere o texto de LOG_LABEL, editável na cue. **LOG.Report** gera uma prévia durante a gravação ou o relatório da última sessão e o revela no Finder em Edit. Em Show não abre janelas.
4. Use **LOG.Stop** antes de fechar para exportar os arquivos. Opcionalmente indique LOG.Stop em **Before workspace closes** se estiver livre. O QLab pode pedir confirmação. Fechar sem Stop mantém o gravador tentando reconectar. Para encerrá-lo use a mesma cue ao reabrir ou execute `/usr/bin/python3 control.py UUID stop` nesta pasta.

Cada workspace distinto tem uma trava independente por UUID. Repetir Start preserva a sessão existente. As cues instaladas pelo configurador são vinculadas ao UUID para não depender da janela em foco. Recalls genéricos usam runRecall e a proteção de foco da suíte. Ao criar um projeto com UUID novo a partir de um template, use uma nova lista gerada pelo configurador em lugar das seis cues antigas. Não copie cues vinculadas entre projetos. Se mantiver duas cópias com o mesmo UUID, use apenas uma por vez.

Consulte [Workspace Settings do QLab](https://qlab.app/docs/v5/fundamentals/workspace-settings/) para as opções de abertura e fechamento. Diagnóstico por workspace em ~/Library/Application Support/QLab Show Logger/Sessions/UUID/diagnostics.log.

## Recuperação sem Stop

Cada evento confirmado pelo gravador é persistido no SQLite local em WAL com synchronous=FULL. LOG.Stop encerra a coleta e gera o relatório final. A persistência dos eventos anteriores independe de Stop.

- Se o QLab cair ou perder conexão, o Logger registra gap e solicita uma prévia .preview.html e .preview.csv uma vez por interrupção. Continua tentando reconectar ao mesmo workspace. A prévia pode ficar incompleta e não comprova a causa da falha.
- Se o gravador cair, um observador separado detecta o fechamento do canal e tenta exportar o banco pendente. Os arquivos .recuperado.html e .recuperado.csv identificam sessões sem session_end. O HTML exibe o aviso de interrupção. A recuperação não inventa eventos nem altera a linha do tempo.
- Se o Mac ou todos os processos pararem, o próximo Start do mesmo workspace tenta recuperar bancos sinalizados com .pending, inclusive quando o último Stop foi interrompido durante a exportação. O sinalizador só é removido após exportar com sucesso. Uma sessão com session_end mantém o nome normal.
- Para recuperar manualmente, use LOG.Report antes de iniciar outra sessão ou execute python3 Engine/logger.py --export "/caminho/sessao.sqlite". Preserve o SQLite local, os arquivos auxiliares e o sinalizador. Confira também Documentos/QLab Logs se o projeto estiver indisponível. Erros do observador ficam em Sessions/UUID/diagnostics.log.

A proteção não reconstrói mensagens que o gravador ainda não recebeu ou confirmou, nem recupera um disco perdido, cheio ou corrompido. O observador não reinicia a coleta após a queda do gravador. As proteções automáticas valem para gravações iniciadas com esta versão.

## Desempenho e limites

Por workspace, o receptor envia /thump a cada 5 s e /runningOrPausedCues a cada 10 s durante a conexão estável. Essas 18 consultas por minuto se somam às consultas de metadados. A falta de resposta ao heartbeat por mais de 15 s provoca reconexão. O filtro do HTML começa com active_snapshot oculto e a exportação detalhada sem filtros mantém esses registros.

A consulta fileTarget é limitada a duas por segundo, com até duas pendentes de resposta e 128 aguardando envio. Áudio, vídeo e MIDI File são elegíveis. Cada cue mantém seus eventos de execução individuais. O destino observado pertence à hora da consulta. O evento media_cached reutiliza uma resposta por até 30 s se ID, número, nome e tipo coincidirem. Uma troca de arquivo sem mudança desses campos pode levar até 30 s para aparecer. O cache comporta 512 itens e é descartado na reconexão. media_timeout indica consulta sem resposta, media_skipped indica fila cheia e media_pending informa pendências no Stop. Um término ou uma desconexão pode deixar consultas de mídia incompletas.

O receptor marca o horário antes de enviar ao gravador SQLite por um canal local. O gravador agrupa até 64 registros já disponíveis sem esperar o lote encher. WAL e synchronous=FULL permanecem ativos. O observador aguarda o fechamento do canal do gravador antes da recuperação. Após uma falha do receptor, o gravador pode concluir os dados que já atravessaram o canal. São três processos Python por sessão, mais o monitor MIDI quando solicitado.

startup_queue_ms mede o pico de espera dos eventos recebidos antes da inicialização do gravador SQLite. Os campos peak_queue_ms e peak_commit_ms são picos de espera até a escrita e de tempo para confirmar um lote, medidos até a amostra anterior à transação atual. peak_buffer_bytes registra o máximo de bytes no buffer do receptor. O limite usual é 2 MiB, com exceção de um quadro individual de até 8 MiB. Se o gravador não acompanhar, o receptor descarta novos registros não críticos acima do limite. overflow informa a quantidade detectada no próximo envio bem-sucedido. Isso não identifica perdas anteriores à chegada ao Logger. Dados ainda em memória ou em uma transação incompleta podem ser perdidos num crash. A exportação e recuperação tentam rodar com prioridade reduzida quando permitida pelo sistema.

## Show, parciais e MARKs

**LOG.Status** exibe o estado por notificação e preserva o nome e as notas da cue. ON indica confirmação recente da conexão. OFF indica uma sessão encerrada. MISSING indica ausência de sessão, falha, interrupção ou ausência de confirmação recente. As notificações dependem da configuração do macOS.

Quando o Logger é iniciado ao abrir o workspace, use MARKs com os textos exatos SHOW START e SHOW END para medir a apresentação independentemente da preparação. Use um par por sessão. Sem SHOW START o relógio exibe a duração da sessão. Sem SHOW END o contador segue até o último registro disponível. O tempo inclui intervalos. A referência é a chegada do MARK ao Logger, sujeita ao atraso do script e da coleta.

**Show Logger - Create Marks** funciona em Edit com as cues paradas. Em projetos existentes, importe o novo Recall como Script Cue. A configuração de novos workspaces inclui LOG.CreateMarks. Selecione o ponto de inserção e confira o destino antes de criar. Informe um nome por linha ou um nome com {n} para uma série, a quantidade, o prefixo, o sufixo e o primeiro número. O modo Simples cria MARK.01, MARK.02 e assim por diante. START + END cria MARK.01S e MARK.01E por cena. Use nomes distintos para cenas simultâneas. O gerador verifica números em uso antes de inserir e usa Do not continue. Posicione os MARKs na sequência de operação desejada. O rótulo gravado vem de LOG_LABEL.

O CSV automático resume início e fim, MARKs, notas, PANIC, parada geral, perda de conexão, retorno, perda de eventos e interrupções. Δ anterior mede o intervalo desde a última linha do resumo. Δ MARK compara dois marcadores, ignorando eventos intermediários. Duração da cena exige os rótulos correspondentes terminados em START e END. SEM STOP identifica o último registro conhecido de uma sessão interrompida.

Na aba Exportar, CSV detalhado, JSON e JSONL podem usar a sessão completa ou a seleção atual. CSV de tempos sempre exporta o resumo completo. SQLite é um link para o arquivo local ao lado do HTML quando a opção de exportação está ligada. Preserve os dois arquivos juntos. A configuração das cópias automáticas continua independente das exportações manuais.

### Histórico no QLab

LOG.Stop em Edit arquiva cada sessão finalizada no grupo Show Log. Em Show, execute LOG.Report ao voltar para Edit. As pendências também são verificadas no próximo Stop em Edit. Salve a workspace para conservar os Memos. O identificador na última linha evita duplicação. LOG.Report também recompõe o último Memo ao consultar uma sessão encerrada. Uma sessão interrompida sem encerramento continua nos relatórios de recuperação.

O título apresenta duração e data local do início. Cada par START e END mede uma cena. Um MARK simples mede o intervalo desde o MARK anterior ou desde o início. O delta compara a mesma cena ou MARK, por nome e ordem de ocorrência, com a execução anterior com cenas da mesma workspace e mesmo modo de medição. Valores positivos indicam mais tempo. Um traço indica ausência de referência. As comparações usam o histórico local do gravador.

Clique em **QLab / Show Logger** para abrir o histórico da workspace. Cada exportação atualiza o arquivo historico-ID.html na mesma pasta, com os relatórios HTML da workspace em ordem decrescente de início. Mantenha o índice junto dos relatórios.

Em Edit, execute Show Logger - Status para sincronizar o grupo Show Log. Cada consulta lê os bancos locais da workspace e atualiza um Memo por gravação, inclusive sessões anteriores. ON indica a duração no instante da consulta. INTERROMPIDO usa o último evento disponível. MISSING indica conexão sem confirmação. Preserve o identificador ao fim das notas geradas. Em Show Mode, execute Status novamente após voltar a Edit para sincronizar. Salve a workspace para conservar os Memos.

O grupo Show Log usa LOG.History (SHOW_LOG_GROUP_NUMBER). Os dois grupos são criados diretamente em Script Files somente quando ausentes. Grupos antigos sem número recebem o número no local atual. Grupos existentes são localizados pelo número em qualquer lista. Show Selection usa CAST.Current (CURRENT_CAST_GROUP_NUMBER) para Current Cast. Grupos numerados podem ser renomeados e movidos.

A linha do tempo abre em Essencial. Mídia agrupa inícios e paradas de Audio e Video. Controles inclui comandos, scripts e MARKs. Diagnóstico inclui consultas e falhas. Todos mantém a sequência completa. Clique em Falhas para isolar incidentes na sessão inteira e novamente para voltar.

O CSV detalhado inclui armed (Y/N, vazio se desconhecido) e inferred_from (evento de origem provável). A leitura OSC de armed é posterior ao disparo, limitada a quatro pedidos por segundo, sem garantia de cobertura em rajadas. Um MARK sem identidade pode receber uma associação provável quando há um único Script identificado pelo UUID de um Recall de marcador na workspace aberta nos 1,5 segundos anteriores. LOG_LABEL permanece independente. O título do Memo usa AA/MM/DD - HH:MM:SS com arredondamento para cima.

Na timeline, Shift e arraste ajusta o intervalo. Clique no intervalo para removê-lo ou em Eventos para mostrar tudo. Use Option com as setas ou arraste para percorrer MARKs. Acrescente Shift para percorrer cada evento filtrado. Clique duas vezes no controle para informar um tempo. O navegador guarda os filtros por visão.

O nome da workspace abre o histórico. Mantenha uma sessão pressionada por 420 ms ou pressione Espaço sobre o link para selecionar. Arraste sobre outras sessões ou use Selecionar tudo. Escolha o formato e indique a pasta Show Logs.

O UUID usa o aplicativo local registrado por Instalar.command. O aplicativo procura o projeto nos registros deste Mac e pede confirmação antes de abrir o arquivo no QLab 5.

## Replay › Workspace

Na exportação final, o Logger lê a estrutura salva no arquivo do projeto e nos backups locais das pastas Backups e <nome do projeto> backups. A prévia durante a gravação não lê esses arquivos. O Replay não assina /updates nem consulta /cueLists ou /playheadID. A gravação normal continua recebendo eventos OSC, inclusive playhead.

O leitor deriva do QLab Exchange e aceita arquivos .cues, .qlab4 e .qlab5. A localização automática do projeto pelo Logger continua voltada ao QLab 5. Para indicar um arquivo manualmente ao exportar um banco compatível, use `python3 Engine/logger.py --export sessao.sqlite --workspace-file Show.cues`. O UUID do projeto deve coincidir com o do log.

O HTML guarda a última versão compatível anterior ao início e as mudanças salvas até o fim da sessão. Os horários vêm da modificação dos arquivos. Cópias com datas alteradas podem distorcer a cronologia. Edições não salvas não são recuperáveis. Se não houver uma versão anterior, a estrutura aparece a partir do primeiro arquivo compatível. Sem versões válidas a aba fica oculta. Reexportar o SQLite depende dos arquivos disponíveis naquele momento. Os HTMLs anteriores que já contêm workspace_tree usam seus próprios registros.

Em **Replay › Workspace**, selecione Automático ou uma lista. ◆ indica o último playhead observado, GO o último disparo e ▶ um início sem parada posterior. O HTML inclui também os nomes de cues não executados. O leitor não executa scripts nem incorpora mídia.

### Marker delivery

The installer builds marker-send with clang. Marker delivery failures and OFF notifications appear only in Edit mode. Show mode stays silent. During recording, the native sender uses a private, nonblocking Unix datagram socket per workspace. Only the recorder writes marker events. A marker is not queued for a future session.
