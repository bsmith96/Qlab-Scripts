[Início](Home)  ›  [Scripts](Scripts)

# 📁 Bundle & organize

Copie ou mova os arquivos de mídia do workspace para pastas organizadas.

`QLab 4` `QLab 5` · `v1.2.0` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Mídia do workspace |
| ▶️ Acionamento | [Bundle & organize](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | true |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## Conflitos de nomes de arquivos

A ferramenta compara o conteúdo dos arquivos com nomes correspondentes. Ele reutiliza arquivos idênticos e adiciona um sufixo numerado para arquivos diferentes. Para mídia movida dentro do projeto, ele atualiza os alvos da cue e verifica a cópia antes de enviar o original perdido para o Lixo.

## 🚀 Início rápido

1. Salve uma cópia do workspace e trabalhe com cópias dos arquivos de mídia. Confira as pastas de destino.
2. Escolha a cópia para o primeiro passe. Reabre o duplicado e inspecione os caminhos de áudio, vídeo e MIDI.

> ⚠️ Mover arquivos pode interromper o funcionamento de outros workspaces que usam a mesma mídia.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Bundle & organize](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Bundle%20%26%20organize.applescript) | Somente em Edit Mode | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Files/Bundle%20%26%20organize.applescript) | 1.2.0 | true | Automação (QLab), Acesso de leitura/escrita aos arquivos do projeto | Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3 |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Files/Bundle%20%26%20organize.applescript) | 1.2.0 | true | Automação (QLab), Acesso de leitura/escrita aos arquivos do projeto | Applescript Utilities.scpt 1.16.0+, MediaTools.py, Python 3 |

Créditos · Antonio Nunes

Arquivo instalado · `Files/Bundle & organize.scpt`

</details>

## 🔗 Veja também

[Import and export csv](Import-and-export-csv) · [Label files in use](Label-files-in-use) · [Save New Version](Save-New-Version)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)

## Pacote opcional Manager

A ação V4 e V5 instalada é 1.2.0. O diretório [Bundle Manager](Optional-Tools) separado contém um candidato QLab 5 (2.1) com verificação de cópia e manipulação de colisão. O Recall normal ainda chama 1.2.0.
