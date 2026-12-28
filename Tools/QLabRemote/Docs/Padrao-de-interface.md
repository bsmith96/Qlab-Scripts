# QLab Remote · proposta de padrão de interface

Documento de projeto para a próxima versão. A referência é a vista Workspace do [Show Logger](../Show%20Logger/report.html). As regras de operação ao vivo abaixo são propostas para o Remote.

## Hierarquia da tela

```
● Workspace          06:49:51    Leitura 🔒   A− 100% A+  ↕  ⚙
Show   Notas   Tempos   Projeção   Volume
Lista ativa                                                        ⌄
┌ Ícone  Nº  Cue           Pré ‹  Duração ‹  Pós ›  Continuação ┬ Próximo GO ┐
│                                                                  │ Ativos     │
│                 Lista com rolagem independente                   │ e pausados │
└──────────────────────────────────────────────────────────────────┴────────────┘
Notas e forma de onda, quando abertas
Notas   Waveform   Seek                                          Seguir QLab
▲       ▼          Undo GO                  PANIC                         GO
```

- O nome da workspace indica a seleção feita no app. O ponto indica conexão, verde online e vermelho offline, com o relógio em contraste reduzido. Separar o cabeçalho das abas por 4 px. A ajuda aparece ao focar, tocar ou passar o mouse. Retirar a faixa de estado e o espaço reservado para mensagens vazias.
- Fixar cabeçalho e transporte. Reservar somente a altura real dos painéis abertos. A lista e a lateral dividem a altura restante. Fechar notas ou waveform devolve espaço à lista. O relógio, a atualização periódica e as respostas dos comandos nunca deslocam o transporte.
- Em telas estreitas, priorizar número, nome, estado e duração. Manter as demais colunas acessíveis por rolagem horizontal comum ao cabeçalho e às linhas. Recolher a lateral antes de comprimir a lista. Notas e Tempos não exibem seletor de lista.

## O que reaproveitar do Logger

| Referência em report.html | Aplicação |
|---|---|
| Linhas 55–75 | Altura flexível da lista, rolagem contida, diagnóstico sob demanda. Seletores de 40 px com 12 px à esquerda, 32 px à direita e seta de 10 × 5 px centralizada a 11 px da borda. |
| Linhas 214–251 | Cabeçalho fixo e linhas na mesma grade. Texto de 13 px, títulos de 12 px, intervalos de 6 px e tempos centralizados. Truncar nomes longos e oferecer o valor completo sob demanda. |
| Linhas 1021–1046 | Roda, trackpad ou toque suspendem o acompanhamento. Seguir QLab volta à posição atual sem executar cue. |
| Linhas 1178–1255 | Identificar linhas por UUID, preservar grupos e distinguir alvo, tipo, cor da cue, modo do grupo e continuação. Recuo de 12 px por nível até seis. Indicar duração estimada com ≈, infinita com ∞ e desconhecida com —. |

Usar a paleta do Logger no tema escuro. Fundo #10161e, superfícies #172330, texto #e3edf3 e destaque #82e0ce. Manter as cores da workspace. Separar visualmente seleção, próximo GO, último GO e cues desarmadas. Usar contorno para seleção e marcador para playhead quando coincidirem.

A− e A+ ajustam texto em todas as abas. Duplo clique na porcentagem restaura 100%. O modo compacto reduz a interface para priorizar as linhas e preservar o transporte. Preservar dimensões, espaçamentos, posição dos ícones e alinhamento das colunas. Usar algarismos tabulares. Botões, links e seletores da mesma barra compartilham altura de 40 px. Reservar alvos de toque de pelo menos 44 px em telas táteis.

## Cadeado e comandos

| Estado | Indicação | Comportamento |
|---|---|---|
| Leitura por permissão | Cadeado fechado reto e Leitura | Explicar a restrição no próprio controle. Sem desbloqueio local. |
| Bloqueio local | Cadeado fechado reto e Bloqueado | Segurar 650 ms para liberar. Mostrar progresso sem girar o símbolo. |
| Liberado | Cadeado aberto reto e Controle | Um toque bloqueia. Sem expiração por tempo. |
| Comando pendente | Preservar o cadeado e o rótulo | Evitar duplicação. Dar retorno apenas no botão acionado. |
| Sem comunicação | Estado de conexão junto à workspace | Suspender comandos e manter o último estado identificado como desatualizado. |

Sair do perímetro cancela o gesto e a animação. Dois cliques no cadeado permitem escolher os comandos bloqueados por dispositivo. Mostrar Parcial quando algum comando permanecer disponível. Não usar o atributo disabled para inferir bloqueio. Undo GO indisponível, consulta em andamento e perda de conexão têm motivos distintos. Não anunciar mudanças falsas a leitores de tela.

## Engrenagem

Uma única janela sobre a tela atual. Configuração A/B exclusiva do app. Cabeçalho, abas e Fechar permanecem visíveis. A rolagem pertence ao conteúdo da aba. Preservar a URL da tela de operação, a lista, o foco, as posições de rolagem e os campos em edição. Trocar abas não inicia a engine nem envia comandos. Esc fecha a janela sem disparar Panic. Suspender atalhos de transporte enquanto ela estiver aberta. Manter os links diretos existentes para entrada externa.

## App do Mac

Em Acesso, mostrar Control e Monitor com senha aleatória, fixa ou desativada. Permitir mostrar e copiar as senhas, distinguindo a sessão atual do próximo início. A porta HTTP é configurada na aba Engine.

A aba Acesso do aplicativo macOS reúne as senhas e as permissões de rede. No Remote, preservar permissões por página no servidor. Monitor só lê. Control respeita o limite do link e o modo A/B. Configuração administrativa permanece local. Desativar senha não publica automaticamente páginas bloqueadas. Alertar antes de liberar controle sem senha.

## Validação antes da próxima versão

- Comparar as duas aplicações na mesma workspace simulada em desktop, iPad e tela estreita.
- Abrir e fechar Notas e Waveform nas quatro combinações. Conferir que a área devolvida vai para a lista e que as colunas continuam alinhadas.
- Com menu aberto, atualizar relógio e tempos. Seleção, foco e posição não devem mudar.
- Testar GO, Panic, setas, Seek e Undo indisponível com resposta atrasada. Nenhum deles pode exibir um cadeado transitório.
- Editar A/B no app, alternar abas e fechar com Esc. Confirmar retorno à mesma cue sem Panic ou disparo de atalhos.
- Validar acesso a cada porta, inclusive link revogado, Monitor tentando editar e Control com página limitada à leitura.
