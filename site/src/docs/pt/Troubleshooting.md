[Início](Home)  ›  [Índice](Contents)

# 🩺 Solução de problemas

| Sintomas | Verificar primeiro |
| --- | --- |
| Biblioteca em falta | Verifique o arquivo compilado em `~/Library/Script Libraries/Qlab/`. Uma cópia de usuário mais antiga tem precedência sobre o domínio local |
| O Recall existe mas não consegue carregar | Verifique o caminho [version matrix](Compatibility), `runRecall` real e [failed compilations](Update-Plan) |
| O 'Script Cue' está quebrado | Compilar no Inspector, verificar permissões, dependências e Run in separate process |
| Não acontece nada. | Confirmar [execution mode](Execution-Modes), cue selecionada, primeiro plano workspace e gatilho |
| Falta a importação de arquivos | Ativar o botão opcional no [Settings](Manager) |
| Alvo errado | Inspecione o alvo direto, os nomes da lista e a posição de reprodução |
| O código-fonte foi alterado após uma atualização | Compare o código incorporado com o [backup](Recovery) |
| Outro Mac comporta-se de forma diferente | Compare scripts, versões Utilities, links absolutos, caminhos de mídia, permissões e patches |

Ainda reprodutível? [Report the issue](Contributing) com a menor descrição workspace que o demonstra.
