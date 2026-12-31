[Início](Home)  ›  [Scripts](Scripts)

# 🎲 Random Repeat Cue

Inicie e pare a cue de destino em intervalos aleatórios.

`QLab 4` `QLab 5` · `v1.0.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Cue de reprodução numerada |
| ▶️ Acionamento | [Random Repeat Cue](Recalls) |
| ⚙️ Run in separate process | true |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Defina `TARGET_CUE_NUMBER` e escolha um `LOOP_COUNT` pequeno.
2. Defina os intervalos mínimos e máximos de reprodução e parada em milissegundos. Teste com o volume baixo.

> ⚠️ O script inicia e interrompe o alvo. Evite cues compartilhadas com a sequência ao vivo.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Random Repeat Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Random%20Repeat%20Cue.applescript) | Herdado | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/SFX%20Variations/Random%20Repeat%20Cue.applescript) | 1.0.1 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/SFX%20Variations/Random%20Repeat%20Cue.applescript) | 1.0.1 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `SFX Variations/Random Repeat Cue.scpt`

</details>

## 🔗 Veja também

[Loop Cue](Loop-Cue) · [Shuffles child cues inside a Group](Shuffles-child-cues-inside-a-Group)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
