[Início](Home)  ›  [Índice](Contents)

# 📦 Applescript Utilities

Biblioteca AppleScript compartilhada · **1.16.0** · Instalada em `~/Library/Script Libraries/Qlab/Applescript Utilities.scpt`.

| Chamada | Utilização |
| --- | --- |
| `requireLibraryVersion(requiredVersion)` | Verificar o mínimo antes da expedição |
| `libraryFile(relativeSubPath)` | Resolver um caminho separado por dois pontos, domínio do usuário primeiro, domínio local segundo |
| `getScriptFromLibrary(relativeSubPath)` | Carregar o programa compilado |
| `validateDependencies(requiredPaths)` | Recolha os caminhos relativos em falta |
| `runRecall(relativeSubPath)` | Capturar contexto, carregar o alvo e despacho |
| `runLinked(targetScript, ctx)` | Passar o contexto e a biblioteca compartilhada para um script infantil |
| `beginExecution(majorVersion, needsWorkspace, modeSwitch)` | Devolver o contexto ou parar quando bloqueado pela política |
| `validateWorkspaceContext(ctx)` | Verifique se o workspace ainda está disponível |
| `workspaceDefault(fieldName, fallbackValue)` | Resolver um retrocesso dactilografado |
| `getStandardScriptMetadataFromFile(aFile)` | Leia os metadados usados durante a importação |

As posições de contexto são ID de aplicação, workspace ID e workspace referência. Um chamador que conhece o workspace original pode fornecer `ORIGIN_WORKSPACE_ID` antes do envio. Evite IDs codificados em arquivos reutilizáveis.

Preferir os manipuladores `init…Config()` relevantes sobre o ponto de entrada de compatibilidade `initGlobals()`. Ver [Default values](Defaults), [Arquitetura](Architecture) e [source](https://github.com/antoniondc/Qlab-Scripts/blob/master/Scripts/Applescript%20Utilities.applescript).


## Configuração da inicialização

O Startup Scripts 1.0.2 usa o TARGET_LIST_NAME para a configuração Memo. O STARTUP_LIST_NAME continua a ser um apelido legado; o valor canónico ganha quando ambos são fornecidos. O inicializador não muda o TARGET_LIST_NAME para scripts não relacionados.
