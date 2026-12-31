[Início](Home)  ›  [Scripts](Scripts)

# 🎬 Trim Audio Silence

Detecte e corte o silêncio nas cues de áudio e vídeo selecionadas.

`QLab 4` `QLab 5` · `v1.10.0` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Cues de áudio |
| ▶️ Acionamento | [Trim Audio Silence](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process (Recall) | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## Antes da análise

Verifique a contagem de áudio e vídeo cues selecionadas na confirmação. Os níveis de monitoramento mais baixos antes de prosseguir. Cancelar deixa a seleção não processada.

## 🚀 Início rápido

1. Selecione uma gravação com uma pausa limpa. Comece com o limiar adaptativo.
2. Compare os limites da forma de onda. Ajuste o preenchimento inicial e final separadamente se as consoantes forem perdidas.

> ⚠️ O QLab 4 usa cues de análise do workspace. O QLab 5 usa FFmpeg. Confira finais de baixo volume e silêncios intencionais.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Trim Audio Silence](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Trim%20Audio%20Silence.applescript) | Somente em Edit Mode | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `AUTO_THRESHOLD` | `true` | Estimar os limites do silêncio automaticamente |
| `TRIM_START_ENABLED` | `true` | Cortar o silêncio no início |
| `TRIM_END_ENABLED` | `true` | Cortar o silêncio no fim |
| `START_PAD_MS` | `1` | Manter estes milissegundos antes do áudio detectado |
| `END_PAD_MS` | `50` | Manter estes milissegundos após o áudio detectado |
| `START_THRESHOLD_DB` | `-40` | Nível de detecção manual de início em dB |
| `END_THRESHOLD_DB` | `-45` | Nível manual de detecção final em dB |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/Trim%20Audio%20Silence.applescript) | 1.10.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+, Workspace cues DETECT and RMS, ffmpeg (video) |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/Trim%20Audio%20Silence.applescript) | 1.10.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+, FFmpeg |

Créditos · Mic Pool (adaptado por Antonio Nunes)

Arquivo instalado · `Cue/Inspector/Time & Loops/Trim Audio Silence.scpt`

</details>

## 🔗 Veja também

[QLab Time & Loops Multi Toggle](QLab-Time-Loops-Multi-Toggle) · [SPLIT selected Audio Cue at waveform cursor](SPLIT-selected-Audio-Cue-at-waveform-cursor) · [U- load nest of cues to waveform CURSOR](U-load-nest-of-cues-to-waveform-CURSOR)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
