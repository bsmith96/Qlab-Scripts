[Início](Home)  ›  [Scripts](Scripts)

# 🎬 QLab Time & Loops Multi Toggle

Ajuste tempos, repetições, velocidade de reprodução e afinação das cues selecionadas.

`QLab 4` `QLab 5` · `v1.4.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Cues com ajustes de tempo |
| ▶️ Acionamento | [QLab Time & Loops Multi Toggle](Recalls) |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Selecione duas cues de áudio curtas. Escolha uma propriedade de tempo ou repetição.
2. Confira a aba Time & Loops das duas cues antes de testar a reprodução.

> ⚠️ Confira separadamente loops infinitos, velocidade e preservação da afinação. Tenha uma ação de parada pronta.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [QLab Time & Loops Multi Toggle](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript) | Herdado | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `RELATIVE_MODE` | `false` | Aplicar uma alteração em relação aos valores existentes |
| `CUE_PROPERTY` | `"armed"` | Propriedade a alterar (Arm, Flag ou Auto-load) |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript) | 1.4.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/QLab%20Time%20%26%20Loops%20Multi%20Toggle.applescript) | 1.4.1 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `Cue/Inspector/Time & Loops/QLab Time & Loops Multi Toggle.scpt`

Inicializadores · `initLevelConfig()`, `initToggleConfig()`

</details>

## 🔗 Veja também

[SPLIT selected Audio Cue at waveform cursor](SPLIT-selected-Audio-Cue-at-waveform-cursor) · [Trim Audio Silence](Trim-Audio-Silence) · [U- load nest of cues to waveform CURSOR](U-load-nest-of-cues-to-waveform-CURSOR)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
