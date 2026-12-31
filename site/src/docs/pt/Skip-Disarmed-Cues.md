[Início](Home)  ›  [Scripts](Scripts)

# 🎬 Skip Disarmed Cues

Envie GO e avance pulando as cues desarmadas.

`QLab 4` `QLab 5` · `v1.5` `v1.6` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Posição de reprodução |
| ▶️ Acionamento | [Skip Disarmed Cues](Recalls) |
| ⚙️ Run in separate process | true |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Em uma lista isolada, coloque uma cue desarmada após um Memo inofensivo e posicione o cursor de reprodução no Memo.
2. Execute o Recall uma vez e confira a nova posição do cursor.

> ⚠️ O script envia GO. O cursor de reprodução pode estar em outra posição que a seleção. Evite atribuir ao mesmo atalho outra ação que envie GO.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Skip Disarmed Cues](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Skip%20Disarmed%20Cues.applescript) | Herdado | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Skip%20Disarmed%20Cues.applescript) | 1.5 | true | Automação (QLab) | Applescript Utilities.scpt 1.9.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Skip%20Disarmed%20Cues.applescript) | 1.6 | true | Automação (QLab) | Applescript Utilities.scpt 1.9.0+ |

Créditos · Mic Pool / Refactorado por Antonio Nunes

Arquivo instalado · `Cue/Inspector/Basics/Skip Disarmed Cues.scpt`

</details>

## 🔗 Veja também

[QLab Multi Toggle](QLab-Multi-Toggle) · [Re-Target Files](Re-Target-Files) · [Reveal target audio file in finder](Reveal-target-audio-file-in-finder) · [Set Color](Set-Color)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
