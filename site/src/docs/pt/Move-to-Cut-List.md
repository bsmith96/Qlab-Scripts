[Início](Home)  ›  [Scripts](Scripts)

# 🛠️ Move to Cut List

Mova as cues selecionadas para a lista de cortes e desative seus gatilhos.

`QLab 4` `QLab 5` · `v5.2.0` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Cues selecionadas |
| ▶️ Acionamento | [Move to Cut List](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## Restaurar uma cue

Para restaurar uma cue, selecione-a na Cut List e execute o Recall. O script localiza a lista e o grupo pelos IDs salvos. Para decidir onde inserir a cue, procura a próxima cue do mesmo nível, depois a anterior e, por fim, usa o índice salvo. Se o grupo original não existir ou se houver conflito de numeração, a cue permanece na Cut List.

Preserve os campos `ORIG_` em Notes. Eles registram o estado Arm e a ativação dos gatilhos MIDI, Hotkey, Timecode e Wall Clock. Confira a posição e os gatilhos antes de pressionar GO. Na ausência dos registros, o script arma a cue e mantém os gatilhos cujo estado anterior é desconhecido.

## 🚀 Início rápido

1. Use um workspace duplicado. Selecione uma cue com um número reconhecível e gatilho.
2. Mova-o para a lista de cortes e inspecione o estado do gatilho. Teste a restauração na duplicata.

> ⚠️ Preserve os campos `ORIG_` em Notes. Após restaurar, confira a lista original, o número e os gatilhos.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Move to Cut List](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Move%20to%20Cut%20List.applescript) | Somente em Edit Mode | `TARGET_LIST_NAME="Cut List"` |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `TARGET_LIST_NAME` | `""` | O Recall define Cut List. É necessário um nome. |
| `COLOR_NAME` | `"red"` | Nome da cor da cue |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Move%20to%20Cut%20List.applescript) | 5.2.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Move%20to%20Cut%20List.applescript) | 5.2.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `Tools/Move to Cut List.scpt`

Inicializadores · `initColorConfig()`, `initCueConfig()`

</details>

## 🔗 Veja também

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
