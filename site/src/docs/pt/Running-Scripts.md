[Início](Home)  ›  [Índice](Contents)

# ▶️ Escolher como executar

[Ver o Script Inspector](Customizing-Recalls)

| Método | Melhor para | O que muda na atualização da biblioteca |
| --- | --- | --- |
| ⭐ Recall | Um atalho ou predefinição repetível | A implementação principal e o Utilities podem mudar. As configurações incorporadas permanecem locais |
| Arquivo compilado vinculado | Valores padrão compartilhados | O próximo carregamento usa o arquivo instalado |
| Código principal incorporado | Implementação específica do projeto | A cópia permanece local. As dependências ainda podem mudar |
| Execução direta | Testes de desenvolvimento no Script Editor | Depende do arquivo aberto e de suas dependências |

Um link dentro da instalação do usuário resolve-se a partir da Biblioteca do usuário. Um arquivo vinculado fora dele usa um caminho absoluto. Mover esse arquivo pode quebrar a reprodução em outro Mac.

O gatilho inicia a Script Cue. Conforme o script, o alvo depende da cue de mídia selecionada, do número de cue configurado ou do playhead. Consulte **Escopo** em [Scripts](Scripts). Veja também [Importação](Import) e [Modos de execução](Execution-Modes).
