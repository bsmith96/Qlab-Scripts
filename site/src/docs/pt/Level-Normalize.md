[Início](Home)  ›  [Scripts](Scripts)

# 🎬 Level Normalize

Meça a sonoridade e ajuste as cues a uma referência em LUFS.

`QLab 4.7+` `QLab 5` · `v2024.8.0` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Cues de áudio com mídia mensurável |
| ▶️ Acionamento | [Level normalization](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## Arquivos de análise

A cue mantém o arquivo original como alvo. Se o áudio exigir decodificação, ative `AUTO_CONVERT_AUDIO` para manter um WAV na pasta de áudio do projeto para análise. O ganho calculado é aplicado à cue original. Em Notes, a medição segue o formato `LUFS:: -20,0 / Adjust:: -4,0`. O separador decimal depende dos ajustes regionais do Mac.

## 🚀 Início rápido

1. Escolha uma referência em `REFERENCE_LEVEL` e selecione uma cue com loudness conhecido.
2. Inspecione o LUFS e ajuste em Notas e, em seguida, verifique o nível master antes da reprodução.

> ⚠️ O script chama `/usr/local/bin/r128x-cli`. O Manager copia a ferramenta para a biblioteca. Confira separadamente se está disponível nesse caminho. Preserve o conteúdo de Notes antes de medir.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Level normalization](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Level%20normalization.applescript) | Somente em Edit Mode | `LEVEL_MATRIX_LIST={{1, 0}, {2, 0}}` |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `REFERENCE_LEVEL` | `-24` | Alvo de Loudness em LUFS |
| `LEVEL_MATRIX_LIST` | `{{0, 0}}` | Posições da matriz. {{0, 0}} indica o master |
| `AUTO_CONVERT_AUDIO` | `true` | Permissão de conversão de mídia não suportada |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4.7+](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Level%20Normalize/Level%20Normalize.applescript) | 2024.8.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+, Set Level.scpt, r128x-cli, MediaTools.py, Python 3 |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Level%20Normalize/Level%20Normalize.applescript) | 2024.8.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+, r128x-cli, FFmpeg (video), MediaTools.py, Python 3 |

Créditos · Mic pool + Refatorado por Antonio

Arquivo instalado · `Cue/Inspector/Audio Level/Level Normalize/Level Normalize.scpt`

Inicializadores · `initAudioConfig()`, `initLevelConfig()`

</details>

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
