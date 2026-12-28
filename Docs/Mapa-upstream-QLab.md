# Cobertura do fork e integração com REAPER e mesas

Comparei os 62 AppleScripts e 1 Python do [master de bsmith96](https://github.com/bsmith96/Qlab-Scripts/tree/51af4a8548fdf383cac9c33a1157110a07d802dc) com os fontes locais em Scripts/V5, Recall Script, Utilities e Tools, incluindo alterações sem commit. Excluí áudio, projeto RPP e documentação. A unidade de contagem é o arquivo original. Vários arquivos podem virar uma única ação.

**16 cobertos · 21 parciais · 26 sem equivalente identificado.** Revisão estática da função principal, sem teste de paridade em máquina de show. Parcial indica uma base reaproveitável ou uma diferença ainda a verificar. A instalação ativa e a V4 ficam fora desta contagem.

## Marcação do show

1. Reutilizar [o receptor do Show Logger](../Tools/QLabLogger/Engine/logger.py#L930). Depois de registrar o evento, enviar para uma fila independente somente quando a origem for o workspace configurado e o tipo for exatamente `go`. Excluir `auditionGo`, `cue/start` e previews. Ver [Show Control Broadcast](https://reference.qlab.app/docs/v5/networking/show-control-broadcast/).
2. Para o primeiro protótipo no mesmo Mac, publicar uma fila JSONL por sessão. Incluir sessão, sequência, instante de recepção, workspace, ID, número e nome da cue. Um ReaScript Lua em defer acompanha a fila no projeto armado. Ignorar o histórico anterior ao início da gravação. Se houver atraso excessivo ou pausa, registrar pendência sem inserir um marcador na posição errada.
3. Durante gravação ativa, consultar GetPlayStateEx e GetPlayPositionEx e criar marcador com AddProjectMarker2 e ID automático. Guardar a relação entre evento e marcador. Deduplicar por sessão e sequência, nunca pelo número da cue. Exemplo de nome legível — GO 0042 · 12A · Chuva. Medir atraso com um pulso gravado em canal de referência antes de compensar. Ver [API ReaScript](https://www.reaper.fm/sdk/reascript/reascripthelp.html).
4. Para ensaio, selecionar cue e ocorrência, localizar o marcador e reproduzir o multitrack com pré-roll configurável. Se a gravação já contém o áudio do QLab, silenciar a fonte duplicada. Reproduzir comandos do show exige outra função, com saídas externas desabilitadas por padrão. Um GO não registra movimentos manuais da mesa.
5. Testar GO repetido, cue sem número, grupo com filhos, auto-follow, audição, pausa, reconexão e REAPER fechado. Conferir contagem e alinhamento no áudio. O QLab deve seguir operando se o receptor parar.

O Locate original usa uma cue Network chamada LocateReaper e envia o número inteiro dividido por 1000. Depende do receptor correspondente. Não cria marcadores. Para duas máquinas, trocar a fila local por transporte de rede com confirmação e controle de duplicatas.

## Desk Programming

Criar uma ação V5 com presets Recall e parâmetros comuns em Utilities. O seletor original renomeia cues Recall e Name e altera o armado de o/s. Guardar a configuração por workspace evita depender desses números fixos.

- **Perfil** — modelo, patch MIDI, canal, banco, base de numeração e tabela cena → mensagem. Ler a tabela real da mesa antes de gerar mensagens. CL/QL usa Program Change no original, GLD/SQ combina banco e programa em SysEx e PM solicita canal e valor do mapeamento. LS9 fica separado para controle de parâmetros.
- **Saída QLab → mesa** — escolher cena e nome opcional, mostrar mensagem calculada e criar cue MIDI desarmada, sem preview automático. Validar primeiro em monitor MIDI e depois em cena de teste. Cobrir limites de banco e cenas fora da tabela.
- **Entrada mesa → QLab** — configurar triggers e offset em lote em operação separada. Mostrar antes/depois, rejeitar colisões e valores fora de 0–127 sem regra de canal. Evitar que um retorno MIDI dispare o próprio recall.
- **Ensaio** — localizar o último recall aplicável antes do ponto escolhido, mostrar a cena prevista e exigir ação explícita para enviá-la. Em desvios ou grupos ambíguos, indicar incerteza. Testar com cópia do workspace e saídas isoladas.

## Inventário por arquivo

| Original | Estado | Equivalente ou lacuna |
|---|---|---|
| `00 Adapted from others/12 Sam Schloegel/01 Levels/Select cues which cues use output x.applescript` | Coberto | Navigate Output Cue |
| `00 Adapted from others/12 Sam Schloegel/02 Tech Rehearsals/Load Parent Group to start of selected Child.applescript` | Falta | Carregar grupo na posição do filho |
| `00 Adapted from others/12 Sam Schloegel/03 Stems/Target version bump by filename.applescript` | Parcial | Re-Target Files não garante incremento de versão dos stems |
| `00 Adapted from others/12 Sam Schloegel/03 Stems/Target version bump by folder.applescript` | Parcial | Re-Target Files não garante incremento de versão dos stems |
| `00 Desk Control/LS9CustomFaderAssign.applescript` | Falta | Controle específico LS9 |
| `00 Desk Control/LS9FaderLevel.applescript` | Falta | Controle específico LS9 |
| `00 Desk Control/LS9OnCue.applescript` | Falta | Controle específico LS9 |
| `00 Desk Control/LS9SendToMix.applescript` | Falta | Controle específico LS9 |
| `00 Desk Control/LS9_midi_control.py` | Falta | Controle específico LS9 |
| `00 Import all to library.applescript` | Parcial | Manager e Utilities substituem parte do fluxo de distribuição e metadados. Verificar compatibilidade com o formato antigo |
| `00 Import scripts as links.applescript` | Parcial | Manager e Utilities substituem parte do fluxo de distribuição e metadados. Verificar compatibilidade com o formato antigo |
| `00 Import scripts to cues.applescript` | Parcial | Manager e Utilities substituem parte do fluxo de distribuição e metadados. Verificar compatibilidade com o formato antigo |
| `00 Retrieve metadata headers.applescript` | Parcial | Manager e Utilities substituem parte do fluxo de distribuição e metadados. Verificar compatibilidade com o formato antigo |
| `Applescript Utilities.applescript` | Coberto | Applescript Utilities local |
| `Control/Convert Eos OSC cues to MSC.applescript` | Falta | Conversão Eos para MSC |
| `Control/Create A&H Midi Cue.applescript` | Parcial | Add Cue MIDI ou Network cria a cue básica. Falta o assistente de mensagens |
| `Control/Create OSC control cue.applescript` | Parcial | Add Cue MIDI ou Network cria a cue básica. Falta o assistente de mensagens |
| `Control/Set midi trigger of selected cue.applescript` | Falta | Configurar trigger de entrada Program Change |
| `Cue Lists/Add new section heading.applescript` | Coberto | Add Section Heading |
| `Cue Lists/Create locate cue in Main Cue List.applescript` | Parcial | Add Cue com lista de destino. Falta validar a lógica da Main Cue List |
| `Cue Lists/Create start cue in Main Cue List.applescript` | Parcial | Add Cue com lista de destino. Falta validar a lógica da Main Cue List |
| `Cue Tools/ArmDisarm through dialog.applescript` | Parcial | Toggle Arm sem escolha explícita por diálogo |
| `Cue Tools/Put selected cue(s) in a new group cue.applescript` | Coberto | Add Cue - Group |
| `Cue Tools/Put selected cue(s) in a new group with notes & number.applescript` | Parcial | Add Cue - Group sem garantia de transferência de notas e número |
| `Cue Tools/Set autoload off.applescript` | Parcial | Toggle Autoload alterna estado. Falta fixar ligado ou desligado |
| `Cue Tools/Set autoload on.applescript` | Parcial | Toggle Autoload alterna estado. Falta fixar ligado ou desligado |
| `Cue Tools/Set target to the cue above.applescript` | Falta | Definir alvo anterior em cues existentes |
| `Cue Tools/Toggle ARMING.applescript` | Coberto | Toggle Arm |
| `Cue Tools/Turn off infinite loop.applescript` | Coberto | QLab Time & Loops Multi Toggle com LOOP_INFINITE |
| `Cue Tools/Turn on infinite loop.applescript` | Coberto | QLab Time & Loops Multi Toggle com LOOP_INFINITE |
| `Fades/Create fade in.applescript` | Coberto | Add Cue - Fade, Fade In e Fade Out |
| `Fades/Create fade out.applescript` | Coberto | Add Cue - Fade, Fade In e Fade Out |
| `Fades/Create fade.applescript` | Coberto | Add Cue - Fade, Fade In e Fade Out |
| `Files/Label files in use.applescript` | Falta | Etiquetar arquivos utilizados |
| `Files/Reveal target audio file in finder.applescript` | Coberto | Ação homônima na V5 |
| `Files/Save New Version.applescript` | Coberto | Ação homônima na V5 |
| `Levels/Bump level.applescript` | Coberto | Set level delta |
| `Levels/Set crosspoints to current default.applescript` | Parcial | Apply Cue Template requer referência. Conferir padrão atual |
| `Mixing Desk Programming/Choose Desk to program.applescript` | Falta | Perfil de mesa por workspace |
| `Mixing Desk Programming/Create CLQL scene recall with name.applescript` | Falta | Gerador de recall por perfil, nome opcional |
| `Mixing Desk Programming/Create CLQL scene recall.applescript` | Falta | Gerador de recall por perfil, nome opcional |
| `Mixing Desk Programming/Create GLDSQ scene recall with name.applescript` | Falta | Gerador de recall por perfil, nome opcional |
| `Mixing Desk Programming/Create GLDSQ scene recall.applescript` | Falta | Gerador de recall por perfil, nome opcional |
| `Mixing Desk Programming/Create PM scene recall with name.applescript` | Falta | Gerador de recall por perfil, nome opcional |
| `Mixing Desk Programming/Create PM scene recall.applescript` | Falta | Gerador de recall por perfil, nome opcional |
| `Mixing Desk Programming/Offset midi triggers of selected cues.applescript` | Falta | Offset de triggers MIDI |
| `Routing/Route Soundcheck tracks to template.applescript` | Parcial | Apply Cue Template cobre matriz. Faltam regras específicas para soundcheck ou click |
| `Routing/Route click tracks to channels.applescript` | Parcial | Apply Cue Template cobre matriz. Faltam regras específicas para soundcheck ou click |
| `Routing/Route tracks to template.applescript` | Coberto | Apply Cue Template com ROUTING_MODE |
| `Routing/Set crosspoints to template.applescript` | Coberto | Apply Cue Template com ROUTING_MODE |
| `Routing/Set gangs to template.applescript` | Parcial | COPY_GANGS copia gangs. Validar cópia isolada sem alterar ganhos |
| `Routing/WIP - Automatically route click tracks.applescript` | Parcial | Apply Cue Template cobre matriz. Faltam regras específicas para soundcheck ou click |
| `SFX Variations/Create Selection cue in a separate cue list.applescript` | Falta | Fluxo de variantes SFX e seleção no rig check |
| `SFX Variations/Create a variant SFX from audio files.applescript` | Falta | Fluxo de variantes SFX e seleção no rig check |
| `SFX Variations/Create link to select playback variants in rig check.applescript` | Falta | Fluxo de variantes SFX e seleção no rig check |
| `Soundcheck/Create Spoken Line Check Cues.applescript` | Parcial | Create Line Check Cues. Confirmar anúncios falados |
| `Soundcheck/Speaker Polarity Check.applescript` | Falta | Teste de polaridade |
| `Tech Rehearsals/Locate to Reaper Marker.applescript` | Falta | Localizar no REAPER. Marker Tools trabalha com slices do QLab |
| `Tech Rehearsals/Move to cut list.applescript` | Coberto | Ação homônima na V5 |
| `Tech Rehearsals/Preset To Before Next Cue.applescript` | Falta | Reconstruir estado anterior ao próximo GO |
| `Tech Rehearsals/Preset desk to before next cue.applescript` | Falta | Reconstruir estado anterior ao próximo GO |
| `Tech Rehearsals/Select cues that loop infinitely.applescript` | Falta | Filtro de loops infinitos |
| `Tech Rehearsals/Start the loop of selected cue.applescript` | Parcial | Loop Cue repete o alvo. Conferir início do trecho em loop |
