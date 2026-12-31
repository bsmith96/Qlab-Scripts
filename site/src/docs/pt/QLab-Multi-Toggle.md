[Início](Home)  ›  [Scripts](Scripts)

# 🎬 QLab Multi Toggle

Alterne o estado de várias cues, incluindo ativação, sinalização e carregamento automático.

`QLab 4` `QLab 5` · `v2024.11.0` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Cues selecionadas ou encontradas |
| ▶️ Acionamento | [3 predefinições](Recalls) |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## Procurar por número

Com o `MULTITOGGLE_POPUP` ativado, insira o `021,022,Teste3,Q93,AMB_399` para corresponder aos números exatos do cue, incluindo os zeros principais. Um único número tem prioridade sobre um nome. Um único valor incomparável usa a pesquisa de nomes configurada. A opção somente para seleção limita ambas as pesquisas.

## 🚀 Início rápido

1. Selecione duas cues de teste. Escolha Toggle Arm, Toggle Flag ou Toggle Autoload.
2. Compare os estados no Inspector. Confira o alcance da busca antes de alterar uma lista inteira.

> ⚠️ Defina `MULTITOGGLE_SCOPE_SELECTED_ONLY` para restringir a busca. Confira as diferenças de estado antes de armar ou desarmar as cues.


<details>
<summary><strong>🔗 Configurações do Recall · 3</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Toggle Arm](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Toggle%20Arm.applescript) | Herdado | `CUE_PROPERTY="armed", RELATIVE_MODE=false` |
| [Toggle Autoload](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Toggle%20Autoload.applescript) | Herdado | `CUE_PROPERTY="autoload", RELATIVE_MODE=false` |
| [Toggle Flag](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Toggle%20Flag.applescript) | Herdado | `CUE_PROPERTY="flagged", RELATIVE_MODE=false` |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `RELATIVE_MODE` | `false` | Aplicar uma alteração em relação aos valores existentes |
| `CUE_PROPERTY` | `"armed"` | Propriedade a alterar (Arm, Flag ou Auto-load) |
| `MULTITOGGLE_POPUP` | `false` | Pedir um texto de pesquisa |
| `MULTITOGGLE_EXACT_MATCH` | `false` | Requer uma correspondência completa em vez de uma sub- sequência |
| `MULTITOGGLE_SCOPE_SELECTED_ONLY` | `true` | Restringir alterações às cues selecionadas |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Inspector/Basics/QLab%20Multi%20Toggle.applescript) | 2024.11.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+ |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Inspector/Basics/QLab%20Multi%20Toggle.applescript) | 2024.11.0 | false | Automação (QLab) | Applescript Utilities.scpt 1.16.0+ |

Créditos · Antonio Nunes

Arquivo instalado · `Cue/Inspector/Basics/QLab Multi Toggle.scpt`

Inicializadores · `initLevelConfig()`, `initToggleConfig()`

</details>

## 🔗 Veja também

[Re-Target Files](Re-Target-Files) · [Reveal target audio file in finder](Reveal-target-audio-file-in-finder) · [Set Color](Set-Color) · [Skip Disarmed Cues](Skip-Disarmed-Cues)

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
