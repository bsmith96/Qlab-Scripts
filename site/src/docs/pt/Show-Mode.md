[Início](Home)  ›  [Scripts](Scripts)

# 👁️ Show Mode

## Verificação antes do espetáculo no QLab 5

Return confirma Enter Show Mode. Escape cancela. Ao sair, o script pula a verificação e envia a configuração do playhead em segundo plano.

Antes de entrar em Show Mode, confira quantas cues estão com erro ou desarmadas. Compare os níveis atuais e salvos dos patches, confira os mutes e verifique se o roteamento de saída corresponde à cue Memo Output channel count. Confirme o áudio na mesa de som. Para pular essa verificação, defina `SHOW_MODE_CHECK` como false.

Requer Utilities 1.18.0 ou posterior, ShowControl.py, Python 3 e acesso OSC local pela porta TCP 53000.

Alterna o workspace ativo entre Show Mode e Edit Mode.

`QLab 5` · `v1.2.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Workspace em primeiro plano no QLab 5 |
| ▶️ Acionamento | [Show Mode](Recalls) |
| ⚙️ Run in separate process | true |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Pare a reprodução do ensaio e confirme que o workspace desejado está em primeiro plano.
2. Execute o Recall para alternar os modos. Execute-o novamente para retornar à edição.

> ⚠️ A troca de modo ignora a política de execução habitual para permitir o retorno ao Edit Mode.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Show Mode](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Show%20Mode.applescript) | Herdado | Por omissão da biblioteca ou script |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/View/Show%20Mode.applescript) | 1.2.1 | true | Automação (QLab), controle local do OSC | Applescript Utilities.scpt 1.18.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `View/Show Mode.scpt`

</details>

## 🔗 Veja também

[Jump to End](Jump-to-End) · [Navigate Cues](Navigate-Cues) · [Switch List Cue](Switch-List-Cue) · [Undo Go](Undo-Go)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
