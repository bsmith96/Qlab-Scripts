# Inventário local de Scripts

Comparação textual com Git 605254e, Qlab-Scripts 2 e Archive/Scripts_BACKUP pelo mesmo caminho. Ignora codificação e final de linha. As colunas de ausências comparam os nomes de cada declaração on, to, property ou global. Renomeações e migrações para Utilities também aparecem. Não valida execução. Hash SHA-256 abreviado dos bytes atuais.

## Resultado da revisão estática de 25/12/2026

190 fontes AppleScript em Scripts. São 43 da V4, 44 da V5, 102 Recalls e Utilities 1.16.0. MediaTools.py é um recurso compartilhado do Manager. Consulte o [registro técnico](Docs/Registro-de-testes.md).

| Área | Evidência e decisão |
|---|---|
| Recalls | 102 IDs distintos. Há 101 presets de uso e um importador descontinuado. Status e Stop de Expiration usam o motor diretamente. |
| Cinco caminhos antigos do Git | Download e Import migraram para Deprecated. O Recall Re-Target perdeu o hífen inicial. Show Selection V4 e V5 saíram do nome [DEV]. Atualizar caminhos fixos usados por clientes antigos. |
| Re-Target Files | O filtro SEARCH_SUBFOLDERS de Audio e Video da V4 deu lugar à indexação recursiva. Conferir nomes duplicados e ALL_INSTANCES em cópia. |
| Apply Cue Template | A ação está disponível na V4 e V5. O arquivo de alias Route cues to template está presente apenas na V4. Utilities redireciona a chamada pelo nome antigo. |
| Move to Cut List V5 | A restauração usa as flags de triggers e armado salvas em Notes. Procura o grupo e a posição pelos vizinhos e índice. Falta ensaio no QLab. |
| Add Section Heading V5 | O Recall define HEADING_POSITION. before cria um Memo antes da primeira cue, after cria um depois da última e section cria ambos. Sem valor, cria ambos. |
| Trim Audio Silence V5 | Exibe a quantidade de mídias e pede confirmação antes de analisar. |
| Startup e Show Selection | A configuração antiga STARTUP_LIST_NAME permanece aceita. Show Selection incorpora AUTO e configuração de elenco. Conferir Memos, listas e seleção em duplicata. |
| Bundle | A ação 1.2.0 compara o conteúdo dos arquivos e preserva destinos diferentes com sufixo numérico. A avaliação das demais variantes fica pendente. |
| AutoSave | Disponível no código da V4. V3 pendente de desenvolvimento. Fontes V5 preservados em Archive/AutoSave-V5, fora do pacote. |
| Manager | 0.1.23 inclui MediaTools.py na biblioteca compartilhada. A leitura de Recalls prioriza Media Convert pelo caminho atual. |
| Playhead e Devamp | Next, Previous, Selected Cue e Devamp Beat Grid têm Recalls, IDs e metadados. Usam o contexto de Utilities. Devamp requer Edit. |
| Ferramentas locais | QLab Remote em Tools, versão anterior em Archive. Quatro testes de Bundle Manager e simulação da ponte passaram. Logs privados, showfiles, compilações antigas e pacotes históricos locais não foram importados. |

Não há validação de execução de todas as ações. O comparador identifica declarações por linha, ignora maiúsculas e pode incluir declarações de blocos comentados. O texto legado com bytes inválidos usa caracteres de substituição apenas na leitura. A tabela não detecta mudanças internas em funções com o mesmo nome. A suíte antiga workspace_binding.py ainda aponta para Tools/Scripts.

| Fonte sem extensão | Versão | Git | Nomes do Git ausentes hoje | Cópia 2 | Backup | Nomes ausentes do backup | Destino ou descrição | Hash |
|---|---|---|---|---|---|---|---|---|
| Applescript Utilities | 1.19.0 | alterado | script_about | alterado | alterado | cue_name, cue_name_popup, cue_position | Provides shared configuration, QLab version detection, metadata parsing and cue utilities. | 622e3fb9c094 |
| Recall Script/Marker Tools | 1.0.0 | novo | — | novo | novo | — | Tools:Marker Tools.scpt | e67c9aac6650 |
| Recall Script/Main Volume | 1.1.0 | novo | — | novo | novo | — | Cue:Inspector:Audio Level:Set Level.scpt | 5debfe147923 |
| Recall Script/Navigate Fade | 1.0.1 | novo | — | novo | novo | — | View:Navigate Cues.scpt | 9d6a00fbe66b |
| Recall Script/Add Cue - Arm | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 1328d9629d7e |
| Recall Script/Add Cue - Audio | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 4e0b874d3f38 |
| Recall Script/Add Cue - Camera | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | d5fb3e9395c7 |
| Recall Script/Add Cue - Devamp | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 0c788edd37d9 |
| Recall Script/Add Cue - Disarm | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 660639b590cf |
| Recall Script/Add Cue - Fade In | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | d22603a34169 |
| Recall Script/Add Cue - Fade Out | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | b5c7004db148 |
| Recall Script/Add Cue - Fade | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 66a16e8285c7 |
| Recall Script/Add Cue - GoTo | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | fe4ded9248bc |
| Recall Script/Add Cue - Group | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | f2cb29682cfc |
| Recall Script/Add Cue - Light | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | d87b45a94b87 |
| Recall Script/Add Cue - Load | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 742a32f674c0 |
| Recall Script/Add Cue - MIDI File | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 5b5e689a5490 |
| Recall Script/Add Cue - MIDI | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 79ac3dc311f9 |
| Recall Script/Add Cue - Memo | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 0b27e93c89ac |
| Recall Script/Add Cue - Mic | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | f04de2a85524 |
| Recall Script/Add Cue - Network | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 3841898a9e45 |
| Recall Script/Add Cue - Pause | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 885184d2785d |
| Recall Script/Add Cue - Reset | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 7fd90c35c91e |
| Recall Script/Add Cue - Start | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 5077e44469e3 |
| Recall Script/Add Cue - Stop | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | eca6e1fabd7d |
| Recall Script/Add Cue - Target | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 569ecee204f5 |
| Recall Script/Add Cue - Text | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 88e627d83086 |
| Recall Script/Add Cue - Timecode | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | b9c11cc745a4 |
| Recall Script/Add Cue - Video | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | eea7faa99bc3 |
| Recall Script/Add Cue - Wait | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 61b366cea6d9 |
| Recall Script/Add Cue | 5.0.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Add Cue.scpt | 40387e45fc8f |
| Recall Script/Add Section Heading | 2.3.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | Tools:Add Section Heading.scpt | 9d94ea7bae6b |
| Recall Script/Apply Cue Template | 4.2.0 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Apply Cue Template.scpt | 859297491885 |
| Recall Script/AutoSave | 1.1.2 | novo | — | alterado | — | — | Files:AutoSave.scpt | be007078ba81 |
| Recall Script/Bundle & organize | 1.1.2 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Files:Bundle & organize.scpt | 4e5f8df16761 |
| Recall Script/Clean or Reset Cue Name | 1.0.2 | novo | — | igual | — | — | Tools:Clean or Reset Cue Name.scpt | b7aadddca0e6 |
| Recall Script/Create Line Check Cues | 4.3.4 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | Tools:Create Line Check Cues.scpt | 0ae9f56382ad |
| Recall Script/Cue Adjust Selection | 1.0.2 | novo | — | igual | — | — | Cue:Inspector:Cue Adjust Selection.scpt | 13ee6a2a4163 |
| Recall Script/Cue Expiration Status | 1.4.2 | novo | — | alterado | — | — | Cue Expiration status | e93861bbd732 |
| Recall Script/Cue Expiration Stop | 1.4.2 | novo | — | alterado | — | — | Cue Expiration stop | 50459c256563 |
| Recall Script/Devamp Beat Grid | 1.0.2 | novo | — | novo | — | — | Tools:Devamp Beat Grid.scpt | 4030e71ba1d2 |
| Recall Script/Import and export csv | 2.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | Files:Import and export csv.scpt | 0329c8a1eddd |
| Recall Script/Import scripts as cues or linked | 3.8.2 | alterado | — | alterado | alterado | — | Imports scripts into QLab as embedded or linked Script cues. | 4dbdf93b1685 |
| Recall Script/Jump to End | 1.0.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Jump to End.scpt | 0cca87e9d12c |
| Recall Script/Level normalization | 2024.3.2 | alterado | getscriptfromlibrary | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Level Normalize:Level Normalize.scpt | 1b91a361543f |
| Recall Script/Loop Cue | 1.2.2 | novo | — | igual | — | — | SFX Variations:Loop Cue.scpt | cd1ca581d88e |
| Recall Script/Media Convert | 3.0.2 | novo | — | novo | — | — | Cue:Inspector:Audio Level:Media Convert.scpt | f69ddd6a1328 |
| Recall Script/Move to Cut List | 6.7 | alterado | getscriptfromlibrary | alterado | alterado | getscriptfromlibrary, qs_target_id | Tools:Move to Cut List.scpt | fe060a8ea974 |
| Recall Script/Navigate Audio Cue | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | bfe66afcc274 |
| Recall Script/Navigate Broken Cue | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | ae7ed10554f8 |
| Recall Script/Navigate Color Cue | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | b27d586a5c4c |
| Recall Script/Navigate Loaded Cue | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | 0350206bf633 |
| Recall Script/Navigate Output Cue | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | 65ba3b2028e8 |
| Recall Script/Navigate Paused Cue | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | 3b222b54b91c |
| Recall Script/Navigate Running Cue | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | b7147f4b6b28 |
| Recall Script/Navigate Video Cue | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | 144b9e320d66 |
| Recall Script/Navigate | 3.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Navigate Cues.scpt | 4627e782a718 |
| Recall Script/Playhead - Next | 1.0.2 | novo | — | novo | — | — | Control:Playhead:Next.scpt | db0712a55a5f |
| Recall Script/Playhead - Previous | 1.0.2 | novo | — | novo | — | — | Control:Playhead:Previous.scpt | e392d15e0eca |
| Recall Script/Playhead - Selected Cue | 1.0.2 | novo | — | novo | — | — | Control:Playhead:Selected Cue.scpt | 902d6f97bb2c |
| Recall Script/QLab Time & Loops Multi Toggle | 1.4.2 | novo | — | igual | — | — | Cue:Inspector:Time & Loops:QLab Time & Loops Multi Toggle.scpt | f5d3fbee6317 |
| Recall Script/Random Repeat Cue | 1.0.2 | novo | — | igual | — | — | SFX Variations:Random Repeat Cue.scpt | 746a8759ac24 |
| Recall Script/Re-Target Files | 2.0.3 | novo | — | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Basics:Re-Target Files.scpt | cb46152c61d1 |
| Recall Script/Record_logic | 1.0.2 | novo | — | igual | — | — | Control:Applications:Logic Pro:Record_logic.scpt | bfc25343d473 |
| Recall Script/Renumber Select Cues | 4.5.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | Tools:Renumber select cues.scpt | f534f300249b |
| Recall Script/Reveal target audio file in finder | 2.3.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Basics:Reveal target audio file in finder.scpt | f9f045a4510e |
| Recall Script/SET COLOR BY TYPE | 1.0.2 | novo | — | igual | — | — | Tools:SET COLOR BY TYPE.scpt | 88f7c1464243 |
| Recall Script/SPLIT selected Audio Cue at waveform cursor | 1.0.2 | alterado | getscriptfromlibrary | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Time & Loops:SPLIT selected Audio Cue at waveform cursor.scpt | d32724812840 |
| Recall Script/Sanitize Q Name | 2.4.2 | novo | — | igual | — | — | Tools:Sanitize Q Name.scpt | 8c61b5476b03 |
| Recall Script/Save New Version | 3.0.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | Files:Save New Version.scpt | e72686caadbb |
| Recall Script/Set color | 2.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Basics:Set Color.scpt | 634df8bb6479 |
| Recall Script/Set level +0 Absolute | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | d7b940dac0ed |
| Recall Script/Set level +1 | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | 22df8023364d |
| Recall Script/Set level +10 | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | bb23ef3a4092 |
| Recall Script/Set level +2.5 | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | 33d2f75bd919 |
| Recall Script/Set level -1 | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | 3bb4b7a40743 |
| Recall Script/Set level -10 | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | c0571da01107 |
| Recall Script/Set level -120 | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | c24449ca1c1b |
| Recall Script/Set level -2.5 | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | 3f890db16670 |
| Recall Script/Set level delta | 1.3.3 | alterado | getscriptfromlibrary, script_separate_process | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Audio Level:Set Level.scpt | 8e056ba24bc5 |
| Recall Script/Show Logger - Create Marks | 1.0.2 | novo | — | igual | — | — | Tools:Show Logger.scpt | 36bb11be943b |
| Recall Script/Show Logger - Marker | 1.0.2 | novo | — | igual | — | — | Tools:Show Logger.scpt | c1b1d9a76d02 |
| Recall Script/Show Logger - Report | 1.0.2 | novo | — | igual | — | — | Tools:Show Logger.scpt | 91a33f8567a3 |
| Recall Script/Show Logger - Start | 1.0.2 | novo | — | igual | — | — | Tools:Show Logger.scpt | 05cfea5321dc |
| Recall Script/Show Logger - Status | 1.0.2 | novo | — | igual | — | — | Tools:Show Logger.scpt | 0ecc86666ebe |
| Recall Script/Show Logger - Stop | 1.0.2 | novo | — | igual | — | — | Tools:Show Logger.scpt | 8dbde168f0d2 |
| Recall Script/Show Mode | 1.2.0 | novo | — | igual | — | — | View:Show Mode.scpt | 2b121df917cf |
| Recall Script/Show Selection | 1.0.3 | novo | — | igual | alterado | getscriptfromlibrary, qs_target_id | Tools:Show Selection.scpt | b67390003440 |
| Recall Script/Shuffles child cues inside a Group | 1.3.2 | novo | — | igual | — | — | SFX Variations:Shuffles child cues inside a Group.scpt | c9c4bfc8c3f0 |
| Recall Script/Skip Disarmed Cues | 1.5.2 | alterado | getscriptfromlibrary, script_separate_process | igual | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Basics:Skip Disarmed Cues.scpt | f1f683bd5e99 |
| Recall Script/Startup Scripts | 1.0.4 | novo | — | alterado | — | — | Tools:Startup Scripts.scpt | d309d84e034c |
| Recall Script/Switch List Cue 1 | 1.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Switch List Cue.scpt | 1407ff7d0208 |
| Recall Script/Switch List Cue 2 | 1.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Switch List Cue.scpt | 7eeb77938f8d |
| Recall Script/Switch List Cue 3 | 1.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Switch List Cue.scpt | 838098cd4d63 |
| Recall Script/Switch List Cue 4 | 1.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Switch List Cue.scpt | 5a6cd28677ad |
| Recall Script/Switch List Cue 5 | 1.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Switch List Cue.scpt | 4da7c4ce471b |
| Recall Script/Switch List Cue 6 | 1.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Switch List Cue.scpt | 24fe1d58ea19 |
| Recall Script/Switch List Cue 7 | 1.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Switch List Cue.scpt | 07d306efbf44 |
| Recall Script/Switch List Cue | 1.1.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Switch List Cue.scpt | d851a7e2958e |
| Recall Script/Toggle Arm | 2024.10.3 | alterado | getscriptfromlibrary | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Basics:QLab Multi Toggle.scpt | da939b1f8dcf |
| Recall Script/Toggle Autoload | 2024.10.3 | alterado | getscriptfromlibrary | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Basics:QLab Multi Toggle.scpt | 473324639429 |
| Recall Script/Toggle Flag | 2024.10.3 | alterado | getscriptfromlibrary | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Basics:QLab Multi Toggle.scpt | aada21394c43 |
| Recall Script/Toggle Skip If Disarmed | 1.0.2 | novo | — | novo | novo | — | Cue:Inspector:Basics:QLab Multi Toggle.scpt | 51a262f4bb2f |
| Recall Script/Trim Audio Silence | 1.9.2 | alterado | getscriptfromlibrary | alterado | alterado | getscriptfromlibrary, qs_target_id | Cue:Inspector:Time & Loops:Trim Audio Silence.scpt | 4ff62a7a57a2 |
| Recall Script/Undo Go | 5.10.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | View:Undo Go.scpt | ae300b610987 |
| Recall Script/Universal QLab Media Controller | 2.6.2 | alterado | getscriptfromlibrary | igual | alterado | getscriptfromlibrary, qs_target_id | Control:Applications:Media player control.scpt | b4be5653eccf |
| Recall Script/Update Cue Expiration | 1.4.2 | novo | — | igual | alterado | getscriptfromlibrary, qs_target_id | Tools:Update Cue Expiration.scpt | 2bd42b65b3e1 |
| V4/Control/Applications/Logic Pro/Record_logic | 1.0.0 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Sends the record shortcut to Logic Pro X and returns focus to QLab. | a35b0b7d0a1d |
| V4/Control/Applications/Media player control | 2.6.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | fade_duration, getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker, resolvedfadeduration | Controls playback in the selected media player. | 09a3935a8034 |
| V4/Cue/Add Cue | 5.1.0 | alterado | entercuelist, getscriptfromlibrary, script_about, script_qlab_compatibility, script_separate_process, script_tested_macos | alterado | alterado | addcues, applycueproperties, createcuelist, cue_name, cue_name_popup, cue_position, findcuelist, getscriptfromlibrary, placementplan, qsboundid, qsexpectedid, qsmajor, qspicker, resolvecuename, resolvedfadeduration | Creates a cue using the configured type, target and cue list. | 993805192607 |
| V4/Cue/Inspector/Audio Level/Apply Cue Template | 4.2.0 | novo | — | igual | — | — | Applies template routing to the selected cues. | 6db89bb329bf |
| V4/Cue/Inspector/Audio Level/Audio Convert | 3.0.0 | alterado | afconvertcmd, basenamewithoutext, ensurefolderexists, ffmpegcmd, hfstoposix, pickffmpeg, picktoolforformat, processcue, supported_utis, target_subfolder, tested_macos, tested_qlab, toolexists, workspaceaudiofolderposix | alterado | alterado | afconvertcmd, basenamewithoutext, ensurefolderexists, ffmpegcmd, hfstoposix, pickffmpeg, picktoolforformat, processcue, qsboundid, qsexpectedid, qsmajor, qspicker, supported_utis, target_subfolder, toolexists, workspaceaudiofolderposix | Cue:Inspector:Audio Level:Media Convert.scpt | 8a4b6cd13983 |
| V4/Cue/Inspector/Audio Level/Level Normalize/Level Normalize | 2024.8.0 | alterado | script_about, script_qlab_compatibility, script_tested_macos | alterado | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Measures loudness and adjusts selected audio cues to a reference LUFS level. | 63b5c4a7fa6a |
| V4/Cue/Inspector/Audio Level/Media Convert | 3.0.0 | novo | — | novo | — | — | Converts media and extracts individual tracks into the workspace. | ebd8e8748b92 |
| V4/Cue/Inspector/Audio Level/Route cues to template | 4.0.1 | alterado | script_author, tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, requires_permissions, script_author, separate_process, url | Cue:Inspector:Audio Level:Apply Cue Template.scpt | dd16cfe49dab |
| V4/Cue/Inspector/Audio Level/Set Level | 1.4.0 | alterado | getscriptfromlibrary, script_about, script_qlab_compatibility, script_separate_process, script_tested_macos | alterado | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Sets absolute or relative levels for selected cues and matrix channels. | 6035ee43e3ce |
| V4/Cue/Inspector/Basics/QLab Multi Toggle | 2024.11.0 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | alterado | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Toggles armed, flagged or auto-load states for multiple cues. | 0e859963dfef |
| V4/Cue/Inspector/Basics/Re-Target Files | 2.1.0 | alterado | search_subfolders, tested_macos, tested_qlab | alterado | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, search_subfolders | Replaces or relinks media file targets, including indirect selections. | 7f7e40f015e9 |
| V4/Cue/Inspector/Basics/Reveal target audio file in finder | 2.3.1 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Reveals the selected cue's file in Finder, following one cue target if needed. | 4b4737f5cc60 |
| V4/Cue/Inspector/Basics/Set Color | 2.1.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Applies a selected color to cues or cue lists. | b93497d72819 |
| V4/Cue/Inspector/Basics/Skip Disarmed Cues | 1.5 | alterado | script_about, script_qlab_compatibility, script_separate_process, script_tested_macos | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Sends GO and advances past disarmed cues. | 84f5194dbd98 |
| V4/Cue/Inspector/Cue Adjust Selection | 1.0.1 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Adjusts properties of selected cues in a batch. | e24922d40375 |
| V4/Cue/Inspector/Time & Loops/QLab Time & Loops Multi Toggle | 1.4.1 | alterado | tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Adjusts timing, loops, playback rate and pitch for selected cues. | de730d5ff178 |
| V4/Cue/Inspector/Time & Loops/SPLIT selected Audio Cue at waveform cursor | 1.1.0 | alterado | displayalert, tested_macos, tested_qlab | alterado | alterado | displayalert, qsboundid, qsexpectedid, qsmajor, qspicker | Splits the selected audio cue at the waveform cursor. | da641c84ba3c |
| V4/Cue/Inspector/Time & Loops/Trim Audio Silence | 1.10.0 | alterado | script_link, script_tested_macos, script_tested_qlab | alterado | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Detects and trims silence in selected audio and video cues. | 27cfcad24b72 |
| V4/Cue/Inspector/Time & Loops/U- load nest of cues to waveform CURSOR | 1.0.0 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Loads nested cues at the waveform cursor position. | 86addbb6ff88 |
| V4/Files/AutoSave | 1.1.1 | alterado | script_about, script_date, script_testedqlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Creates a backup of the current QLab workspace. | 1706b6e57fd5 |
| V4/Files/AutoSave_Close | 1.1.1 | alterado | script_testedmacos | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Quits the AutoSave_DEMO application. | df5f4b126692 |
| V4/Files/AutoSave_Open | 1.1.1 | alterado | script_testedmacos | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Launches the AutoSave_DEMO application. | 50c78992c1c0 |
| V4/Files/Bundle & organize | 1.2.0 | alterado | copyfile, movefile, script_separate_process, tested_macos, tested_qlab | alterado | alterado | copyfile, movefile, qsboundid, qsexpectedid, qsmajor, qspicker | Copies or moves workspace media into organized folders. | f6b6a90d93c9 |
| V4/Files/Import and export csv | 2.1.1 | alterado | script_about | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Transfers cue data between QLab and delimited text files. | cd848c80e034 |
| V4/Files/Label files in use | 1.1.1 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Labels files referenced by the workspace in Finder. | 669c8751ee03 |
| V4/Files/Save New Version | 3.0.1 | alterado | util | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, util | Saves a new workspace version with an incremented version number. | a11940ebd11c |
| V4/SFX Variations/Loop Cue | 1.2.1 | alterado | script_separate_process, tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, resolvedplaycount | Repeats a target cue indefinitely or for a configured number of plays. | 135ee58c9a20 |
| V4/SFX Variations/Random Repeat Cue | 1.0.1 | alterado | script_separate_process, tested_macos, tested_qlab | igual | alterado | play_count, qsboundid, qsexpectedid, qsmajor, qspicker, resolvedplaycount | Starts and stops a target cue at randomized intervals. | 0850d4ef9f7c |
| V4/SFX Variations/Shuffles child cues inside a Group | 1.3.1 | alterado | script_separate_process, tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, resolvedtargetnumber, target_cue_number | Shuffles child cues and configures auto-follow playback. | 11f1f71f060c |
| V4/Tools/Add Section Heading | 2.3.1 | alterado | script_about, script_qlab_compatibility, script_tested_macos | igual | — | — | Inserts a Memo cue as a section heading. | 60b804a7aaf6 |
| V4/Tools/Clean or Reset Cue Name | 1.0.1 | alterado | tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Cleans cue names or restores their defaults. | 37e953f92913 |
| V4/Tools/Create Line Check Cues | 4.3.3 | alterado | getscriptfromlibrary, script_separate_process, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker, resolvedfadeduration | Builds a line check group in the target cue list. | 056d929a399d |
| V4/Tools/Move to Cut List | 5.2.0 | alterado | cleanupvalue, clearstoredvarsfromnotes, getscriptfromlibrary, stripchars, tested_macos, tested_qlab | alterado | alterado | cleanupvalue, clearstoredvarsfromnotes, getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker, stripchars | Moves selected cues to the cut list and disables their triggers. | d326ab17a247 |
| V4/Tools/Renumber select cues | 4.5.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab, util | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker, util | Renumbers selected cues with configurable padding, prefixes and suffixes. | b6f1d2d85d02 |
| V4/Tools/SET COLOR BY TYPE | 1.0.0 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Assigns colors according to cue type. | 4121641a86b9 |
| V4/Tools/Sanitize Q Name | 2.4.1 | alterado | script_about, script_qlab_compatibility, script_separate_process, script_tested_macos, util | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, util | Removes unwanted file extensions from cue names and optionally renumbers cues. | 9e958610bb0c |
| V4/Tools/Show Selection | 1.2.1 | novo | — | igual | alterado | findoptionalnamedgroup, getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Selects show cue lists or cast members and updates control cue targets. | 7d8c6a356eb2 |
| V4/Tools/Speaker Polarity Check | 1.0.1 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Runs a speaker polarity check using test audio. | 5304d57c6f50 |
| V4/Tools/Startup Scripts | 1.0.2 | novo | — | alterado | — | — | Starts configured scripts or reveals their configuration Memo. | cd404a1cd495 |
| V4/View/Jump to End | 1.0.1 | alterado | tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Starts the selected cue near its end. | ffb274bd0efb |
| V4/View/Navigate Cues | 3.6.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Selects cues by state, color, output or shared target. | fe9172cc5de6 |
| V4/View/Switch List Cue | 1.1.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Switches to a cue list by name or index. | 49bbc658e77f |
| V4/View/Undo Go | 5.10.2 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Stops the previous GO sequence and cancels active pre-waits. | d5fcde7d6e48 |
| V5/Control/Applications/Logic Pro/Record_logic | 1.0.0 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Sends the record shortcut to Logic Pro X and returns focus to QLab. | 29e6eee704b0 |
| V5/Control/Applications/Media player control | 2.6.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | fade_duration, getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker, resolvedfadeduration | Controls playback in the selected media player. | 37f2f9a2eed6 |
| V5/Control/Playhead/Next | 1.0.0 | novo | — | novo | — | — | Moves the playhead down. | 2361f19fabcf |
| V5/Control/Playhead/Previous | 1.0.0 | novo | — | novo | — | — | Moves the playhead up. | 135520d4a876 |
| V5/Control/Playhead/Selected Cue | 1.0.0 | novo | — | novo | — | — | Moves the playhead to the single selected cue. | 9ccdf8d914e5 |
| V5/Cue/Add Cue | 5.1.0 | alterado | entercuelist, getscriptfromlibrary, script_about, script_qlab_compatibility, script_separate_process, script_tested_macos | alterado | alterado | addcues, applycueproperties, createcuelist, cue_name, cue_name_popup, cue_position, findcuelist, getscriptfromlibrary, placementplan, qsboundid, qsexpectedid, qsmajor, qspicker, resolvecuename, resolvedfadeduration | Creates a cue using the configured type, target and cue list. | 7026b956f277 |
| V5/Cue/Inspector/Audio Level/Apply Cue Template | 4.2.0 | alterado | tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Applies template routing to the selected cues. | 1734ee4d8534 |
| V5/Cue/Inspector/Audio Level/Audio Convert | 3.0.0 | alterado | afconvertcmd, basenamewithoutext, ensurefolderexists, ffmpegcmd, hfstoposix, pickffmpeg, picktoolforformat, processcue, supported_utis, target_subfolder, tested_macos, tested_qlab, toolexists, workspaceaudiofolderposix | alterado | alterado | afconvertcmd, basenamewithoutext, ensurefolderexists, ffmpegcmd, hfstoposix, pickffmpeg, picktoolforformat, processcue, qsboundid, qsexpectedid, qsmajor, qspicker, supported_utis, target_subfolder, toolexists, workspaceaudiofolderposix | Cue:Inspector:Audio Level:Media Convert.scpt | 0110db2918d1 |
| V5/Cue/Inspector/Audio Level/Level Normalize/Level Normalize | 2024.8.0 | alterado | basenameposix, notify, script_about, script_qlab_compatibility, script_tested_macos | alterado | alterado | basenameposix, notify, qsboundid, qsexpectedid, qsmajor, qspicker | Measures loudness and adjusts selected audio and video cues to a reference LUFS level. | b7c14be655b5 |
| V5/Cue/Inspector/Audio Level/Media Convert | 3.0.1 | novo | — | novo | — | — | Converts media and extracts individual tracks into the workspace. | 242daa2c365a |
| V5/Cue/Inspector/Audio Level/Set Level | 1.7.0 | alterado | getscriptfromlibrary, script_about, script_qlab_compatibility, script_separate_process, script_tested_macos | alterado | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Sets absolute or relative levels for selected cues and matrix channels. Shows the current level and cumulative change for one cue and channel. | ae27a8a73d57 |
| V5/Cue/Inspector/Basics/QLab Multi Toggle | 2024.12.0 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | alterado | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Toggles armed, flagged, auto-load or Skip If Disarmed states for multiple cues. | 0f69c5a88cb8 |
| V5/Cue/Inspector/Basics/Re-Target Files | 2.1.0 | novo | — | alterado | — | — | Replaces or relinks media file targets, including indirect selections. | 2f21e2a167b0 |
| V5/Cue/Inspector/Basics/Reveal target audio file in finder | 2.3.1 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Reveals the selected cue's file in Finder, following one cue target if needed. | d65fc411eb40 |
| V5/Cue/Inspector/Basics/Set Color | 2.1.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Applies a selected color to cues or cue lists. | f61b9d14af7e |
| V5/Cue/Inspector/Basics/Skip Disarmed Cues | 1.6 | alterado | script_about, script_qlab_compatibility, script_separate_process, script_tested_macos | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Sends GO and advances past disarmed cues. | f0e77cb13dbe |
| V5/Cue/Inspector/Cue Adjust Selection | 1.0.1 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Adjusts properties of selected cues in a batch. | 657229e01ff4 |
| V5/Cue/Inspector/Time & Loops/QLab Time & Loops Multi Toggle | 1.4.1 | alterado | tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Adjusts timing, loops, playback rate and pitch for selected cues. | db03e6319dbb |
| V5/Cue/Inspector/Time & Loops/SPLIT selected Audio Cue at waveform cursor | 1.1.0 | alterado | displayalert, tested_macos, tested_qlab | alterado | alterado | displayalert, qsboundid, qsexpectedid, qsmajor, qspicker | Splits the selected audio cue at the waveform cursor. | 06002c3fbe14 |
| V5/Cue/Inspector/Time & Loops/Trim Audio Silence | 1.10.1 | alterado | analysis_timeout, confirmtime, consecutivereads, detectionmargin, endthreshold, script_link, script_tested_macos, script_tested_qlab, theendpad, thestartpad, threshold | alterado | alterado | analysis_timeout, confirmtime, consecutivereads, detectionmargin, endthreshold, qsboundid, qsexpectedid, qsmajor, qspicker, soundtrackbounds, theendpad, thestartpad, threshold | Trims selected audio and video cues using the first audio track with adaptive or manual thresholds. | e3f097c22820 |
| V5/Files/Bundle & organize | 1.2.0 | alterado | copyfile, movefile, script_separate_process, tested_macos, tested_qlab | alterado | alterado | copyfile, movefile, qsboundid, qsexpectedid, qsmajor, qspicker | Copies or moves workspace media into organized folders. | 00768d8f0817 |
| V5/Files/Import and export csv | 2.1.1 | alterado | script_about | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Transfers cue data between QLab and delimited text files. | c7deefdf0ec4 |
| V5/Files/Save New Version | 3.0.1 | alterado | util | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, util | Saves a new workspace version with an incremented version number. | 07b471370999 |
| V5/SFX Variations/Loop Cue | 1.2.1 | alterado | script_separate_process, tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, resolvedplaycount | Repeats a target cue indefinitely or for a configured number of plays. | 443b71d3a2a5 |
| V5/SFX Variations/Random Repeat Cue | 1.0.1 | alterado | script_separate_process, tested_macos, tested_qlab | igual | alterado | play_count, qsboundid, qsexpectedid, qsmajor, qspicker, resolvedplaycount | Starts and stops a target cue at randomized intervals. | 9377349d057e |
| V5/SFX Variations/Shuffles child cues inside a Group | 1.3.1 | alterado | script_separate_process, tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, resolvedtargetnumber, target_cue_number | Shuffles child cues and configures auto-follow playback. | dd9c8ae72899 |
| V5/Tools/Marker Tools | 1.0.0 | novo | — | novo | novo | — | Imports, exports and adjusts slice markers. | bc96f9aa8e7b |
| V5/Tools/Add Section Heading | 2.4.2 | alterado | script_about, script_qlab_compatibility, script_tested_macos | alterado | — | — | Adds a Memo before, after or at both ends of the selection. | 7c4c647a4a26 |
| V5/Tools/Clean or Reset Cue Name | 1.0.1 | alterado | tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Cleans cue names or restores their defaults. | b628036c0e19 |
| V5/Tools/Create Line Check Cues | 4.3.3 | alterado | getscriptfromlibrary, script_separate_process, subfilename, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, preparespeechfiles, qsboundid, qsexpectedid, qsmajor, qspicker, resolvedfadeduration, subfilename | Builds a line check group in the target cue list. | dab8cc326e98 |
| V5/Tools/Cue Expiration/Cue Expiration Monitor | 0.2.1 | novo | — | novo | — | — | — | c152bfc5493f |
| V5/Tools/Cue Expiration/Update Cue Expiration | 1.4.0 | novo | — | novo | — | — | Indexes cues marked EXP:: TRUE and their targets in the EXP.CONFIG Memo. | 4a7d55f9e309 |
| V5/Tools/Devamp Beat Grid | 1.0.0 | novo | — | alterado | alterado | qsexpectedid, qsmajor, qspicker | Adds slice markers at fixed beat intervals. | c9951faa2e26 |
| V5/Tools/Move to Cut List | 5.2.0 | alterado | cleanupvalue, clearstoredvarsfromnotes, getscriptfromlibrary, stripchars | alterado | alterado | cleanupvalue, clearstoredvarsfromnotes, getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker, stripchars | Moves selected cues to the cut list and disables their triggers. | d467b1fee015 |
| V5/Tools/Renumber select cues | 4.5.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab, util | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker, util | Renumbers selected cues with configurable padding, prefixes and suffixes. | 0c81ff056f44 |
| V5/Tools/SET COLOR BY TYPE | 1.0.0 | alterado | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Assigns colors according to cue type. | aa5553f1ac23 |
| V5/Tools/Sanitize Q Name | 2.4.1 | alterado | script_about, script_qlab_compatibility, script_separate_process, script_tested_macos, util | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker, util | Removes unwanted file extensions from cue names and optionally renumbers cues. | 892e4e6b611b |
| V5/Tools/Show Logger | 1.0.1 | novo | — | alterado | — | — | Controls the recorder for one QLab 5 workspace. | 27dc23c976de |
| V5/Tools/Show Selection | 1.2.1 | novo | — | igual | alterado | findoptionalnamedgroup, getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Selects show cue lists or cast members and updates control cue targets. | 3fc9a8ab1a4f |
| V5/Tools/Startup Scripts | 1.0.2 | novo | — | alterado | — | — | Starts configured scripts or reveals their configuration Memo. | bef07ec5144a |
| V5/View/Jump to End | 1.0.1 | alterado | tested_macos, tested_qlab | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Starts the selected cue near its end. | 969aee0cd693 |
| V5/View/Navigate Cues | 3.7.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Selects cues by state, color, output or shared target. | 3f0d2e08f404 |
| V5/View/Show Mode | 1.2.1 | novo | — | igual | alterado | qsboundid, qsexpectedid, qsmajor, qspicker | Toggles the active workspace between Show Mode and Edit Mode. | 22fc214c7b9b |
| V5/View/Switch List Cue | 1.1.1 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Switches to a cue list by name or index. | ef2001dedd21 |
| V5/View/Undo Go | 5.10.2 | alterado | getscriptfromlibrary, tested_macos, tested_qlab | igual | alterado | getscriptfromlibrary, qsboundid, qsexpectedid, qsmajor, qspicker | Stops the previous GO sequence and cancels active pre-waits. | c32d5aad885c |
