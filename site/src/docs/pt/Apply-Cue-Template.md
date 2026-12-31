[Início](Home) · [Scripts](Scripts) · [Compatibilidade](Compatibility)

# Apply Cue Template

QLab 4 e 5 · 4.2.0 · Somente em Edit Mode

## Localizar os modelos

Defina a lista e o grupo de topo no Recall.

```applescript
set TARGET_LIST_NAME to "Script Files"
set TEMPLATE_GROUP_NAME to "Routing templates"
```

A lista deve conter uma única cue Memo chamada **Output channel count**, com um inteiro positivo em Notes. Coloque o grupo de modelos na mesma lista. Organize os modelos Audio, Video e Mic no grupo ou nos subgrupos.

```text
Script Files
├── Output channel count
└── Routing templates
    ├── PA
    │   └── Stereo
    └── Monitors
        └── Stereo
```

Selecione as cues de destino e execute o Recall. Escolha **PA / Stereo** ou **Monitors / Stereo** e selecione o modo de roteamento. Caminhos completos duplicados interrompem a operação. A convenção ` (Mono)` considera apenas o último nome do caminho.

Para operação silenciosa, use um grupo contendo exatamente uma cue elegível em todos os subgrupos. Defina `TEMPLATE_POPUP` para false e especifique `ROUTING_MODE`, por exemplo `"skip_master"`. O script para se a escolha for ambígua.

A correspondência rigorosa desativa a adaptação automática. Outros modos incluem `all`, `skip_outputs`, `skip_inputs_master` e `skip_crosspoints`. Verifique `PRESERVE_INPUT_LEVELS` e `COPY_GANGS` antes de aplicar a uma seleção mista.


Veja [Audio Matrix](Audio-Matrix).
