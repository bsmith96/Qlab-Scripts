[Início](Home)  ›  [Scripts](Scripts)

# 🎬 Add Cue

Crie uma cue com o tipo, o alvo e a lista configurados.

`QLab 4.7+ · v5.0.0` `QLab 5 · v5.0.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Uma ou mais cues |
| ▶️ Acionamento | [27 predefinições](Recalls) · Somente em Edit Mode |
| ⚙️ Run in separate process (Recall) | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

### Curvas de Fade no QLab 5

Add Cue cria um Fade para cada alvo selecionado. Em **Add Cue - Fade**, **Fade In** ou **Fade Out**, insira as opções abaixo antes da chamada a Utilities. Em Recalls antigos, declare as variáveis uma única vez junto às demais variáveis globais.

```applescript
global FADE_CURVE, FADE_DOMAIN, FADE_INTENSITY
set FADE_CURVE to "Custom Curve"
set FADE_DOMAIN to "Slider"
```

| Parâmetro | Efeito |
| --- | --- |
| `FADE_CURVE` | Escolha `S-Curve`, `Custom Curve`, `Parametric Curve` ou `Linear Curve`. Em branco ou `normal` deixa o novo Fade em seus padrões workspace. |
| `FADE_DOMAIN` | Escolha `Slider`, `Decibel` ou `Linear` para os níveis de áudio. Deixe em branco para manter o padrão. |
| `FADE_INTENSITY` | Apenas para o `Parametric Curve`, use um número como o `1.5`. Omita-o para manter o padrão. |

**Custom Curve** seleciona a curva nativa na aba Curve do Inspector. Edite os pontos ali. Add Cue preserva a área de transferência e ignora as pastas de presets e as reservas. Os grupos existentes podem permanecer no workspace.

Use Utilities 1.12.0 ou posterior com os Recalls atuais. Mantenha o QLab 5 em primeiro plano e habilite Accessibility para automatizar o Inspector. Se houver erro após a criação, confira o Fade existente antes de tentar novamente. O QLab 4 cria um Fade padrão e ignora as três opções exclusivas do Inspector do QLab 5.

## Configuração do destino e do Fade

**Add Cue - Fade** herda do modelo de Fade do workspace os valores que você não especificar. Deixe a duração ou o nível em branco para manter o valor do modelo. Na janela avançada, selecione **Workspace default** para o modo ou a ação de parada. Sem valor de nível, a matriz permanece intacta. Digitar zero grava 0 dB. Apenas `FADE_MODE` determina como o Fade interpreta esse valor durante a reprodução.

**Fade In** usa 0 dB. **Fade Out** usa −120 dB e Stop. Ambos sugerem seis segundos. Apague o valor da duração para usar o padrão do workspace.

Deixe `TARGET_LIST_NAME` vazio para usar a lista original. Se informar um nome, ele deve identificar uma única lista. Quando a criação de listas estiver desativada, a ausência do destino cancela a ação com um aviso. `ADD_CUE_POPUP` solicita o destino e `SHOW_NOTIFICATIONS` controla as notificações de conclusão. No QLab 5, o padrão de `SKIP_IF_DISARMED` é false.

`FADE_POPUP` aceita `"off"` para não perguntar, `"simple"` para solicitar a duração ou `"advanced"` para ajustar duração, modo, parada, nível e matriz. O QLab 5 também oferece curva, domínio e intensidade paramétrica. true equivale a simple e false a off. Níveis negativos geram FadeOut. Zero ou valores positivos geram FadeIn. A ação de parada acrescenta “and Stop”. Por exemplo, com −120 dB e parada ativada, `Q001 - AÇÃO - *Deixa*` passa a `Q001 - FadeOut and Stop - AÇÃO - *Deixa*`.

## 🚀 Início rápido

1. Selecione uma cue de áudio em Edit Mode.
2. Execute **Add Cue - Fade Out**. Confira o alvo do novo Fade, a duração de seis segundos, o volume geral de −120 dB e a opção de parar o alvo ao final.

> ⚠️ Para criar grupos, selecione cues do mesmo nível. O QLab 5 verifica se elas têm o mesmo grupo pai. Deixe o destino vazio para manter a lista atual.

## 🎚 Fade Out

![Aba Basics com o Fade 1.6 de seis segundos apontando para Rain 1.5](/Imagens/Screenshots/fade.svg)

*Exemplo configurado manualmente no Inspector. O × vermelho ao lado de Rain indica que falta o arquivo de áudio. Vincule um arquivo válido antes de reproduzir.*

```mermaid
flowchart LR
 A["Audio · Opening music"] --> B["Add Cue - Fade Out"]
 B --> C["Fade · 6 seconds to −120 dB"]
 C -. "targets" .-> A
```

A maioria dos presets cria uma cue para cada item selecionado. Group reúne toda a seleção em um único grupo. Com o direcionamento direto desativado, Add Cue procura primeiro o alvo da cue selecionada e depois usa a própria cue. Para usar sempre a seleção, ative `USE_DIRECT_SELECTION_TARGET`.

<details>
<summary><strong>🧪 Faça um Fade Out de dez segundos</strong></summary>

Em uma cópia do **Add Cue - Fade Out**, altere a linha de duração existente antes da chamada da biblioteca.

```applescript
set FADE_DURATION to 10
```

Mantenha o nível absoluto e pare a configuração. Verifique a duração no Fade Inspector resultante. Veja [predefinições personalizadas](Customizing-Recalls).

</details>

<details>
<summary><strong>🔗 Configurações do Recall · 27</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Add Cue](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue.applescript) | Somente em Edit Mode | Escolher o tipo de forma interativa |
| [Add Cue - Arm](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Arm.applescript) | Somente em Edit Mode | `CUE_TYPE="arm"` |
| [Add Cue - Audio](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Audio.applescript) | Somente em Edit Mode | `CUE_TYPE="audio"` |
| [Add Cue - Camera](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Camera.applescript) | Somente em Edit Mode | `CUE_TYPE="camera"` |
| [Add Cue - Devamp](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Devamp.applescript) | Somente em Edit Mode | `CUE_TYPE="devamp"` |
| [Add Cue - Disarm](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Disarm.applescript) | Somente em Edit Mode | `CUE_TYPE="disarm"` |
| [Add Cue - Fade In](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade%20In.applescript) | Somente em Edit Mode | `CUE_TYPE="fade", LEVEL_DB=0, LEVEL_MATRIX_LIST={{0,0}}, FADE_DURATION=6` |
| [Add Cue - Fade Out](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade%20Out.applescript) | Somente em Edit Mode | `CUE_TYPE="fade", LEVEL_DB=-120, LEVEL_MATRIX_LIST={{0,0}}, FADE_DURATION=6, FADE_STOP_TARGET=true` |
| [Add Cue - Fade](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Fade.applescript) | Somente em Edit Mode | `CUE_TYPE="fade"` |
| [Add Cue - GoTo](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20GoTo.applescript) | Somente em Edit Mode | `CUE_TYPE="goto"` |
| [Add Cue - Group](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Group.applescript) | Somente em Edit Mode | `CUE_TYPE="group", GROUP_POPUP=true` |
| [Add Cue - Light](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Light.applescript) | Somente em Edit Mode | `CUE_TYPE="light"` |
| [Add Cue - Load](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Load.applescript) | Somente em Edit Mode | `CUE_TYPE="load"` |
| [Add Cue - Memo](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Memo.applescript) | Somente em Edit Mode | `CUE_TYPE="memo"` |
| [Add Cue - Mic](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Mic.applescript) | Somente em Edit Mode | `CUE_TYPE="mic"` |
| [Add Cue - MIDI File](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20MIDI%20File.applescript) | Somente em Edit Mode | `CUE_TYPE="MIDI File"` |
| [Add Cue - MIDI](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20MIDI.applescript) | Somente em Edit Mode | `CUE_TYPE="MIDI"` |
| [Add Cue - Network](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Network.applescript) | Somente em Edit Mode | `CUE_TYPE="network"` |
| [Add Cue - Pause](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Pause.applescript) | Somente em Edit Mode | `CUE_TYPE="pause"` |
| [Add Cue - Reset](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Reset.applescript) | Somente em Edit Mode | `CUE_TYPE="reset"` |
| [Add Cue - Start](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Start.applescript) | Somente em Edit Mode | `CUE_TYPE="start"` |
| [Add Cue - Stop](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Stop.applescript) | Somente em Edit Mode | `CUE_TYPE="stop"` |
| [Add Cue - Target](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Target.applescript) | Somente em Edit Mode | `CUE_TYPE="target"` |
| [Add Cue - Text](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Text.applescript) | Somente em Edit Mode | `CUE_TYPE="text"` |
| [Add Cue - Timecode](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Timecode.applescript) | Somente em Edit Mode | `CUE_TYPE="timecode"` |
| [Add Cue - Video](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Video.applescript) | Somente em Edit Mode | `CUE_TYPE="video"` |
| [Add Cue - Wait](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Add%20Cue%20-%20Wait.applescript) | Somente em Edit Mode | `CUE_TYPE="wait"` |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `APPEND_TARGET_TO_NAME` | `false` | Incluir o nome de exibição do alvo resolvido |
| `USE_DIRECT_SELECTION_TARGET` | `false` | Usar a própria seleção como alvo, mesmo quando ela aponta para outra cue |
| `TARGET_LIST_NAME` | `""` | Vazio mantém a lista atual. |
| `CUE_TYPE` | `"start"` | Tipo da nova cue, como Audio, Start, Fade ou Group |
| `CREATE_LIST_IF_MISSING` | `true` | Criar um destino ausente |
| `ADD_CUE_POPUP` | `false` | Pedir uma lista |
| `SHOW_NOTIFICATIONS` | `true` | Mostrar os avisos de conclusão |
| `SKIP_IF_DISARMED` | `false` | Ativar Skip If Disarmed no QLab 5 |
| `SET_CUE_ARMED` | `true` | Armar novas cues |
| `SET_CUE_AUTOLOAD` | `false` | Ativar Auto-load nas novas cues |
| `SET_CUE_FLAGGED` | `false` | Marcar novas cues com Flag |
| `SET_CUE_CONTINUE` | `"do_not_continue"` | Usar do_not_continue, auto_continue ou auto_follow |
| `FADE_DURATION` | Modelo de workspace (Fade) | Duração do Fade em segundos |
| `FADE_MODE` | Modelo do workspace | Destino absoluto ou alteração relativa |
| `FADE_STOP_TARGET` | Modelo do workspace | Ativar a paragem do alvo no fim |
| `FADE_POPUP` | `"simple"` em Fade Recalls | Opções off, simple ou advanced |
| `LEVEL_MATRIX_LIST` | `{{0, 0}}` | Posições da matriz. {{0, 0}} indica o master |
| `LEVEL_DB` | Modelo do workspace | Valor em dB ou variação relativa nas células selecionadas |
| `GROUP_POPUP` | Desativado se omitido | Pedir um nome de grupo |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4.7+](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Cue/Add%20Cue.applescript) | 5.0.0 | true | Automação (QLab) | Applescript Utilities.scpt 1.16.0+, Set Level.scpt |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Cue/Add%20Cue.applescript) | 5.0.1 | true | Automação (QLab), Acessibilidade para o inspetor de curvas | Applescript Utilities.scpt 1.16.0+, Set Level.scpt |

Créditos · Antonio Nunes

Arquivo instalado · `Cue/Add Cue.scpt`

Inicializadores · `initCueConfig()`, `initFadeConfig()`, `initLevelConfig()`

</details>

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)

## Controles de alvo e nível

`USE_DIRECT_SELECTION_TARGET` usa a própria cue selecionada. Com false, a ação tenta primeiro o alvo dessa cue. `RELATIVE_MODE` controla o ajuste de [Set Level](Set-Level). Use `FADE_MODE` para escolher entre Fade relativo e absoluto.
