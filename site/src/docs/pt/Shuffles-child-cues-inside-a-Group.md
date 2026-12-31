[Início](Home)  ›  [Scripts](Scripts)

# 🎲 Shuffles child cues inside a Group

Embaralhe as cues de um grupo e configure a reprodução em sequência automática.

`QLab 4` `QLab 5` · `v1.3.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Cue Group numerada |
| ▶️ Acionamento | [Shuffles child cues inside a Group](Recalls) |
| ⚙️ Run in separate process | true |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Duplique um grupo, atribua seu número a `GROUP_CUE_NUMBER` e desative `AUTO_START_GROUP` para conferir o resultado.
2. Execute o script. Confira a ordem das cues filhas, o tempo de auto-follow e `OVERLAP_SECONDS`.

> ⚠️ A ordem da sequência muda. Confira as transições antes de ativar a reprodução automática.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Shuffles child cues inside a Group](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Shuffles%20child%20cues%20inside%20a%20Group.applescript) | Herdado | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/SFX%20Variations/Shuffles%20child%20cues%20inside%20a%20Group.applescript) | 1.3.1 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/SFX%20Variations/Shuffles%20child%20cues%20inside%20a%20Group.applescript) | 1.3.1 | true | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `SFX Variations/Shuffles child cues inside a Group.scpt`

</details>

## 🔗 Veja também

[Loop Cue](Loop-Cue) · [Random Repeat Cue](Random-Repeat-Cue)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
