[Início](Home)  ›  [Scripts](Scripts)

# 👁️ Switch List Cue

Alterne para uma lista de cues pelo nome ou índice.

`QLab 4` `QLab 5` · `v1.1.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Lista por nome ou índice |
| ▶️ Acionamento | [8 predefinições](Recalls) |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Escolha **Switch List Cue 1** para a primeira lista ou configure um destino pelo nome.
2. Verifique a lista ativa e a posição de reprodução antes de pressionar GO.

> ⚠️ Reordenar listas altera os destinos por índice. Prefira nomes para manter os destinos estáveis.


<details>
<summary><strong>🔗 Configurações do Recall · 8</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Switch List Cue 1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%201.applescript) | Herdado | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=1` |
| [Switch List Cue 2](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%202.applescript) | Herdado | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=2` |
| [Switch List Cue 3](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%203.applescript) | Herdado | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=3` |
| [Switch List Cue 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%204.applescript) | Herdado | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=4` |
| [Switch List Cue 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%205.applescript) | Herdado | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=5` |
| [Switch List Cue 6](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%206.applescript) | Herdado | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=6` |
| [Switch List Cue 7](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue%207.applescript) | Herdado | `TARGET_LIST_NAME="", USER_CUE_LIST_INDEX=7` |
| [Switch List Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Switch%20List%20Cue.applescript) | Herdado | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `TARGET_LIST_NAME` | `""` | Vazio usa USER_CUE_LIST_INDEX. |
| `USER_CUE_LIST_INDEX` | `1` | Posição da lista, começando em 1 |
| `PRESERVE_PLAYHEAD` | `false` | Manter a posição de reprodução ao comutar |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Switch%20List%20Cue.applescript) | 1.1.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Switch%20List%20Cue.applescript) | 1.1.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `View/Switch List Cue.scpt`

Inicializadores · `initCueConfig()`, `initCueListConfig()`

</details>

## 🔗 Veja também

[Jump to End](Jump-to-End) · [Navigate Cues](Navigate-Cues) · [Show Mode](Show-Mode) · [Undo Go](Undo-Go)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
