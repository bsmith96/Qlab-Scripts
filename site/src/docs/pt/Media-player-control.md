[Início](Home)  ›  [Scripts](Scripts)

# 🎛️ Media player control

Controle a reprodução no player de mídia selecionado.

`QLab 4` `QLab 5` · `v2.6.1` · [Sem classificação](Compatibility)

| Antes de executar | Configuração |
| --- | --- |
| 🎯 Escopo | Player externo |
| ▶️ Acionamento | [Universal QLab Media Controller](Recalls) |
| ⚙️ Run in separate process | false |
| 📦 Requisitos | Consulte a tabela de implementação de cada versão do QLab abaixo. |

## 🚀 Início rápido

1. Selecione o player em `USER_APP` e uma ação compatível em `ACTION_TO_PERFORM`.
2. Teste a pausa em uma lista de reprodução de ensaio parada antes de tentar um fade ou reprodução.

> ⚠️ A faixa de volume e as ações disponíveis variam conforme o player. Confira o dispositivo de saída antes de reproduzir.


<details>
<summary><strong>🔗 Configurações do Recall · 1</strong></summary>

| Código | Política | Valores explícitos |
| --- | --- | --- |
| [Universal QLab Media Controller](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Recall%20Script/Universal%20QLab%20Media%20Controller.applescript) | Herdado | `USER_APP="Spotify", USER_MODE="complete", ACTION_TO_PERFORM="Toggle", FADE_TIME=30` |

</details>

<details>
<summary><strong>⚙️ Configuração</strong></summary>

[Padrões da biblioteca](Configuration) para as chaves partilhadas. Um programa ou Recall pode sobrescrevê- las. Verifique a predefinição acima antes de editar.

| Chave | Valor da biblioteca | Objecto |
| --- | --- | --- |
| `USER_APP` | `"None"` | Player a controlar |
| `USER_MODE` | `"complete"` | Interface de controle simples ou completa |
| `ACTION_TO_PERFORM` | `"fadein"` | Comando do player, como reproduzir, pausar ou aplicar um fade |
| `FADE_TIME` | `3` | Duração do fade no player |
| `SPOTIFY_ARG` | `""` | Mídia URI, arquivo ou URL para a ação selecionada |
| `SEARCH_TERM` | `""` | Termo de busca no player |
| `PLAYLIST_NAME` | `"My Top Rated"` | Lista de reprodução a abrir |
| `ENABLE_EQ` | `false` | Ativar a equalização do player quando disponível |
| `SHUFFLE_PLAYLIST` | `true` | Solicitar reprodução embaralhada |
| `REPEAT_PLAYLIST` | `true` | Solicitar repetição da lista de reprodução |
| `SET_VOLUME` | `0` | Valor do volume do player |
| `SCRIPT_LANG` | `"pt"` | Língua para as instruções de script suportadas |

</details>

<details>
<summary><strong>🛠️ Implementação e requisitos</strong></summary>

| Código | Versão | Processo separado | Permissões | Dependências |
| --- | --- | --- | --- | --- |
| [QLab 4](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V4/Control/Applications/Media%20player%20control.applescript) | 2.6.1 | false | Automação (QLab), Automação (Eventos do Sistema), Acessibilidade, Automação (Spotify, TIDAL, VLC ou Música) | Applescript Utilities.scpt 1.11.0+, Spotify, TIDAL, VLC or Music |
| [QLab 5](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/V5/Control/Applications/Media%20player%20control.applescript) | 2.6.1 | false | Automação (QLab), Automação (Eventos do Sistema), Acessibilidade, Automação (Spotify, TIDAL, VLC ou Música) | Applescript Utilities.scpt 1.11.0+, Spotify, TIDAL, VLC or Music |

Créditos · Antonio Nunes

Arquivo instalado · `Control/Applications/Media player control.scpt`

Inicializadores · `initMediaConfig()`

</details>

[Executar scripts](Running-Scripts) · [Configuração](Configuration) · [Solução de problemas](Troubleshooting) · [Contribuir](Contributing)
