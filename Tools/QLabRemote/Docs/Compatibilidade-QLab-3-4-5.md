# Plano de compatibilidade do QLab Remote

Proposta para um único Remote com perfis por versão. Este plano não altera o aplicativo. A referência atual é o comportamento da v5.

## Plataformas de teste

- QLab 3.2.15 em Mac Intel com macOS 10.14.6 Mojave, último sistema compatível com a v3. Usar Mojave como alvo inicial provisório, seguindo o Manager.
- QLab 4 em Intel com Mojave, após confirmar a versão instalada compatível, e em um Mac com macOS 13 ou 14. Testar projeção em Intel.
- QLab 5 no ambiente atual para verificar regressões.

O build atual do painel SwiftUI e do decodificador Waveform exige macOS 13. Para Mojave, testar primeiro o Engine local com um iniciador simples, Python compatível e painel web. Verificar dependências, login, encerramento, permissões e navegador do dispositivo de controle. Não exigir SwiftUI nem captura de áudio para iniciar. Adiar o painel nativo legado até validar esse fluxo.

## Recursos por versão

| Recurso | v3 | v4 | v5 |
|---|---|---|---|
| Show e Monitor | Prioridade inicial | Prioridade inicial | Preservar |
| Edição, carts, atalhos e seek | Liberar por teste | Liberar por teste | Preservar |
| Projection | Bloqueada inicialmente | Adaptar Surfaces e Screens | Manter Stages e Regions |
| Volume de patches, Master e mute de saída | Desativados | Desativados | Preservar |
| Medidores | Indisponíveis em Mojave | Avaliar em macOS 14.2+ | Manter requisitos atuais |
| Redundância com mute de patches | Bloqueada | Bloqueada | Preservar |

O bloqueio de Volume cobre painel, links compartilhados, permissões, rotas do Engine e ações indiretas no Manager A/B. Impedir consultas periódicas aos patches nas versões antigas. Não alterar níveis individuais como substituto. Manter a edição de cues independente dessa decisão.

## Ordem de execução e critérios de aceite

1. Registrar respostas OSC de leitura em workspaces de teste. Usar TCP 53000 com SLIP, consultar /version e /workspaces e identificar o workspace por UUID. Se houver senha, autenticar na mesma conexão antes das consultas. O cliente atual abre uma conexão por chamada. Testar reconexão e senha incorreta.
2. Centralizar o perfil da versão no Engine e compartilhar as regras com Tools/Shared/ShowControl.py. Vincular OSC e AppleScript à mesma instância. Em caso de versão desconhecida, conflito de porta ou troca de workspace, bloquear comandos até nova identificação.
3. Normalizar listas, grupos, seleção, tempos e playhead. Na v3 consultar /runningOrPausedCues sem depender de /shallow. Testar grupos aninhados, cues sem número, listas múltiplas e playhead vazio. Não disparar comandos para descobrir suporte.
4. Validar o Monitor em Mojave. Em uma cópia descartável, testar GO, pausa, retomada, parada e navegação. Conferir que cada toque dispara uma única ação no workspace escolhido e que reconectar não repete ações.
5. Testar negação de Volume pela interface, requisição direta e link antigo. Confirmar ausência de comandos de patch e de alterações na mixagem. Repetir os testes da v5, incluindo volume e links válidos.
6. Liberar recursos adicionais individualmente. Para projeção v4, validar leitura, coordenadas, escrita e desfazer em uma Surface de teste antes de permitir edição.

## Referências

- [Sistemas compatíveis com QLab 3](https://qlab.app/docs/v3/general/system-recommendations/)
- [OSC do QLab 3](https://qlab.app/docs/v3/scripting/osc-dictionary-v3/)
- [OSC do QLab 4](https://qlab.app/docs/v4/scripting/osc-dictionary-v4/)
- [Sistemas compatíveis com QLab 4](https://qlab.app/docs/v4/general/system-recommendations/)
