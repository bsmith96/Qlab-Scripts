[Início](Home)  ›  [Scripts](Scripts)

# 🛠️ Sanitize Q Name

Remova extensões de arquivo dos nomes das cues e, se quiser, renumere as cues.

`QLab 4` `QLab 5` · `v2.4.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Nomes derivados de arquivos |
| ▶️ Acionamento | [Sanitize Q Name](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | true |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Selecione uma amostra como `01_Rain.wav`. Verifique a lista de extensões e os interruptores de normalização.
2. Execute a limpeza e compare espaçamento, case e numeração com o original.

> ⚠️ Deixe a renumeração opcional desativada se outro sistema depender dos números das cues.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Sanitize Q Name](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Sanitize%20Q%20Name.applescript) | Somente em Edit Mode | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `FORBIDDEN_EXTENSIONS` | `{".aaf", ".mp4", ".mov"}` | Sufixos do nome do arquivo a remover |
| `NORMALIZE_TO_LOWER` | `true` | Converter nomes para minúsculas |
| `REMOVE_DOUBLE_SPACES` | `true` | Reduzir espaços consecutivos a um único espaço |
| `REMOVE_LEADING_NUMBERS` | `true` | Remover prefixos numéricos |
| `ADD_PREFIX_SUFFIX` | `false` | Aplicar texto de nomeação adicional |
| `APPLY_TO` | `"q number"` | Campo da cue a modificar |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Sanitize%20Q%20Name.applescript) | 2.4.1 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+, Renumber select cues.scpt (optional) |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Sanitize%20Q%20Name.applescript) | 2.4.1 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+, Renumber select cues.scpt (optional) |

Créditos · Antonio Nunes / Baseado no trabalho de Sam Schloegel

Arquivo instalado · `Tools/Sanitize Q Name.scpt`

</details>

## 🔗 Veja também

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Move to Cut List](Move-to-Cut-List) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
