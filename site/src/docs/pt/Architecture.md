[Início](Home)  ›  [Índice](Contents)

# 🧩 Arquitetura

```mermaid
flowchart TD
 R["Repository · Scripts"] --> M["Manager"]
 M --> U["Utilities.scpt"]
 M --> C["Compiled implementation"]
 M --> P["Recall source"]
 P -->|import| W["Script Cue in a workspace"]
 W -->|runRecall| U
 U -->|runLinked| C
 C --> Q["QLab workspace by ID"]
```

O Manager combina arquivos comuns com os arquivos da versão principal escolhida. Por exemplo, `Scripts/V5/Cue/Add Cue.applescript` é instalado como `Cue/Add Cue.scpt`. O código do Recall continua editável.

Ao entrar, o Utilities captura um contexto workspace. Uma chamada ligada passa-o para a implementação, que verifica o maior, workspace e [execution policy](Execution-Modes). Use o workspace capturado para as ações subsequentes. Um segundo workspace pode ganhar foco durante uma janela.

Ver [Utilities](Utilities), [coding standards](Coding-Standards) e [Manager internals](Building).
