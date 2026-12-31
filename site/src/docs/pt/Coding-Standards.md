[Início](Home)  ›  [Índice](Contents)

# 📐 Padrões de código

## Disposição do arquivo

1. Preservar os créditos e a fonte URL. Declare `SCRIPT_VERSION`, `SCRIPT_DESCRIPTION`, `SEPARATE_PROCESS`, `SCRIPT_AUTHOR`, `URL`, `QLAB_COMPATIBILITY`, `REQUIRES_PERMISSIONS` e `DEPENDENCIES`.
2. Declare os globals voltados para chamadas em conjunto. Use o `UPPER_SNAKE_CASE` para configuração, o `camelCase` para valores locais e manipuladores, e nomes de arquivos em inglês descritivos.
3. Reutilizar o carregador Utilities de um script atual para esse maior. Verifique a versão mínima, o contexto de captura, inicialize as chaves relevantes, valide as entradas e depois mude.
4. Mantenha os ajudantes abaixo do fluxo principal. Explique o comportamento incomum do QLab em comentários. Documente unidades e valores aceitos.

## Preservar a intenção do chamador

```applescript
global LEVEL_POPUP
try
    get LEVEL_POPUP
on error
    set LEVEL_POPUP to false
end try
```

Isto ilustra a verificação de valor em falta. Para as configurações compartilhadas, use o inicializador existente, para que os padrões do workspace ainda se apliquem.

## Regras operacionais

- Operações de ligação aos IDs workspace capturados e estáveis da cue. Verifique novamente após diálogos ou atrasos.
- Validar toda a seleção e dependências antes das edições destrutivas. Mantenha os valores anteriores quando a restauração fizer parte da operação.
- Lidar com o cancelamento separadamente de falhas. Comunique a operação, a cue afetada e a causa acionável. Evite manipuladores de erros vazios ao redor escreve.
- Usar os caminhos relativos da biblioteca. Preservar Notas de usuário não relacionadas, acionar configurações e comentários originais do autor.
- Mantenha as alterações no escopo das majors suportadas. Execute o [test checklist](Testing) e atualize o [documentation](Documentation).
