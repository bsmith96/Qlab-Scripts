[Início](Home)  ›  [Scripts](Scripts)

# 🛠️ Add Section Heading

Insira uma cue Memo como título de seção.

`QLab 4` `QLab 5` · `v2.3.1` `v2.4.2` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Seleção contínua |
| ▶️ Acionamento | [Add Section Heading](Recalls) |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Selecione da primeira à última cue da seção.
2. Digite o título quando solicitado. Confira se as posições das cues Memo correspondem ao Recall.

> ⚠️ Confira os modos de continuação nas duas extremidades da seleção antes de pressionar GO.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Add Section Heading](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Section%20Heading.applescript) | Herdado | — |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `HEADING_POSITION` | `"section"` | Posição do título da seção |
| `MEMO_AUTO_CONTINUE` | `false` | Continuar a partir do Memo inserido |
| `SECTION_NAME` | `"==== New Section ===="` | Texto de cabeçalho sugerido |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Add%20Section%20Heading.applescript) | 2.3.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Add%20Section%20Heading.applescript) | 2.4.2 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `Tools/Add Section Heading.scpt`

</details>

## Colocação em QLab 5

No Recall, defina `HEADING_POSITION` para `"before"` para uma abertura Memo, `"after"` para um fechamento Memo ou `"section"` para ambos. Remova o `--` líder para ativar a atribuição. Sem posição explícita, V5 envolve a seleção. `SECTION_NAME` fornece o texto inicial e `MEMO_AUTO_CONTINUE` controla a continuação.

## 🔗 Veja também

[Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Move to Cut List](Move-to-Cut-List) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
