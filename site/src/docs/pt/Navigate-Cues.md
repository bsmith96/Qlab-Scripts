[Início](Home)  ›  [Scripts](Scripts)

# 👁️ Navigate Cues

## Inspecionar Fades no QLab 5

Em Edit Mode ou Show Mode, selecione uma cue de mídia ou uma cue Start, Stop ou Fade que a tenha como alvo. Execute Navigate Fade. O Inspector segue um único alvo direto. Confira número, nome, duração, modo, nível do master e ação de parada dos Fades associados. Selecione um Fade para navegar até ele sem executá-lo nem alterar seu alvo.

Seleciona cues por estado, cor, saída ou alvo compartilhado.

`QLab 4` `QLab 5` · `v3.7.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Filtro ou cue de referência |
| ▶️ Acionamento | [9 predefinições](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Selecione uma cue de referência para pesquisas de alvo compartilhado ou use **Navigate Broken Cue** para um passe de diagnóstico.
2. Verifique a próxima correspondência. Mude o `USER_DIRECTION` para reverter a pesquisa.

> ⚠️ Para buscar por saída, confira `USER_OUTPUT_COLUMN` e `USER_THRESH`. Alterar a seleção pode mover o cursor de reprodução vinculado.


<details>
<summary><strong>🔗 Configurações do Recall · 9</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Navigate Audio Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Audio%20Cue.applescript) | Somente em Edit Mode | `USER_CUE_MODE="AUDIO"` |
| [Navigate Broken Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Broken%20Cue.applescript) | Somente em Edit Mode | `USER_CUE_MODE="BROKEN"` |
| [Navigate Color Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Color%20Cue.applescript) | Somente em Edit Mode | `USER_CUE_MODE="COLOR"` |
| [Navigate Loaded Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Loaded%20Cue.applescript) | Somente em Edit Mode | `USER_CUE_MODE="LOADED"` |
| [Navigate Output Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Output%20Cue.applescript) | Somente em Edit Mode | `USER_CUE_MODE="OUTPUT"` |
| [Navigate Paused Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Paused%20Cue.applescript) | Somente em Edit Mode | `USER_CUE_MODE="PAUSED"` |
| [Navigate Running Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Running%20Cue.applescript) | Somente em Edit Mode | `USER_CUE_MODE="RUNNING"` |
| [Navigate Video Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate%20Video%20Cue.applescript) | Somente em Edit Mode | `USER_CUE_MODE="VIDEO"` |
| [Navigate](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Navigate.applescript) | Somente em Edit Mode | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `NAVCUES_POPUP` | `true` | Mostrar as opções de navegação |
| `USER_PRESELECT_CUE` | `true` | Pré-selecionar a próxima ocorrência ou a anterior |
| `USER_INCLUDE_INDIRECT_MEDIA` | `false` | Incluir mídia alcançada através de um alvo |
| `USER_DIRECTION` | `"forward"` | Direção da busca (para frente ou para trás) |
| `USER_CUE_MODE` | `"SHARED"` | Filtrar por destino, estado, tipo de mídia ou saída |
| `USER_OUTPUT_COLUMN` | `1` | Coluna de saída para inspecionar |
| `USER_THRESH` | `-100` | Limiar de procura de saída em dB |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Navigate%20Cues.applescript) | 3.6.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Navigate%20Cues.applescript) | 3.7.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `View/Navigate Cues.scpt`

Inicializadores · `initNavigationConfig()`

</details>

## 🔗 Veja também

[Jump to End](Jump-to-End) · [Show Mode](Show-Mode) · [Switch List Cue](Switch-List-Cue) · [Undo Go](Undo-Go)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
