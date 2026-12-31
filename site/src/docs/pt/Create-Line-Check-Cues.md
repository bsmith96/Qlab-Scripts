[Início](Home)  ›  [Scripts](Scripts)

# 🛠️ Create Line Check Cues

Crie um grupo de teste de saídas de áudio na lista de destino.

`QLab 4` `QLab 5` · `v4.3.3` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Saídas de áudio e lista de destino |
| ▶️ Acionamento | [Create Line Check Cues](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process (Recall) | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Verifique o patch, arquivo de teste e contagem de saída pretendida com amplificadores silenciados.
2. Construa o grupo e inspecione o roteamento do canal antes de testar uma saída de cada vez.

> ⚠️ Confira o nível de teste e a ação de parada antes de liberar o áudio. Verifique se o patch corresponde às conexões do local.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Create Line Check Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Create%20Line%20Check%20Cues.applescript) | Somente em Edit Mode | `FADE_DURATION=1, FOLLOW_WAIT=2` |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `TARGET_LIST_NAME` | `""` | Vazio mantém a lista atual. |
| `FADE_DURATION` | `6` | Duração do Fade em segundos |
| `LINE_CHECK_POPUP` | `true` | Mostrar as opções de verificação de linha |
| `SOUNDCHECK_MODE` | `"audio"` | Modo de teste das saídas |
| `FOLLOW_WAIT` | `1` | Atraso em segundos. O texto vazio solicita operação manual |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Tools/Create%20Line%20Check%20Cues.applescript) | 4.3.3 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Tools/Create%20Line%20Check%20Cues.applescript) | 4.3.3 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes / Baseado em Ben Smith & Rich Walsh

Arquivo instalado · `Tools/Create Line Check Cues.scpt`

Inicializadores · `initCueConfig()`, `initFadeConfig()`, `initLineCheckConfig()`

</details>

## 🔗 Veja também

[Add Section Heading](Add-Section-Heading) · [Clean or Reset Cue Name](Clean-or-Reset-Cue-Name) · [Move to Cut List](Move-to-Cut-List) · [Renumber select cues](Renumber-select-cues) · [SET COLOR BY TYPE](SET-COLOR-BY-TYPE) · [Sanitize Q Name](Sanitize-Q-Name) · [Show Selection](Show-Selection) · [Speaker Polarity Check](Speaker-Polarity-Check)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
