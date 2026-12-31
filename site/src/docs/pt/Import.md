[Início](Home)  ›  [Índice](Contents)

# 📤 Importar Script Cues

## QLab 5 · Manager

Salve uma cópia para o ensaio, ative Edit Mode, pare as cues em execução e selecione a lista de destino.

1. Escolha **Workspace → Review Recalls**. Confira o nome do workspace. O Manager lista juntos os novos presets e as Script Cues alteradas. Para identificar cada item, usa SCRIPT_ID quando disponível ou o nome da cue quando não há ID.
2. Para um novo item, use **Preview preset** e **Import preset…**. Para uma cue existente, use **Show difference** e **Replace + Update**. A substituição sobrescreve as configurações personalizadas.
3. Escolha **Ignore** para ignorar um item até a próxima revisão. **Protect** exclui uma predefinição da importação e atualização em workspaces. Use **Unprotect** para habilitá-lo novamente.
4. **Import New** cria os presets ausentes que atendem aos critérios. **Update All** substitui o código dos itens existentes elegíveis. Confira a lista de confirmação e o destino antes de prosseguir.
5. Confira as Script Cues e a opção Run in separate process. Salve o workspace no QLab.

Para um arquivo fora do catálogo predefinido, habilite **Settings → Show Import Files in Workspace** e escolha **Import Files…**.

| Arquivo | O que vai para a cue |
| --- | --- |
| Recall `.applescript` | Predefinição editável chamando a biblioteca instalada |
| `.applescript` Principal | Completar cópia local da implementação |
| `.scpt` | Carregador que lê o arquivo compilado na execução |

O Manager ignora nomes de Script Cues que já existem no workspace. Quando possível, cria uma cópia da última versão salva, sem as edições pendentes. Ele não envia GO. Cabe a você salvar o workspace. Se a criação parar, confira todas as cues criadas, inclusive a última.

## QLab 4 · Configuração manual de Recalls

Instale o pacote QLab 4. Abra o `.applescript` desejado do `Recall Script` no Script Editor. Copie a fonte completa para uma nova Script Cue do QLab, compile-o e verifique o Inspector em relação ao [reference](Scripts). Use um nome distinto e [atalho](Shortcuts). Salve e teste em uma duplicata. Repita manualmente ao adotar uma predefinição mais recente.

Verifique [compatibilidade](Compatibility) antes de usar Recalls compartilhados. A presença do arquivo na pasta, por si só, não garante uma implementação correspondente.
