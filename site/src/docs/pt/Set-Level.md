[Início](Home)  ›  [Scripts](Scripts)

# 🎬 Set Level

## Main Volume em QLab 5

Execute o Recall Main Volume com `LEVEL_SCOPE` definido como `"main"`. Use `set PATCH_NAME to "OUT 1-2"` para selecionar a saída pelo nome. Deixe o nome vazio para escolher entre várias saídas. Nomes ambíguos ou inexistentes interrompem a operação. O controle afeta o volume geral do patch. O visor arredonda o valor para uma casa decimal. Return confirma Apply e Escape cancela. A alteração padrão é de −1 dB. Use `!-6` para definir o nível absoluto em −6 dB. A mudança afeta todas as cues encaminhadas ao patch. Confira os níveis atuais e salvos antes de entrar no Show Mode.

Requer Utilities 1.18.0 ou posterior, ShowControl.py, Python 3 e acesso OSC local pela porta TCP 53000.

Defina níveis absolutos ou relativos para as cues selecionadas e os canais da matriz.

`QLab 4` `QLab 5` · `v1.7.0` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Matriz de áudio das cues selecionadas |
| ▶️ Acionamento | [9 predefinições](Recalls) |
| ⚙️ Run in separate process (Recall) | false para incrementos e decrementos fixos. Apenas **Set level delta** e **Set level +0 Absolute** usam true. |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

[Locate master and input controls](Audio-Matrix)

## Alvos diretos e entrada de valores

A janela mostra o modo atual. Digite `!-10` para definir o nível em −10 dB ou `@-10` para reduzir o nível em 10 dB. Um número sem prefixo mantém o modo configurado. Uma cue Start pode controlar diretamente seu alvo Audio, Video, Mic ou Fade. Alvos compartilhados são processados apenas uma vez. Grupos e vínculos adicionais são ignorados.

## 🚀 Início rápido

1. Selecione uma cue com nível geral conhecido. Execute **Set level -2.5**.
2. Confira se o nível geral passou de −10 dB para −12,5 dB. Use **Set level delta** para informar o valor em uma caixa de diálogo.

> ⚠️ Um valor absoluto substitui o nível no cruzamento selecionado da matriz. Teste com as saídas silenciadas antes de aumentar o ganho.

Veja [Matriz de áudio](Audio-Matrix) para coordenadas e alterações absolutas vs relativas.

<details>
<summary><strong>🔗 Configurações do Recall · 9</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Set level +0 Absolute](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B0%20Absolute.applescript) | Herdado | `LEVEL_DB=0, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=false` |
| [Set level +1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B1.applescript) | Herdado | `LEVEL_DB=1, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level +10](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B10.applescript) | Herdado | `LEVEL_DB=10, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level +2.5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20%2B2.5.applescript) | Herdado | `LEVEL_DB=2.5, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level -1](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-1.applescript) | Herdado | `LEVEL_DB=-1, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level -10](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-10.applescript) | Herdado | `LEVEL_DB=-10, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level -120](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-120.applescript) | Herdado | `LEVEL_DB=-120, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=false` |
| [Set level -2.5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20-2.5.applescript) | Herdado | `LEVEL_DB=-2.5, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true` |
| [Set level delta](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Set%20level%20delta.applescript) | Herdado | `LEVEL_DB=0, LEVEL_MATRIX_LIST={{0, 0}}, RELATIVE_MODE=true, LEVEL_POPUP=true` |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `LEVEL_MATRIX_LIST` | `{{0, 0}}` | Posições da matriz. {{0, 0}} indica o master |
| `LEVEL_DB` | `0` | Valor em dB ou variação relativa nas células selecionadas |
| `RELATIVE_MODE` | `false` | Aplicar uma alteração em relação aos valores existentes |
| `LEVEL_POPUP` | `false` | Pedir um nível quando suportado |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Audio%20Level/Set%20Level.applescript) | 1.4.0 | true | Automação (QLab) | Applescript Utilities.scpt 1.16.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Audio%20Level/Set%20Level.applescript) | 1.7.0 | true | Automação (QLab) | Applescript Utilities.scpt 1.16.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `Cue/Inspector/Audio Level/Set Level.scpt`

Inicializadores · `initLevelConfig()`

</details>

## 🔗 Veja também

[Media Convert](Media-Convert) · [Route cues to template](Route-cues-to-template)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
