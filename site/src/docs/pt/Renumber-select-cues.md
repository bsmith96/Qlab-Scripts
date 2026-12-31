[Início](Home)  ›  [Scripts](Scripts)

# 🛠️ Renumber select cues

Renumere as cues selecionadas com zeros à esquerda, prefixos e sufixos configuráveis.

`QLab 4` `QLab 5` · `v4.5.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Seleção ordenada |
| ▶️ Acionamento | [Renumber Select Cues](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Selecione cues na sequência pretendida. Escolha um incremento, prefixo e sufixo.
2. Inspecione o primeiro e último números e verifique se há colisões.

> ⚠️ Atualize comandos OSC externos e scripts que usem números fixos de cues.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Renumber Select Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Renumber%20Select%20Cues.applescript) | Somente em Edit Mode | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `APPLY_TO` | `"q number"` | Campo da cue a modificar |
| `DEFAULT_INCREMENT` | `1` | Distância entre números sucessivos |
| `PREFIX_POPUP` | `true` | Solicitar o prefixo |
| `SUFFIX_POPUP` | `false` | Solicitar o sufixo |
| `INCREMENT_POPUP` | `false` | Pedir o intervalo de numeração |
| `USE_GROUP_SUFFIX` | `true` | Aplicar as regras do sufixo do grupo |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Renumber%20select%20cues.applescript) | 4.5.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Renumber%20select%20cues.applescript) | 4.5.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `Tools/Renumber select cues.scpt`

Inicializadores · `initNamingConfig()`, `initRenumberConfig()`

</details>

## 🔗 Veja também

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Create Line Check Cues](Create-Line-Check-Cues) · [Move to Cut List](Move-to-Cut-List) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
