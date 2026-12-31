[Início](Home)  ›  [Scripts](Scripts)

# 📁 Import and export csv

Transfira dados de cues entre o QLab e arquivos de texto delimitado.

`QLab 4` `QLab 5` · `v2.1.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Workspace e texto delimitado |
| ▶️ Acionamento | [Import and export csv](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Exportar um pequeno workspace e manter seus cabeçalhos como o modelo de importação.
2. Alterar um campo de texto, importar para uma duplicata e comparar números e nomes das cues.

> ⚠️ Ao editar em planilhas, preserve os zeros à esquerda e os delimitadores.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Import and export csv](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Import%20and%20export%20csv.applescript) | Somente em Edit Mode | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Files/Import%20and%20export%20csv.applescript) | 2.1.1 | false | Automação (QLab), Automação (Eventos do Sistema), Acesso de leitura/escrita aos arquivos do projeto | Applescript Utilities.scpt 1.11.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Files/Import%20and%20export%20csv.applescript) | 2.1.1 | false | Automação (QLab), Automação (Eventos do Sistema), Acesso de leitura/escrita aos arquivos do projeto | Applescript Utilities.scpt 1.11.0+ |

Créditos · Antonio Nunes, ChatGPT

Arquivo instalado · `Files/Import and export csv.scpt`

</details>

## 🔗 Veja também

[Bundle & organize](Bundle-organize) · [Label files in use](Label-files-in-use) · [Save New Version](Save-New-Version)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
