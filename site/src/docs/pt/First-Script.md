[Início](Home)  ›  [Índice](Contents)

# 🧰 Criar o primeiro script

Crie um contador de seleção somente leitura em [your fork](Contributing). Comece com uma cópia da fonte QLab 5 **Jump to End** sob `Scripts/V5/Tools/Count Selection.applescript`.

1. **Antes de executar qualquer ação**, remova o corpo de reprodução. Mantenha o carregador atual, verificação de versão, global, `beginExecution(5, true, false)` guarda e atribuição de `QS_WORKSPACE`. Mantenha manipuladores necessários.
2. Atualizar o [metadados e créditos](Coding-Standards). Declare apenas as dependências usadas por esta implementação. Substitua a ação pelo bloco seguinte.

```applescript
tell application id "com.figure53.QLab.5" to tell QS_WORKSPACE
    set selectionCount to count of (selected as list)
end tell
display notification (selectionCount as text) & " selected" with title "Count Selection"
```

3. Compile em **Manager → Local Folder**. Confirme que `Tools/Count Selection.scpt` aparece no plano. Teste sem seleção, com uma cue e com várias cues selecionadas.
4. [Criar um Recall](Creating-a-Recall) calling `Tools:Count Selection.scpt`. Test with two workspaces. Document the QLab 5 implementation only until another major has its own tested version.

O bloco é um exemplo de integração. Requer o contexto e o carregador circundantes.
