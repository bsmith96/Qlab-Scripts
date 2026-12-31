[Início](Home)  ›  [Scripts](Scripts)

# 🎬 Re-Target Files

Substitua ou reconecte arquivos de mídia, inclusive por seleção indireta.

`QLab 4` `QLab 5` · `v2.1.0` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Arquivos de áudio ou vídeo |
| ▶️ Acionamento | [Re-Target Files](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## Arquivos de substituição

O REPLACE copia a mídia escolhida para a pasta de áudio ou vídeo do projeto salvo antes de relinkar. O conteúdo idêntico no destino é reutilizado. Conteúdo diferente recebe um nome de arquivo numerado, como o `Voice (2).wav`. O RELINK busca arquivos existentes.

## 🚀 Início rápido

1. Trabalhe em uma duplicata salva. Identifique uma pasta de substituição com nomes de arquivos distintos.
2. Execute o Recall, escolha o local de substituição e inspecione cada novo caminho no Inspector.

> ⚠️ Procure nomes duplicados nas subpastas. REPLACE usa um arquivo de substituição. RELINK pesquisa uma pasta. ALL_INSTANCES inclui mídias com o mesmo tipo e caminho completo. Teste o resultado antes de salvar.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Re-Target Files](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Re-Target%20Files.applescript) | Somente em Edit Mode | RETARGET_MODE = ASK, RETARGET_SCOPE = SELECTED |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/Re-Target%20Files.applescript) | 2.1.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3 |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/Re-Target%20Files.applescript) | 2.1.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3 |

Créditos · Antonio Nunes

Arquivo instalado · `Cue/Inspector/Basics/Re-Target Files.scpt`

</details>

## 🔗 Veja também

[QLab Multi Toggle](QLab-Multi-Toggle) · [Reveal target audio file in finder](Reveal-target-audio-file-in-finder) · [Set Color](Set-Color) · [Skip Disarmed Cues](Skip-Disarmed-Cues)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
