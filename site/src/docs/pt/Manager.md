[Início](Home)  ›  [Índice](Contents)

# 🛠️ Scripts Manager

**0.1.25 · Visualização do desenvolvimento** · A integração do workspace é experimental e os alvos QLab 5 em `/Applications/QLab.app`.

[View annotated Settings](Installation)

[View the Workspace controls](Import)

```mermaid
flowchart LR
 S["Settings · source and QLab major"] --> O["Overview · review plan"]
 O --> L["Apply to library"]
 L --> W["Workspace · scan"]
 W --> I["Import missing"]
 W --> U["Review changed"]
 I --> Q["Inspect and save in QLab"]
 U --> Q
```

| Área | O que verificar |
| --- | --- |
| Overview | Quantidade instalada, origem selecionada, versão principal detectada, último backup e [plano de atualização](Update-Plan) |
| Workspace | [Importar](Import), comparar o código e [proteger ou atualizar](Updates) |
| Settings | Origem, branch, versão do pacote, inclusão de Recalls, botão opcional Import Files, caminhos protegidos e [recuperação](Recovery) |
| Log | Ative **Show Log tab** para acompanhar downloads, falhas de compilação e resultados da instalação |

O **Refresh status** lê o estado local. O **Install / Update** prepara uma nova comparação. Muda a origem para o [your fork](Contributing) para testar outra ramificação.


## Dependências de expiração Show Logger e Cue gerenciadas

O Manager encena os dois ajudantes Perl e o tempo de execução Show Logger no plano de biblioteca revisto para o QLab 5. Ele constrói o ajudante de marcadores e o lançador URL localmente usando as Ferramentas de Linha de Comando do macOS; são necessários Python 3.9+, clang e Swift. Escolha o repositório completo que contém Scripts e Ferramentas. As dependências ausentes ou inválidas param a preparação; as instalações existentes permanecem inalteradas. O QLab poderá permanecer aberto durante a instalação. O Stop Show Logger poderá gravar e evitar a execução de programas enquanto aplica alterações. O tempo de execução vive no `V5/Tools/Show Logger Runtime` e está incluído no mesmo manifesto, atualização, desinstalação e rollback. As gravações Show Logger existentes, sessões e exportações personalizadas. O suporte ao aplicativo não é substituído ou removido. Os padrões aplicam-se se se ao não existir o exports. json. A instalação autónoma permanece suportada como fallback. A configuração OSC específica do workspace ainda é manual. O lançador URL está registado após o aplicativo/rollback.


## Plano pendente

Após uma aplicação falhada, reveja o erro e tente novamente o **Apply Reviewed Update**. O plano encenado sobrevive ao estado de atualização e reabrir o Manager. As alterações de configurações entram em vigor no próximo plano. O **Discard plan** limpa a revisão pendente sem desfazer as alterações aplicadas. Se a biblioteca instalada ou os arquivos encenados forem alterados, descarte e prepare um plano novo. Saia do QLab para desinstalar e voltar.
