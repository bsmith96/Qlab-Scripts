[Início](Home)  ›  [Scripts](Scripts)

# 🎬 SPLIT selected Audio Cue at waveform cursor

Divida a cue de áudio selecionada na posição do cursor da forma de onda.

`QLab 4` `QLab 5` · `v1.1.0` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Uma cue de áudio |
| ▶️ Acionamento | [SPLIT selected Audio Cue at waveform cursor](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | true |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## Limites do segmento

Selecione uma cue Audio e posicione o cursor entre o início e o fim da reprodução, sem tocar nos limites. Mantenha o QLab em primeiro plano. A ação usa Copy e Paste, verifica a nova cue e preserva os limites originais nos dois segmentos. A cue original termina onde começa a cópia. Confira os dois marcadores antes de reproduzir.

## 🚀 Início rápido

1. Coloque o cursor de forma de onda dentro da região de áudio.
2. Execute a divisão e inspecione ambas as partes na junção.

> ⚠️ Confira tempos, fades e alvos posteriores após a divisão. Faça o primeiro teste em uma cópia.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [SPLIT selected Audio Cue at waveform cursor](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript) | Somente em Edit Mode | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Time%20%26%20Loops/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript) | 1.1.0 | true | Automação (QLab), Automação (Eventos do Sistema), Acessibilidade | Applescript Utilities.scpt 1.16.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Time%20%26%20Loops/SPLIT%20selected%20Audio%20Cue%20at%20waveform%20cursor.applescript) | 1.1.0 | true | Automação (QLab), Automação (Eventos do Sistema), Acessibilidade | Applescript Utilities.scpt 1.16.0+ |

Créditos · Desconhecido

Arquivo instalado · `Cue/Inspector/Time & Loops/SPLIT selected Audio Cue at waveform cursor.scpt`

</details>

## 🔗 Veja também

[QLab Time & Loops Multi Toggle](QLab-Time-Loops-Multi-Toggle) · [Trim Audio Silence](Trim-Audio-Silence) · [U- load nest of cues to waveform CURSOR](U-load-nest-of-cues-to-waveform-CURSOR)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
