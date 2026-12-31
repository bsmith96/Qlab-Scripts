[Início](Home)  ›  [Índice](Contents)

# 🚦 Modos Edit e Show

| `EXECUTION_POLICY` | Edit Mode | Show Mode |
| --- | --- | --- |
| `"ALWAYS"` | Sim. | Sim. |
| `"EDIT_ONLY"` | Sim. | Não |
| `"SHOW_ONLY"` | Não | Sim. |
| `"INHERIT"` | Sim. | Apenas quando `EDIT_ONLY` é false |

Se a política não for informada, vale `EDIT_ONLY`. A biblioteca usa false por padrão, mas cada Recall pode definir true. O script [Show Mode](Show-Mode) ignora essa restrição para permitir o retorno ao Edit Mode.

Para limitar um Recall personalizado ao Edit Mode, declare `global EDIT_ONLY` e atribua `true` a `EDIT_ONLY` antes da execução. Uma política explícita tem prioridade. Teste os dois modos em uma cópia e confira se uma execução bloqueada mantém o workspace intacto.

O Manager faz verificações próprias ao importar e substituir scripts. Consulte [Importação](Import).
