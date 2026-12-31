[Início](Home)  ›  [Índice](Contents)

# 📐 Padrões da biblioteca

Valores de retorno compartilhados do Utilities. Verifique a página de script para as configurações que ele realmente usa. Veja [precedence](Configuration).

| Chave | Recuo | Objecto |
| --- | --- | --- |
| `SHOW_SEL_MODE` | `"B"` | Modo de seleção do espetáculo |
| `RUN_MODE_DEFAULT` | `"PROMPT"` | Comportamento inicial do prompt ou execução |
| `APPEND_TARGET_TO_NAME` | `false` | Incluir o nome de exibição do alvo resolvido |
| `USE_DIRECT_SELECTION_TARGET` | `false` | Usar a própria seleção como alvo, mesmo quando ela aponta para outra cue |
| `TARGET_LIST_NAME` | `""` | Vazio usa a lista atual em Add Cue e Create Line Check Cues e o índice em Switch List Cue. |
| `CUE_TYPE` | `"start"` | Tipo da nova cue, como Audio, Start, Fade ou Group |
| `CREATE_LIST_IF_MISSING` | `true` | Criar um destino ausente |
| `ADD_CUE_POPUP` | `false` | Pedir uma lista |
| `SHOW_NOTIFICATIONS` | `true` | Mostrar os avisos de conclusão |
| `SKIP_IF_DISARMED` | `false` | Ativar Skip If Disarmed no QLab 5 |
| `SET_CUE_ARMED` | `true` | Armar novas cues |
| `SET_CUE_AUTOLOAD` | `false` | Ativar Auto-load nas novas cues |
| `SET_CUE_FLAGGED` | `false` | Marcar novas cues com Flag |
| `SET_CUE_CONTINUE` | `"do_not_continue"` | Usar do_not_continue, auto_continue ou auto_follow |
| `FADE_DURATION` | Modelo de workspace (Fade) | Duração do Fade em segundos |
| `FADE_MODE` | Modelo do workspace | Destino absoluto ou alteração relativa |
| `FADE_STOP_TARGET` | Modelo do workspace | Ativar a paragem do alvo no fim |
| `FADE_POPUP` | `"simple"` em Fade Recalls | Opções off, simple ou advanced |
| `FORBIDDEN_EXTENSIONS` | `{".aaf", ".mp4", ".mov"}` | Sufixos do nome do arquivo a remover |
| `NORMALIZE_TO_LOWER` | `true` | Converter nomes para minúsculas |
| `REMOVE_DOUBLE_SPACES` | `true` | Reduzir espaços consecutivos a um único espaço |
| `REMOVE_LEADING_NUMBERS` | `true` | Remover prefixos numéricos |
| `ADD_PREFIX_SUFFIX` | `false` | Aplicar texto de nomeação adicional |
| `APPLY_TO` | `"q number"` | Campo da cue a modificar |
| `REFERENCE_LEVEL` | `-24` | Alvo de Loudness em LUFS |
| `LEVEL_MATRIX_LIST` | `{{0, 0}}` | Posições da matriz. {{0, 0}} indica o master |
| `LEVEL_DB` | `0` | Valor em dB ou variação relativa nas células selecionadas |
| `RELATIVE_MODE` | `false` | Aplicar uma alteração em relação aos valores existentes |
| `LEVEL_POPUP` | `false` | Pedir um nível quando suportado |
| `USER_CUE_LIST_INDEX` | `1` | Posição da lista, começando em 1 |
| `PRESERVE_PLAYHEAD` | `false` | Manter a posição de reprodução ao comutar |
| `CUE_PROPERTY` | `"armed"` | Propriedade a alterar (Arm, Flag ou Auto-load) |
| `MULTITOGGLE_POPUP` | `false` | Pedir um texto de pesquisa |
| `MULTITOGGLE_EXACT_MATCH` | `false` | Requer uma correspondência completa em vez de uma sub- sequência |
| `MULTITOGGLE_SCOPE_SELECTED_ONLY` | `true` | Restringir alterações às cues selecionadas |
| `DEFAULT_INCREMENT` | `1` | Distância entre números sucessivos |
| `PREFIX_POPUP` | `true` | Solicitar o prefixo |
| `SUFFIX_POPUP` | `false` | Solicitar o sufixo |
| `INCREMENT_POPUP` | `false` | Pedir o intervalo de numeração |
| `USE_GROUP_SUFFIX` | `true` | Aplicar as regras do sufixo do grupo |
| `EXTENDED_COLORS` | `true` | Incluir a paleta estendida |
| `COLOR_NAME` | `"red"` | Nome da cor da cue |
| `AUTO_THRESHOLD` | `true` | Estimar os limites do silêncio automaticamente |
| `TRIM_START_ENABLED` | `true` | Cortar o silêncio no início |
| `TRIM_END_ENABLED` | `true` | Cortar o silêncio no fim |
| `START_PAD_MS` | `1` | Manter estes milissegundos antes do áudio detectado |
| `END_PAD_MS` | `50` | Manter estes milissegundos após o áudio detectado |
| `START_THRESHOLD_DB` | `-40` | Nível de detecção manual de início em dB |
| `END_THRESHOLD_DB` | `-45` | Nível manual de detecção final em dB |
| `TARGET_FORMAT` | `"auto"` | Formato de saída, como wav, aif, flac ou mp3 |
| `BIT_DEPTH` | `"auto"` | Precisão da amostra de saída em bits |
| `SAMPLE_RATE` | `"auto"` | Amostras por segundo |
| `PREFERRED_TOOL` | `"auto"` | Ferramenta de conversão solicitada, sujeita a suporte de formato |
| `AUTO_CONVERT_AUDIO` | `true` | Permissão de conversão de mídia não suportada |
| `USER_APP` | `"None"` | Player a controlar |
| `USER_MODE` | `"complete"` | Interface de controle simples ou completa |
| `ACTION_TO_PERFORM` | `"fadein"` | Comando do player, como reproduzir, pausar ou aplicar um fade |
| `FADE_TIME` | `3` | Duração do fade no player |
| `FADE_TARGET_VOLUME` | `256` | Volume final em unidades específicas do player |
| `FADE_SOURCE_VOLUME` | `0` | Volume inicial em unidades específicas do player |
| `SPOTIFY_ARG` | `""` | Mídia URI, arquivo ou URL para a ação selecionada |
| `SEARCH_TERM` | `""` | Termo de busca no player |
| `PLAYLIST_NAME` | `"My Top Rated"` | Lista de reprodução a abrir |
| `VOLUME_PERCENT` | `80` | Volume, expresso em percentagem |
| `ENABLE_EQ` | `false` | Ativar a equalização do player quando disponível |
| `SHUFFLE_PLAYLIST` | `true` | Solicitar reprodução embaralhada |
| `REPEAT_PLAYLIST` | `true` | Solicitar repetição da lista de reprodução |
| `SET_VOLUME` | `0` | Valor do volume do player |
| `SCRIPT_LANG` | `"pt"` | Língua para as instruções de script suportadas |
| `NAVCUES_POPUP` | `true` | Mostrar as opções de navegação |
| `USER_PRESELECT_CUE` | `true` | Pré-selecionar a próxima ocorrência ou a anterior |
| `USER_INCLUDE_INDIRECT_MEDIA` | `false` | Incluir mídia alcançada através de um alvo |
| `USER_DIRECTION` | `"forward"` | Direção da busca (para frente ou para trás) |
| `USER_CUE_MODE` | `"SHARED"` | Filtrar por destino, estado, tipo de mídia ou saída |
| `USER_OUTPUT_COLUMN` | `1` | Coluna de saída para inspecionar |
| `USER_THRESH` | `-100` | Limiar de procura de saída em dB |
| `LINE_CHECK_POPUP` | `true` | Mostrar as opções de verificação de linha |
| `SOUNDCHECK_MODE` | `"audio"` | Modo de teste das saídas |
| `FOLLOW_WAIT` | `1` | Atraso em segundos. O texto vazio solicita operação manual |
| `HEADING_POSITION` | `"section"` | Posição do título da seção |
| `MEMO_AUTO_CONTINUE` | `false` | Continuar a partir do Memo inserido |
| `SECTION_NAME` | `"==== New Section ===="` | Texto de cabeçalho sugerido |
| `TEMPLATE_GROUP_NAME` | `"Routing templates"` | Grupo que contém predefinições de roteamento |
| `TEMPLATE_POPUP` | `true` | Perguntar qual modelo usar |
