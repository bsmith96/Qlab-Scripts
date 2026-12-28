# QLab Remote para macOS

Mantenha QLab Remote.app junto dos scripts do repositório. Native/Remote.swift e Build.command são o fonte e a compilação local. A engine requer Python 3.9+ e QLab aberto. Na primeira migração use Encerrar anterior se o painel detectar o processo legado. Escolha a workspace pelo UUID ou número apresentado ao iniciar, salve e inicie. Uma vez selecionada, a engine registra o UUID. Para escolher novamente execute Start.command. O navegador abre automaticamente. Fechar a página ou o app mantém o servidor em execução. Stop.command encerra a sessão gerenciada.

No Terminal, dentro desta pasta, use os comandos abaixo. O início reutiliza a sessão existente. Mudanças feitas com `config` entram em vigor no reinício. Para trocar imediatamente, use `./remote select UUID`. Use --no-open para iniciar sem navegador.

```sh
./remote status
./remote wizard
./remote config --host 127.0.0.1 --workspace 1 --backup "" --port 8795 --backup-port 8795
./remote start
./remote ab
./remote restart
./remote stop
```

A configuração A/B fica em **Backup B** no app e inicia em simulação. Use a engine local em execução. Configurar o IP de B desliga o transporte após reiniciar.

## Transferência de projeto

Em A, consolide o projeto com as mídias na pasta da workspace. Salve e feche antes de copiar. Em Ajustes do Sistema → Geral → Compartilhamento → Compartilhamento de Arquivos, compartilhe apenas essa pasta por SMB com leitura para o usuário do backup. Em B, conecte pelo endereço smb://Mac-A.local/Shows e autentique pelo Finder. Escolha Copiar projeto para este Mac e selecione a pasta montada que contém a workspace.

Cada cópia cria uma pasta datada em ~/Movies/QLab Backups. O app compara SHA-256 dos arquivos antes e depois e recusa links simbólicos. Não verifica referências externas dentro da workspace. Abra a cópia local, desmonte o compartilhamento e confira mídias, patches e scripts antes do ensaio. Repita após mudanças. Não há espelhamento automático nem exclusão de cópias anteriores.

# QLab iPad

Abra o QLab e o Open Stage Control no Mac. No launcher, selecione QLab-iPad.json em load, 53001 em osc-port e 8080 em port. Inicie o servidor e execute QLab Bridge.command uma vez. O Python 3 usa apenas a biblioteca padrão. Deixe o Terminal aberto. No Safari do iPad, abra http://IP-DO-MAC:8080 em uma rede de confiança. O transporte está disponível a todos os clientes conectados.

- SHOW mostra a lista com grupos expandidos. Toque no cue para mover a posição de reprodução. O cue em azul é o destino de GO. As notas ficam abaixo. As setas ao lado da lista alternam listas. As verticais movem o cursor.
- UNDO GO executa o único Script armado de nome Undo Go nos Carts do workspace. Confira o destino em CONFIG. Scripts que usam front workspace ou selected cues dependem também do foco e da seleção no Mac.
- ACTIVE CUES mostra execução e pausa.
- SCRIPT CART usa linhas, colunas e cores do QLab. Toque duas vezes no mesmo item em até 1,6 s. Memorandos e itens desarmados são informativos.
- PROJECTORS depende de mapeamento manual em regioes.json. Mantenha vazio até conferir os índices no workspace.
- CONFIG seleciona workspace e alterna entre toque para mover o cursor e somente rolagem. O workspace, a lista e essa opção são compartilhados. Ao reiniciar, o toque volta a mover o cursor.

Uma sessão sem senha exige View para leitura, Control para transporte e Edit para alterações de vídeo. Não exponha o servidor à internet. Para restaurar a versão anterior, use os arquivos da pasta v1 junto com remoto.py e regioes.json.

## Remote HTML

Execute Start.command e abra o link completo impresso pelo Terminal na porta configurada (8795 por padrão). Use apenas uma rede privada de confiança. Se houver várias workspaces, escolha a desejada no Terminal.

**Show** reúne os controles. **Notas** destaca as notas da cue na posição de reprodução. **Tempos** mostra a execução e uma estimativa de tempo restante para reprodução linear. Loops e pausas exigem conferência. **Redundância** mostra os identificadores e permite [comparar dois Macs](Redundancia.md). Informar o IP de B ao iniciar bloqueia o transporte e a edição nesta interface em todas as abas.

### Notas

Anterior, Atual e Próxima correspondem às cues vizinhas da posição de GO na lista expandida, incluindo grupos. Uma cue sem notas permanece identificada. Todas exibe as três com destaque para Atual. O tamanho se adapta à área disponível e textos muito longos permitem rolagem. Cada navegador guarda a aba e a posição escolhidas no mesmo endereço. O transporte volta bloqueado.

### Iniciar / abrir

Em **Acesso**, Show começa em **Controlar** e as outras cinco abas em **Visualizar**. No backup, todas começam em **Visualizar**. O app guarda as escolhas, inclusive bloqueios, por workspace, IP, porta e modo principal ou backup. Você pode editar antes de iniciar ou durante a execução. Ao reiniciar, as permissões permanecem e os links são renovados.

**Iniciar / abrir** abre o login único. Digite a senha de Control ou Monitor. Reiniciar encerra as sessões anteriores.

### Acesso pela rede

Escolha o IP privado do Mac na aba Engine. O padrão 127.0.0.1 atende apenas este Mac. Escolha uma porta TCP entre 1024 e 65535 e reinicie. O comando equivalente é `./remote config --host 192.168.1.20 --port 8900`, seguido de `./remote restart`. Substitua o IP pelo do Mac. A porta OSC do QLab permanece inalterada.

No QLab Remote.app, abra a aba **Acesso**. Libere Show para visualizar ou controlar. Em outro dispositivo, use o mesmo IP e a porta HTTP escolhida.

- **Control** com senha libera todas as abas, comandos e edição de cues. A administração continua no app. No backup, o transporte permanece bloqueado.
- **Monitor** com senha abre apenas as abas liberadas em Acesso. É possível navegar sem movimentar a seleção ou o playhead do QLab.
- **Copiar link** abre somente a aba escolhida. Quem tiver o link de Monitor pode visualizar a aba sem digitar a senha. Alterar a permissão da aba ou reiniciar a engine revoga o link. Em Projeção e Volume, Edit gera um convite sem senha limitado à aba escolhida. O login comum fica em /login. O atalho /monitor abre as abas liberadas em leitura e só pede senha se configurada. Segure o indicador por 650 ms para trocar de perfil. Sair da área cancela. A aba do navegador guarda os tokens dos perfis autenticados até ser fechada. Parar ou reiniciar a engine invalida todos os tokens.
- **Show → Copiar link** usa um token exclusivo. Quem receber o link entra sem senha apenas em Show. **Visualizar** permite leitura. **Controlar** permite disparar cues e scripts, Seek e Panic. O link não permite editar cues. **Bloqueado** desativa a cópia. Trocar a permissão revoga o link e as sessões abertas por ele.


As senhas são independentes da senha OSC do QLab. Após seis erros por IP, o acesso fica limitado por até um minuto. Use uma rede privada de confiança. HTTP não cifra senhas nem comandos. A sessão autenticada fica no armazenamento da aba do navegador. Compartilhe apenas os links de convite gerados pelo app.

A forma de onda usa o leitor AVFoundation incluído em QLab Remote.app. Mantenha o app ao lado dos arquivos Python mesmo ao iniciar pelo Terminal.

## Workspace, rede e painel Show

Atualizar consulta as workspaces abertas no QLab local. Escolha pelo nome e pelo início do UUID. O app mostra a pasta da workspace salva. A opção SMB publica a pasta inteira, inclusive subpastas. Use uma pasta dedicada. Ative Compartilhamento de Arquivos no macOS. Aplicar requer confirmação e autorização administrativa. O padrão é só leitura, sem convidado. Edição continua sujeita às permissões de cada conta no Mac. Remover retira o compartilhamento criado pelo app.

O menu Backup B usa Bonjour (_qlabremote._tcp) na rede local. Inicie a engine remota com o IP da rede, permita o acesso à rede local e mantenha o app aberto para acompanhar os anúncios. Uma engine limitada a 127.0.0.1 não anuncia serviço. Cada instalação usa um identificador persistente. Online indica descoberta e resolução de endereço, sem validar a workspace. Após mudança de IP, confira o endereço e reinicie a engine local para aplicar o novo destino. A lista manual permanece disponível.

Na aba Show, segure Option e arraste o cabeçalho Nº ou CUE para ajustar a largura. Option + duplo clique restaura a coluna. As larguras ficam salvas no navegador. Clique nos grupos para recolher. Os tempos de pré-espera, duração e pós-espera são consultados em segundo plano e podem demorar em listas grandes. As notas e a forma de onda priorizam a prévia local, depois a seleção na lista, depois o playhead. Start, Stop e Fade usam o target direto de áudio ou vídeo. O Remote mantém até 64 recortes em memória e 1.024 em `~/Library/Caches/QLab Remote/waveforms-v1.sqlite`. O cache persiste apenas os picos, uma chave e a data de uso. Alterar o arquivo ou os limites do recorte gera uma nova leitura. O cadeado no canto da waveform fixa a mídia exibida neste navegador. Clique de novo para acompanhar a seleção. Enquanto outra mídia estiver selecionada, Seek fica indisponível. Vídeos com áudio usam o leitor nativo e, se necessário, o FFmpeg disponível no Mac. Use o scroll vertical ou a pinça para ampliar a waveform até 32×. Arraste para percorrer o trecho ou use o scroll horizontal. Fit restaura a visão completa. Com Seek ativo, clique ou toque para posicionar o cursor, inclusive com a mídia parada. O zoom redesenha a área visível na resolução da tela a partir de até 51.200 picos por recorte. Seek confere novamente a identidade da mídia antes de agir. O arquivo precisa estar acessível localmente. O cadeado alterna manualmente, sem temporizador. Uma nova sessão inicia bloqueada. O modo A/B mantém os comandos de transporte indisponíveis.


## Painel do app

- **Engine** seleciona a workspace, o IP e a porta HTTP. Status ou `./remote health` consulta o PID, tempo de atividade, IP, resposta HTTP em milissegundos e acesso à workspace selecionada. O tempo HTTP é a mediana de cinco downloads locais após aquecimento. Ele não mede a latência do GO.
- **Acesso** configura Control e Monitor separadamente. Aleatória gera outra senha a cada partida. Fixa reutiliza o valor salvo. Sem senha abre a página a quem alcançar o servidor. Control aberto permite transporte mesmo quando Monitor exige senha. Use a rede privada. Salvar prepara a próxima partida. Reiniciar aplica a configuração. Status atualiza as senhas em uso.
  A mesma aba gerencia as permissões da sessão e copia links. As mudanças entram em vigor imediatamente, sem reiniciar. O app se comunica com a engine por um socket local privado. O navegador não tem acesso a essa configuração.
- **Backup B** abre o controle ou o monitor do Remote de B no navegador. Bonjour informa a porta automaticamente. Em modo manual, configure Porta de B ou use `--backup-port`. A autenticação é feita em B. A escolha de B mantém o transporte local da suíte bloqueado após reiniciar.
- **Configurações** reúne permissões da pasta local, endereço SMB remoto e cópia de projeto. Salvar guarda o endereço sem credenciais. Conectar abre o Finder. A cópia é manual.

As senhas fixas são salvas em texto simples em ~/Library/Application Support/QLab Remote/access.json, com permissões 0600. A sessão usa active-access.json com as mesmas permissões e remove esse arquivo ao parar normalmente. Evite compartilhar essa pasta ou o conteúdo da área de transferência.

### Operação por teclado e toque

Na aba Show, mantenha o cadeado pressionado por 0,65 s para liberar. Um toque bloqueia. A sessão não expira por inatividade. O bloqueio não impede rolar a lista nem recolher grupos pelo triângulo.

| Comando | Ação |
|---|---|
| Espaço | GO uma vez por pressão |
| ↑ / ↓ | Selecionar a cue visível anterior ou seguinte e mover o playhead |
| − / = | Enviar anterior ou próxima ao playhead |
| Clique ou toque na linha | Selecionar no QLab |
| Clique ou toque no triângulo | Recolher ou expandir o grupo localmente |

O vínculo de seleção e playhead configurado no QLab pode fazer os dois acompanharem um ao outro. Os atalhos ficam suspensos ao editar campos, com o cadeado fechado ou no monitor A/B. A rolagem é independente. A lista acompanha mudanças do playhead.

### Links e permissões do Remote

Para compartilhar, inicie com o IP privado da rede. Na aba **Acesso** do app, selecione o acesso de cada página e copie o link gerado. Cada link vale para uma aba durante a sessão. Trocar a permissão revoga o link anterior. Para entrar, use a senha correspondente ao perfil, quando habilitada.

| Caminho | Acesso disponível |
|---|---|
| /show | Visualizar ou controlar |
| /notes | Visualizar notas |
| /time | Visualizar tempos |
| /volume | Consultar ou ajustar o volume principal |
| /projection | Consultar ou editar pontos |
| /ab | Visualizar redundância |

O cadeado bloqueia comandos neste dispositivo. O servidor também confere o acesso do link. No modo A/B a edição e o transporte ficam indisponíveis.

Na tela Show desbloqueada, PANIC ou Esc envia Panic à workspace inteira. Com as configurações abertas, Esc fecha a janela. Para reposicionar uma mídia, toque em Seek e clique ou toque na forma de onda. Seek permanece ligado para reposicionamentos sucessivos até mudar a cue, bloquear ou desativar a função. Uma cue em execução pode sofrer uma pausa breve. Teste em ensaio.

### Cabeçalho e troca de workspace

O ponto junto ao nome indica o resultado da consulta do Remote ao QLab. Verde indica leitura bem-sucedida, vermelho indica falta de resposta ou falha de leitura. O relógio usa a hora do dispositivo.

Para trocar de workspace, use o seletor da aba Engine no app. A troca é imediata. A seleção é global para esta engine e persiste na configuração. A troca exige acesso OSC à nova lista, bloqueia o transporte, invalida comandos com a seleção antiga e revoga os links compartilhados. Abra a aba Acesso do app para liberar as páginas e gerar novos links. A troca não interrompe as cues da workspace anterior.

Use ↕ para ativar o modo compacto. Na tela Show ele reduz as abas e coloca o seletor de listas acima de Próximo GO na lateral. Toque novamente para restaurar. A preferência fica no navegador. A− e A+ ajustam o texto nas abas. Dois cliques ou toques rápidos na porcentagem restauram 100%.

Mantenha o ponteiro ou o dedo dentro do cadeado durante todo o desbloqueio. Se sair, o progresso é cancelado e é preciso iniciar outro gesto. Dois cliques ou toques rápidos abrem as opções do cadeado. Marque o que deve ser bloqueado e pressione Salvar. Por padrão, todas as opções estão marcadas. O navegador guarda a escolha localmente. Parcial indica que ainda existem comandos disponíveis. Para manter Esc disponível, desmarque Panic e Atalhos de teclado. Os demais comandos marcados permanecem bloqueados. As permissões de rede e o modo A/B continuam valendo. Se estiver liberado, o primeiro toque já bloqueia os controles.

### Tempos, Mensagens e Projeção

**Tempos** distribui as cues por cartões. O número maior é o tempo restante estimado. O aviso destaca a contagem e pulsa durante os últimos segundos de uma cue em execução. O campo aceita 0 a 3600 segundos, começa em 10 e é salvo neste navegador. Zero desliga o aviso. Com redução de movimento no sistema, o destaque permanece estático. Pausas interrompem o alerta. Loops e Devamps podem mudar a previsão.


**Projeção** lista as regiões e sub-regiões dos Stages do QLab. O menu de pontos mostra as coordenadas X e Y de saída em pixels para cada ponto da sub-região selecionada. O desenho é esquemático. Selecione um ponto pelo desenho ou menu. Escolha um passo de 1, 5 ou 10 pixels. Com o cadeado liberado e permissão para editar, cada seta aplica o deslocamento imediatamente. Aguarde a confirmação. As setas alteram um ponto de controle por vez. Se a posição lida não corresponder à exibida, confira o mapeamento e os índices no ajuste manual antes de seguir. Sem região com pontos de controle, o ajuste gráfico fica indisponível.

Arraste um ponto ou o interior do desenho para mover todos os pontos da sub-região. Option reduz o deslocamento a um décimo. Segure uma seta física ou virtual para repetir o movimento. **M** alterna o alvo das setas entre o ponto selecionado e a forma inteira. **G** alterna a grade do QLab e **H** alterna as guias da região. Os atalhos exigem permissão de edição e respeitam o cadeado. Os pontos são escritos individualmente e conferidos em conjunto. Se o QLab rejeitar parte do movimento, confira a geometria antes de continuar.

**Grade local** mostra uma referência no navegador. Para usar a imagem do próprio Stage, exporte o PNG em Grid options no editor de vídeo do QLab e escolha **Carregar PNG**. A imagem fica na memória desta página para esse Stage. A grade usa a resolução da saída e permanece fixa ao mover pontos. **Todos na saída** reúne as regiões com a mesma rota. Clique no contorno de outra forma ou selecione-a no menu para editar. **Camada local** ordena os Stages neste navegador, sem modificar a camada do QLab.

Use o seletor Fit, a roda do mouse, o trackpad ou o gesto de pinça para ampliar o mapa. Arraste o fundo para navegar. Fit centraliza a saída sem alterar o QLab. **Maximizar na saída** leva os pontos da região ativa às bordas da saída. Se as proporções forem diferentes, a imagem será esticada. Option + clique no botão preserva a proporção do Stage e centraliza a imagem. Option + duplo clique em um ponto restaura apenas esse ponto à posição correspondente na saída inteira. Crie e remova regiões no editor de vídeo do QLab.

No modo compacto, Show mantém Próximo GO e Ativos e pausados em uma coluna lateral no desktop. Em tela estreita ficam abaixo da lista. As abas Notas, Tempos e Projeção reduzem margens e controles.


### Operação da lista Show

Clique na seta da pasta para abrir ou fechar o grupo neste navegador. Com foco na seta, use Enter ou Espaço. Nos links de visualização, rolar, escolher outra lista ou consultar uma cue suspende o acompanhamento. A prévia é local e preserva a seleção e o playhead no QLab. **Follow QLab** volta à lista do playhead e abre os grupos que contêm a cue. Esse botão só aparece nos links de visualização.

Clique em **Pré**, **Duração** ou **Pós** para alternar entre ‹ decorrido e › restante. Cada coluna guarda sua escolha neste navegador. Os contadores usam os tempos disponíveis para a cue ativa. A barra indica a fração percorrida. Sem leitura de progresso, aparece a duração conhecida.

### Volume

Selecione o patch na aba **Volume**. A primeira leitura prioriza OUT 1-2 e usa o primeiro patch disponível se esse nome não existir. Os faders atuam ao vivo durante o arraste, sem confirmação. A metade superior do curso cobre −12 a +12 dB, com 0 dB a 75% da altura. A metade inferior usa uma curva logarítmica para acomodar os níveis baixos. Option + arrastar faz o ajuste fino de 1 dB a cada 40 pixels. Dois cliques voltam a 0 dB. A faixa vai de −120 dB (exibido como −∞) até +12 dB.

### Picos por saída · experimental

No macOS 14.2 ou posterior, abra o QLab 5 e o QLab Remote.app. Em **Engine → Medição de áudio**, escolha o patch. O app procura uma saída pelo nome do dispositivo no QLab e pelos canais roteados. Confira a saída e escolha manualmente se necessário. Clique em **Ativar medição** e autorize o áudio do sistema quando solicitado. O app lembra o patch por workspace e a saída escolhida por patch. **Iniciar com a engine** ativa a leitura na partida com a janela do app aberta. Parar a medição mantém o servidor em execução. Ao trocar de dispositivo ou reiniciar o QLab, atualize as saídas e confira a associação.

Na aba **Volume**, selecione o mesmo patch. As barras mostram picos digitais do processo QLab em dBFS, com retenção de 750 ms. A escala vai de −60 a 0, com amarelo em −18 e vermelho em −6. Uma barra hachurada indica ausência de leitura. O valor acima do fader continua sendo o ganho.

O Remote usa o roteamento informado pelo patch para localizar os canais do fluxo escolhido. Confira a associação enviando sinal para uma saída por vez durante a passagem de som. Patches e workspaces do QLab que compartilham canais podem somar sinal. A leitura não confirma o nível físico depois da interface. A engine recebe apenas picos numéricos e os disponibiliza para quem tem acesso à aba Volume. A medição fica desligada por padrão e não está disponível no monitor A/B.

### Teste de interface

No macOS, execute `swift Tests/TestLayout.swift` nesta pasta. O teste usa dados simulados no WebKit e verifica o botão Fechar, a rolagem, os grupos, os contadores, o ajuste do texto, a posição do seletor compacto e a leitura de volume.


### Carts e Set Level Delta

1. Selecione a mídia que receberá o ajuste. Mantenha a workspace correspondente na frente do QLab e confira a política de execução do Recall.
2. Em Show, escolha **Cart · Scripts** ou o nome do seu Cart. A escolha do botão no Cart é local e preserva a seleção de edição da mídia.
3. Desbloqueie o Remote e clique em **Set Level Delta**. Digite o valor no Mac que executa o QLab. Para operar sem perguntas, use um Recall com valor definido e `LEVEL_POPUP` desativado.

**Shift + Espaço** ou **Undo GO** executa sem confirmação. Se Undo GO estiver indisponível, o atalho não dispara GO. O Remote chama por ID a única cue Script armada chamada Undo Go ou Undo Go.scpt nos Carts. Configure essa cue com o Recall que carrega `View:Undo Go.scpt`. O botão fica oculto quando o script está ausente, desarmado ou ambíguo.

Na engrenagem, **Mostrar confirmações de comandos** controla os avisos de envio e confirmação de edição. A opção começa ativada e fica salva neste navegador. Os erros continuam visíveis. Perguntas e avisos dos scripts aparecem somente no Mac.

### Atalhos de transporte em Show

Notas, Waveform e Seek ficam na lateral direita, abaixo do seletor de listas, nos dois modos. Os atalhos respeitam o cadeado e as permissões de controle. As ações de seleção usam a seleção do QLab na lista atual.

| Tecla | Ação |
| --- | --- |
| V | Preview da seleção |
| Option + Espaço | Audition GO da lista |
| Option + V | Audition Preview da seleção |
| S | Panic da seleção |
| P | Pausar ou retomar as cues selecionadas |
| [ | Pausar toda a workspace |
| ] | Retomar toda a workspace |

### Editar cues

Acesse Show com a senha de Control, habilite **Editar cues** na engrenagem e desbloqueie o Remote. A workspace precisa estar em Edit Mode com permissão OSC de edição. A opção inicia desligada. Selecione uma cue e use os atalhos abaixo.

| Tecla | Ação |
| --- | --- |
| N | Número |
| Q | Nome |
| O | Notas em texto simples, sem preservar formatação rica |
| T | Destino por número de cue, caminho absoluto do arquivo ou ID de patch conforme o tipo |
| Option + T | Alternar destino entre cue e patch quando disponível |
| E | Pré |
| D | Duração |
| W | Pós |
| C | Alternar continuação |
| F | Alternar flag |

C, F e Option + T aplicam a mudança imediatamente. Também é possível dar dois cliques no nome ou clicar na célula de tempo ou continuação. Use segundos ou mm:ss. A duração só aceita escrita quando editável no QLab.

O painel de notas de Show preserva quebras de linha e reconhece marcação simples de negrito, itálico, sublinhado e tachado quando presente. A leitura OSC por texto não fornece os atributos nativos de fonte, cor e tamanho.


### Operação em Show

Segure Option e arraste verticalmente dentro de Notas ou Waveform para redimensionar o painel. A altura fica salva no navegador. As notas destacam valores em dB, ENTRADA, Cue e OBS. Na aba Notas, cada Wait ativo mostra o tempo restante. O número muda de cor e pulsa no limite configurado em Tempos. Um Wait pausado mantém o valor até retomar.

O seletor mantém a ordem das listas e Carts do QLab. Com GO liberado, um clique dispara a cue armada diretamente. Na lateral, os últimos três comandos de Cart e Panic aparecem durante quatro segundos como indicação de envio. Cada Cart usa as coordenadas de linha e coluna do QLab. A geometria é consultada a cada dez segundos e ao mudar o conjunto de IDs. Sem coordenadas válidas, o Remote usa a lista.

Para executar uma Script Cue com várias workspaces abertas, a workspace da engine precisa estar à frente no QLab. O Remote pode trazer o aplicativo para o primeiro plano antes de iniciar a cue. Isso permite que a Utilities verifique o foco e a origem do comando. O envio do comando OSC não confirma a conclusão do AppleScript.

### Mixer LIVE

MAIN controla o nível geral do patch. Os faders OUT controlam saídas individuais. Selecione uma entrada na coluna MAIN e clique no valor abaixo da saída para ajustar o ganho do cruzamento em dB. Um valor de 0 dB dá ganho unitário. O limite inferior é −120 dB. Digite o valor e pressione Enter ou saia do campo para aplicar. Esc cancela. Canais sem retorno ficam desabilitados. A matriz de ganhos não altera a seleção de dispositivo nem o mapa físico de canais.


### Follow QLab Selection

Na aba Show, escolha **Follow QLab Selection** no início do seletor de listas. O Remote acompanha a primeira cue selecionada para edição no QLab, muda de lista ou Cart e abre os grupos necessários. Sem seleção, mantém a lista atual. Escolha uma lista fixa para sair. Consultar uma prévia local ou escolher um botão do Cart também fixa a lista. Nos links de visualização, **Follow QLab** retoma o acompanhamento do playhead.


### Painéis

No desktop, segure Option e arraste a lateral de Ativos para a esquerda ou direita. O navegador guarda a largura. A altura de Notas e Waveform respeita a área disponível para a lista. A escala dos picos realça trechos baixos sem alterar o áudio. O botão Seek indica se é possível reposicionar a mídia.


O Undo Go usa a posição de reprodução da lista atual no QLab. Confira se ela corresponde à lista que pretende operar.

Os faders mostram ganho LIVE em dB. Esse valor não indica a presença de áudio no canal.
