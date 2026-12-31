## Manager 0.1.26 — instalação no macOS Sequoia

Com o QLab instalado, use **Overview → Install / Update**. A primeira preparação requer internet mesmo com **Local Folder**. O Manager verifica os arquivos com SHA-256 antes de extrair [Python 3.12](https://github.com/astral-sh/python-build-standalone/releases/tag/20261215), [FFmpeg e FFprobe](https://github.com/eugeneware/ffmpeg-static/releases/tag/b6.1.1) em `~/Library/Application Support/QLab Advanced Scripts Manager/runtime/`. No Apple Silicon são cerca de 57 MB de download e 151 MB em disco. As próximas preparações reutilizam esses arquivos. Preserve essa pasta para os scripts e backups que dependem dela, inclusive após desinstalar a biblioteca.

O Manager consulta branches e tags públicas pela API do GitHub e baixa o ZIP da referência selecionada. O limite da API pode afetar **Refresh**. Para repositórios privados, use **Local Folder** com o repositório completo. A preparação adapta os caminhos em cópias temporárias dos scripts e usa o filtro EBU R128 do FFmpeg na normalização. A precisão pode diferir do antigo r128x-cli.

**Settings → Develop Mode…** oferece o instalador da Apple para quem deseja desenvolver. A instalação normal usa os executáveis universais ShowCuePicker, marker-send e midi da versão do Manager. Para alterar esses componentes, reconstrua o app com `bash Build.sh` na pasta Source. Para executar o backend diretamente do código-fonte, gere os auxiliares com `bash BuildNative.sh Native`. Os scripts do QLab continuam dependendo do dicionário da versão do QLab instalada e das permissões do macOS.

## 0.1.21 — Managed Show Logger and Cue Expiration dependencies

The Manager stages the two Perl helpers and the Show Logger runtime in the reviewed library plan for QLab 5. Manager 0.1.26 includes native helpers, provisions Python and builds the URL launcher with osacompile. Choose the complete repository containing Scripts and Tools. Missing or invalid dependencies stop preparation; existing installations remain unchanged. QLab may stay open during installation. Stop Show Logger recording and avoid running scripts while applying changes. The runtime lives at `V5/Tools/Show Logger Runtime` and is included in the same manifest, upgrade, uninstall and rollback. Existing Show Logger recordings, Sessions and customized exports.json in Application Support are not replaced or removed. Defaults apply if no exports.json exists. The standalone installation remains supported as fallback. Workspace-specific OSC configuration is still manual. The URL launcher is registered after apply/rollback.

## Installing QLab 4 and 5 together

Use Manager 0.1.20 and a local source containing Utilities 1.10.0 or newer. Prepare and apply each installed major version separately with QLab open or closed. Review shared Utilities and Recall changes before applying. Workspace import and scan still require QLab 5. Uninstall All affects both versions. Rollback restores the last transaction only.

V4/ and V5/ contain the version-specific actions. Existing flat files are retained for recovery. Once a version folder exists, missing actions never fall through to another version or to legacy files. Install both versions before running both. Recalls keep the shared Utilities path. When a separate runner has no identifiable QLab parent and both apps are running, execution stops. Run the Recall in-process or close the other version.

## 0.1.20 — Recall identity and Fade curves

Each Recall carries a permanent qlab.recall.* SCRIPT_ID. Keep it when renaming a file or cue. Assign a new ID to independent variants. Scan Workspace matches by ID first and uses names or a verified previous source for legacy cues. Review customized code before replacing it. Replacement overwrites local settings. Protection is still keyed by path, so review it after file renames.

### Fade curves in QLab 5

Add Cue 4.9.0 creates a new Fade for each selected target. In **Add Cue - Fade**, **Fade In** or **Fade Out**, put these settings before the Utilities call. If your Recall predates these options, declare the variables once with the other globals.

```applescript
global FADE_CURVE, FADE_DOMAIN, FADE_INTENSITY
set FADE_CURVE to "Custom Curve"
set FADE_DOMAIN to "Slider"
```

| Setting | Effect |
|---|---|
| `FADE_CURVE` | Choose `S-Curve`, `Custom Curve`, `Parametric Curve` or `Linear Curve`. Blank or `normal` leaves the new Fade at its workspace defaults. |
| `FADE_DOMAIN` | Choose `Slider`, `Decibel` or `Linear` for audio levels. Leave blank to keep the default. |
| `FADE_INTENSITY` | For `Parametric Curve` only, use a number such as `1.5`. Omit it to keep the default. |

**Custom Curve** selects the native shape in the Curve inspector. Edit its points there. Add Cue leaves the clipboard untouched and skips all preset folders and reserves. Existing groups can stay in the workspace.

**Updating older Recalls** — Replace preset names such as `50% @ 1/5 | Slider` and `template:` references with a supported shape. Unknown names stop creation. A combined value such as `Custom Curve | Slider` still works. An explicit domain overrides the combined value. Remove obsolete `FADE_TEMPLATE_GROUP` settings.

Use Utilities 1.12.0 or later with the current Recalls. Keep QLab 5 in front with Accessibility enabled for Inspector automation. If the inspector reports an error after creation, inspect the existing Fade before retrying. QLab 4 creates a standard Fade and ignores the three QLab 5 inspector settings.

# QLab Advanced Scripts Manager — 0.1.20 (development preview)

Aplicativo AppleScriptObjC/AppKit com backend de utilitários nativos do macOS (Bash, curl, osacompile, ditto e shasum). Não necessita Python ou Swift para executar.

## Workspace na versão 0.1.20

- **Scan Workspace** verifica todas as Script Cues. O botão de importação indica quantos Recalls faltam pelo nome ou mostra **All Recalls present**. Faça outro scan ao mudar de workspace.
- **Protect** exclui o Recall das substituições em todas as workspaces pelo caminho relativo do arquivo. **Unprotect** remove a proteção. Settings → Protected Recalls lista as diferenças do último scan e as proteções salvas. A proteção se aplica às cues, sem bloquear atualizações da biblioteca instalada.
- **Update All** apresenta a lista restante, inclusive código personalizado, antes de pedir confirmação. Exclui itens ignorados ou protegidos. A primeira falha interrompe o lote. As atualizações anteriores ficam na workspace e as pendentes permanecem para revisão. Uma nova tentativa verifica de novo o código e os IDs.
- A barra indica a etapa e o item em processamento. As notificações do macOS dependem das permissões do Manager.
- O Manager lê as notas em lote com ImportNotes.applescript e a biblioteca Utilities instalada, fora da interface AppKit.
- **Import Recalls…** cria novas cues. A lista usa uniqueID e a workspace usa unique id. Quando existe Re-Target Files, a cópia antiga com hífen inicial é ignorada.
- **Show difference** exibe as alterações. **Ignore** oculta apenas esta ocorrência até o próximo scan. **Replace + Update** pede confirmação individual, troca todo o código e atualiza o bloco padrão das notas. Confira personalizações antes de confirmar.
- **Settings → Interface → Show Import Files in Workspace** habilita a seleção manual. A preferência fica desativada inicialmente.
- A substituição salva código e notas originais em Application Support. Se houver arquivo salvo, também copia a última versão em disco. Em workspaces sem arquivo, o aviso indica que só os dados da cue terão backup.

## Instalação

Em Settings, escolha a origem local e a pasta do repositório ou sua subpasta `Scripts`. Mantenha Auto Detect ligado para usar a versão encontrada em Aplicativos. A seleção manual continua disponível. O aplicativo ignora o próprio Manager, QLabExchange e o instalador antigo. Não usa a raiz como alternativa quando Scripts está ausente.

Em Overview, use Install / Update para revisar a biblioteca e os templates. O QLab pode ficar aberto. Evite executar scripts durante a instalação. O instalador não verifica a licença.

### Templates do QLab 5

Mantenha as workspaces editáveis .qlab5 diretamente em Templates. O Manager verifica o arquivo e prepara uma cópia idêntica com a extensão .qlab5template em ~/Library/Application Support/QLab/Templates/. O template Default v5 usa /System/Library/Sounds/Frog.aiff do macOS. O Manager não copia mídias locais. Backups e subpastas de projetos ficam de fora. QLab 3 e 4 mantêm as extensões anteriores.

- NEW instala um template ausente. UNCHANGED indica conteúdo idêntico.
- UPDATE substitui após aprovação apenas a cópia que ainda corresponde à última instalada pelo Manager. PRESERVE mantém os documentos locais modificados ou de origem desconhecida.
- ARCHIVE transfere o .qlab5 antigo para uma pasta template-backup em Application Support/QLab Advanced Scripts Manager após validar a instalação do .qlab5template, o registro de instalação anterior e o conteúdo do arquivo antigo. Sem evidência suficiente, o original permanece no lugar.
- Consulte o Log para localizar backups. Restore e Uninstall atuam apenas na biblioteca de scripts.

## Importar na aba Workspace

Abra uma workspace de teste salva no QLab 5, em Edit Mode e sem cues ativas. Escolha a lista e a posição de inserção. As Script Cues exigem licença.

- **Import Recalls…** lê os fontes .applescript da pasta Recall Script instalada no usuário.
- **Import Files…** permite seleção múltipla. O código de um .applescript é incorporado. Um .scpt fica vinculado, mesmo se houver um Recall de nome igual. Dentro da biblioteca o caminho é relativo ao usuário. Fora da biblioteca o caminho é absoluto. Mover o arquivo pode quebrar o vínculo.
- Revise os nomes e confirme a criação apenas para scripts confiáveis. O Manager ignora Script Cues de mesmo nome e usa a Utilities instalada para gerar as notas quando disponível. Um campo SEPARATE_PROCESS nas notas não altera a configuração do Inspector.
- Quando há um arquivo em disco, o Manager copia a última versão salva da workspace para Application Support. Alterações pendentes em memória não fazem parte dessa cópia. Se a criação falhar, verifique as cues já criadas e a última cue antes de salvar. O aplicativo não envia GO e não salva a workspace.
- A atualização exige QLab 5 em Edit Mode, sem cues ativas. Preserve as anotações pessoais fora do bloco de metadados que começa por SCRIPT_VERSION. O Manager mantém ID, número, nome e triggers e não salva automaticamente.

## Histórico da versão 0.1.4

- Correção na inicialização de preferências: o aplicativo usa `standardUserDefaults` para seu próprio domínio e `initWithSuiteName` para um domínio distinto. Se as preferências estiverem indisponíveis, abre com os padrões da sessão em vez de interromper a abertura com o erro `registerDefaults_` (-1708). Não é necessário apagar as preferências existentes.
- Log: filtros combináveis de severidade (INFO, SUCCESS, WARNING, ERROR) e categoria (Git, Compilation, Installation, Workspace, Dependencies, System), pesquisa por nome, mensagem ou código de erro, contador de registros e Auto-scroll. Os filtros e Auto-scroll persistem entre sessões; a pesquisa inicia vazia.
- Show Log tab continua em Settings, desativada por padrão. Copy Errors copia os registros ERROR da sessão mesmo quando filtrados; Export permite escolher todos ou apenas os registros filtrados. Clear limpa somente a sessão visível, sem apagar os arquivos de log, e fica indisponível durante operações. Reset Filters restaura severidades e categorias e limpa a pesquisa.
- O console exibe os registros da sessão atual. Um erro de compilação pode aparecer mais de uma vez (diagnóstico e resumo); o contador representa registros, não scripts únicos. Logs brutos e eventos do Manager ficam em `~/Library/Application Support/QLab Advanced Scripts Manager/operation.*`.
- Os filtros do console não alteram o relatório de revisão, o plano de atualização ou a biblioteca. A compilação parcial continua preservando os scripts cuja compilação falhou.

## Funcionalidades mantidas da versão 0.1.3

- Overview: cartões de biblioteca instalada, versão do QLab e quantidade de alterações encontradas; origem, destino, relatório e último backup. Install / Update reúne download (ou snapshot local) e preparação; o mesmo botão passa a Apply Reviewed Update quando existe uma revisão disponível.
- Workspace: permite importar, inspecionar e atualizar Script Cues do QLab 5.
- Settings: origem GitHub ou Local Folder, campos condicionais, seleção de branches e tags reais (com Refresh), versão de pacote automática ou manual, Include Recall Scripts e Show Log tab. As preferências são salvas no domínio NSUserDefaults do Manager. Por padrão: GitHub, https://github.com/antoniondc/Qlab-Scripts.git, master, versão automática, Recall Scripts incluídos e Log oculto.
- Log: console opcional com saída das operações ao longo da execução, incluindo compilação, falhas e backups. Arquivos de log ficam em ~/Library/Application Support/QLab Advanced Scripts Manager/operation.* mesmo quando a aba estiver oculta. Open Logs Folder abre essa pasta. O console exibe a sessão atual; arquivos anteriores podem ser consultados na pasta.
- Recovery: restauração do último backup e Uninstall em vermelho. A desinstalação apresenta uma lista de remoção e exige confirmação. Arquivos locais, modificados, não gerenciados e workspaces não são removidos.
- Branches/tags homônimos são diferenciados pelas referências completas refs/heads/ e refs/tags/. A seleção deve ser refeita se a referência não existir mais. O plano aprovado é vinculado à revisão específica, recusando um plano substituído.

## Teste inicial recomendado

1. Abra o app e configure Settings. Para um primeiro teste, escolha Local Folder apontando para o repositório QLab-Scripts; ou use GitHub e selecione a branch/tag desejada.
2. No Overview, clique Install / Update. O Manager baixa ou copia a origem e prepara os scripts sem tocar na biblioteca instalada. O relatório lista novos itens, alterações, conflitos e falhas de compilação.
3. Leia o relatório, incluindo os erros e dependências, antes de clicar em Apply Reviewed Update. Evite executar scripts durante a atualização. É possível manter o plano staged ou descartá-lo.
4. Apply instala itens novos, adota arquivos idênticos e atualiza os já gerenciados; preserva LEGACY, CONFLICT, RETIRED, EXCLUDED e COMPILE_FAILED. Se houver colisões LEGACY, a opção Adopt legacy permite substituí-las explicitamente com uma segunda confirmação. Não substitui arquivos gerenciados modificados nem arquivos cuja compilação falhou.
5. Backups completos ficam nas pastas ocultas .qlab-manager-transaction.* ao lado da pasta Qlab. Settings > Restore Latest restaura a transação mais recente apenas se a biblioteca não foi modificada depois dela. Em caso de falha/interrupção, mantenha os backups para recuperação manual.
6. Confira Scan Workspace e Update All, compare uma alteração, teste Ignore e faça outro scan. Confirme Replace + Update somente em uma cue de teste. Valide as notas e o código antes de salvar.

## Compilação parcial e Recall Scripts

Scripts com falha recebem COMPILE_FAILED. O Manager continua compilando todos os demais scripts e lista os diagnósticos ao final, sem instalar nem sobrescrever as falhas. Quando já existe uma versão instalada, ela é preservada. Se não houver itens elegíveis, Apply não cria uma transação. Avalie dependências antes de aprovar uma atualização parcial.

Desmarcar Include Recall Scripts exclui esses fontes da preparação sem remover cópias instaladas anteriormente. As pastas de origem Recall Script e Recall Scripts são aceitas e o destino permanece Recall Script. Os arquivos são copiados sem compilação.

## Dependência r128x-cli

O comportamento de 0.1.2 foi preservado: o executável é copiado para seu caminho relativo na biblioteca quando presente na origem, com sua permissão executável; a desinstalação remove somente a cópia gerenciada e não modificada. Não há instalação, alteração ou remoção de /usr/local/bin/r128x-cli e o código de Level Normalize não foi alterado.

## Validação e limitações

- App compilado e assinado ad hoc; interface testada em macOS 26.3, em bibliotecas descartáveis. Alvo de compatibilidade: macOS 10.14.6+; não testado nas versões antigas.
- Validação da 0.1.4 em 16/12/2026: aplicativo oficial abriu, sem erro de preferências, e reconheceu os 113 scripts da biblioteca existente. A biblioteca real não foi modificada.
- Na cópia de teste com biblioteca, estado e preferências isolados: preparação com um script válido, um inválido e um Recall; relatório de revisão correto; filtros de severidade e categoria combinados; pesquisa por `-2741`; exportação filtrada verificada com os dois registros correspondentes; Reset Filters, alternância de Auto-scroll, Clear sem apagar logs em disco e persistência do filtro INFO desmarcado após reabrir.
- Não foram validados nesta sessão: conteúdo da área de transferência de Copy Errors, exportação de todos os registros e comportamento de Auto-scroll durante uma compilação longa. Na 0.1.3 foram validados também Settings, branch/tag em Git de teste, confirmação de instalação, aplicação em biblioteca temporária e preview de Uninstall.
- Tests/source-and-templates.sh verifica a seleção da origem e os templates por versão.
- Tests/partial-compilation.sh: compila após falhas, preserva versões gerenciadas e legadas e instala somente scripts válidos.
- Tests/settings-and-git.sh: respostas HTTPS simuladas com arquivos ZIP locais, distingue branch/tag com mesmo nome, filtra tag anotada, testa Recall opcional, recusa plano obsoleto, desinstala e restaura. O acesso ao GitHub real não foi validado neste ambiente.
- Workspace: QLab 5 em /Applications/QLab.app. O recurso continua experimental e não foi validado em uma workspace real. Bloqueia Show Mode e cues ativas, revalida identidade e código antes de escrever.
- O instalador não atualiza automaticamente uma workspace ativa. A biblioteca compartilhada requer todas as versões de QLab fechadas para Uninstall ou Restore.
- O manifesto registra caminho relativo e hashes da origem e do item instalado. Gerencia scripts compilados, fontes Recall, .app e r128x-cli. Templates e áudio auxiliar são copiados à parte e preservados em desinstalações.
- Não há merge de valores de globais, migração por SCRIPT_ID, remoção de cues ou version lock por espetáculo nesta versão. Não há contagem remota antes de preparar uma origem.
- Em vez de substituir uma tabela de versões por dados estimados, o relatório mostra os caminhos reais e seus estados; versões de origem são identificadas pela revisão Git ou snapshot local.
- A assinatura é ad hoc, não notarizada. Não desative o Gatekeeper.
- O Build.sh requer o dicionário do QLab 5 em /Applications/QLab.app para recompilar a interface e os handlers de workspace. Para executar o .applescript no Editor de Scripts, selecione ManagerBackend.sh da pasta Source quando solicitado. O .app já inclui o backend.

## Código-fonte

- QLab Advanced Scripts Manager.applescript — interface e operações de workspace.
- ManagerBackend.sh — snapshots, compilação, manifesto, backups e transações.
- Build.sh — recompila e assina a aplicação localmente.
- Tests — testes automatizados com bibliotecas descartáveis.

### Run in separate process

Em importações e substituições aprovadas, o Manager usa o inspector Script do QLab 5 para aplicar SEPARATE_PROCESS. True ativa, false desativa e a ausência do campo preserva o controle. O scan não altera nem verifica o checkbox de cues sem atualização. Para arquivos vinculados, a leitura depende da biblioteca de metadados.

Autorize o Manager em Privacidade e Segurança → Acessibilidade e Automação → System Events e QLab. Use o inspector acoplado em modo Edit e mantenha o foco no QLab durante o processamento. Se houver uma interrupção, confira a última cue e seu checkbox antes de salvar. O Manager tenta restaurar a seleção e a visibilidade do inspector. A aba Script pode continuar aberta.

Os scripts Download and compile script e Import scripts as cues or linked foram descontinuados. Use Overview para instalar e Workspace para importar. Cópias existentes são preservadas.

Em caso de permissão negada, use Open Settings para abrir Automação ou Acessibilidade. Volte ao Manager e clique em Retry antes de iniciar o lote.

Settings → Check QLab Access testa a leitura da janela sem alterar cues. Em caso de erro, confira o código e o caminho da cópia em execução.

Selecione uma Script Cue no QLab em Edit e use Settings → Check QLab Access para conferir o inspector e ler Run in separate process (1 ligado, 0 desligado). O teste abre a aba Script sem alterar o checkbox.

### Workspace 0.1.20

Em Settings → Workspace, Sync Run in separate process vem desligado. Nesse modo o Manager usa apenas a Automação do QLab para importar e atualizar código e notas. O checkbox existente permanece como está e novas cues usam o padrão do QLab. Ligue a opção para aplicar SEPARATE_PROCESS via Acessibilidade e exibir Check QLab Access. A preferência vale para as próximas importações e atualizações.

Com a sincronização ativa, o Manager procura a opção Run in separate process. Se necessário, tenta abrir Script e usa View → Select next tab até duas vezes. Para testar, selecione uma Script Cue na aba Basics e use Check QLab Access.
