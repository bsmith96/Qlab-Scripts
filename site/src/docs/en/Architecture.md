[Home](Home)  ›  [Guide index](Contents)

# 🧩 Architecture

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

Manager combines common files and one major-version tree. A source such as `Scripts/V5/Cue/Add Cue.applescript` becomes `Cue/Add Cue.scpt`. Recall source remains editable.

At entry, Utilities captures a workspace context. A linked call passes it to the implementation, which checks the major, workspace and [execution policy](Execution-Modes). Use the captured workspace for subsequent actions. A second workspace can gain focus during a dialog.

See [Utilities](Utilities), [coding standards](Coding-Standards) and [Manager internals](Building).
