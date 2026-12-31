[Início](Home)  ›  [Scripts](Scripts)

# 👁️ Undo Go

Interrompa a sequência do último GO e cancele os tempos de espera iniciais ativos.

`QLab 4` `QLab 5` · `v5.10.2` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Sequência do último GO e esperas iniciais |
| ▶️ Acionamento | [Undo Go](Recalls) |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Teste uma sequência contendo uma pré-espera em uma saída isolada.
2. Execute **Undo Go** e confira as cues ativas, as esperas pendentes e a seleção.

> ⚠️ Stop e Panic podem interromper cues em execução. Ações já enviadas a sistemas externos não podem ser desfeitas.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Undo Go](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Undo%20Go.applescript) | Herdado | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/View/Undo%20Go.applescript) | 5.10.2 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Undo%20Go.applescript) | 5.10.2 | false | Automação (QLab) | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `View/Undo Go.scpt`

</details>

## 🔗 Veja também

[Jump to End](Jump-to-End) · [Navigate Cues](Navigate-Cues) · [Show Mode](Show-Mode) · [Switch List Cue](Switch-List-Cue)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
