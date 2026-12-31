[Início](Home)  ›  [Índice](Contents)

# ⚙️ Ordem de prioridade das configurações

Quando uma opção usa um inicializador compartilhado, o primeiro valor aplicável tem prioridade.

1. Valor explícito no Recall, inclusive `false`, `0` e `""`.
2. Entrada de `WORKSPACE_DEFAULTS` com tipo compatível e o ID do workspace atual.
3. Valor padrão da biblioteca em [Valores padrão](Defaults).

O Add Cue herda `TARGET_LIST_NAME` do workspace. O padrão `""` mantém a lista atual. Os Recalls Switch List Cue 1 a 7 definem `""` explicitamente para usar o índice.

O perfil opcional de desenvolvimento segue o formato `{wsID, {{"LEVEL_POPUP", false}}}`. Use o ID real capturado. Um valor incompatível pode causar erro. Há um editor para usuários [previsto no roteiro](Roadmap). A biblioteca não percorre todas as cues Memo a cada GO.

Mantenha as Notas de configuração distintas dos metadados do script e do estado, como os campos de restauração usados pelo [Move to Cut List](Move-to-Cut-List).
