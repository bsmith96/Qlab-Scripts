[Início](Home)  ›  [Índice](Contents)

# 📋 Ler o plano de atualização

| Estado | Efeito de Aplicar |
| --- | --- |
| NEW | Instalar o novo item |
| UPDATE | Substituir a cópia gerenciada não modificada |
| UNCHANGED | Reutilizar o item existente |
| ADOPT | Registar uma cópia idêntica não gerida |
| LEGACY | Preservar, a menos que escolha explicitamente o **Adopt legacy…**, o que permite a substituição |
| CONFLICT | Manter o arquivo gerenciado localmente modificado |
| ARCHIVE | Remove um item aposentado verificado da biblioteca ativa em Aplicar. Mantenha sua cópia anterior na cópia de segurança da transação. Limpar registros antigos para itens faltando. |
| RETIRED | Preservar outros arquivos gerenciados que estejam ausentes da fonte selecionada. |
| EXCLUDED | Manter o Recalls anteriormente instalado excluído desta vez |
| COMPILE_FAILED | Manter qualquer cópia anterior. Um novo script falhou permanece ausente |

Verifique **Compilation** e **Dependencies** antes de aplicar um resultado parcial. Um novo chamador pode depender de uma biblioteca mais recente do que a cópia retida. Corrija as ferramentas em falta, atualize o instantâneo local e prepare-se novamente.

Escolha o **Keep staged** para rever ou o **Discard plan** para começar de novo. Se a biblioteca mudar após a preparação, prepare-se novamente. Veja [Atualizações](Updates).

O arquivo automático cobre o aplicativo e script V5 AutoSave, a conversão de áudio Recall e o apelido V5 Route cues to template. Estes dois últimos requerem suas substituições no plano. Os arquivos modificados estão protegidos. Um plano salvo mantém as decisões tomadas durante a preparação. Descarte e prepare-se novamente para atualizar as classificações.
