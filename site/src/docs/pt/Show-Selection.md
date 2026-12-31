[Início](Home)  ›  [Scripts](Scripts)

# 🛠️ Show Selection

Selecione listas de cues ou integrantes do elenco e atualize os alvos das cues de controle.

`QLab 4` `QLab 5` · `v1.2.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Grupos de controle do espetáculo e do elenco |
| ▶️ Acionamento | [Show Selection](Recalls) |
| ⚙️ Run in separate process | true |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Confira se os nomes configurados correspondem a `Script Files`, `Show Select`, `Character`, `Cast` e `Current Cast`.
2. Escolha um espetáculo ou elenco e confira os alvos atualizados das cues de controle e o Memo de estado.

> ⚠️ Confira um personagem representativo antes de prosseguir. Preserve as notas de estado em Notes ao editar o modelo.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Show Selection](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Selection.applescript) | Herdado | `SHOW_SEL_MODE="B", RUN_MODE_DEFAULT="AUTO"` |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `SHOW_SEL_MODE` | `"B"` | Modo de seleção do espetáculo |
| `RUN_MODE_DEFAULT` | `"PROMPT"` | Comportamento inicial do prompt ou execução |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Show%20Selection.applescript) | 1.2.1 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Show%20Selection.applescript) | 1.2.1 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `Tools/Show Selection.scpt`

Inicializadores · `initShowSelectionConfig()`

</details>

## 🔗 Veja também

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Move to Cut List](Move-to-Cut-List) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
