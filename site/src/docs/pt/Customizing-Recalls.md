[Início](Home)  ›  [Índice](Contents)

# 🎚 Personalizar um Recall

Criar **Rain – 10s fade** a partir do [Add Cue](Add-Cue).

1. Duplique a Script Cue **Add Cue - Fade Out** importada. Dê um nome exclusivo à cópia e remova os gatilhos duplicados.
2. No seu editor de scripts, substitua a atribuição de duração existente. Mantenha as declarações originais, as configurações de destino, o carregador e a verificação de versão.

```applescript
set FADE_DURATION to 10
```

3. Compile o script. Atribua um [atalho](Shortcuts) exclusivo, selecione uma cue Audio de ensaio e acione a cópia. Confira se o Fade criado dura dez segundos.
4. Mantenha a fonte em seu fork ou um backup separado. [Proteja](Updates) o Recall instalado correspondente antes da substituição em massa, quando apropriado.

![Script Inspector com a compilação do Fade de dez segundos concluída](/Imagens/Screenshots/recall.svg)

* Este é um exemplo personalizado. A compilação verifica a sintaxe. Teste o resultado separadamente num ensaio workspace.*

Uma cue renomeada pode aparecer como ausente na busca pelo nome original. Confira o resultado antes de importar outra cópia.

Para uma nova predefinição, comece com a fonte mais próxima existente e siga [Criar um Recall](Creating-a-Recall).
