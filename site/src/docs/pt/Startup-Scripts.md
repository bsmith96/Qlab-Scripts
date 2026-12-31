[Início](Home) · [Scripts](Scripts) · [Compatibilidade](Compatibility)

# Startup Scripts

QLab 4 e 5 · 1.0.2 · Utilities 1.15.1+

No Recall, use TARGET_LIST_NAME para definir a lista de destino da cue Memo (padrão Script Files). STARTUP_LIST_NAME continua disponível por compatibilidade. Em Edit Mode, STARTUP_MODE CONFIG cria ou revela Startup Scripts\|Config se houver uma única lista correspondente. RUN lê as notas desse Memo ou, na ausência dele, as notas da cue de inicialização.

Use uma entrada START:: Q Number ou FILE:: caminho por linha. Para desativar uma linha, use --. O intervalo separa os inícios, sem aguardar o fim de cada ação. Teste em uma cópia antes de definir a cue para execução ao abrir o workspace.

## Configurar uma lista de testes

Edite as atribuições existentes no Recall.

```applescript
set STARTUP_MODE to "CONFIG"
set TARGET_LIST_NAME to "Script Files"
```

Abra o Memo e digite um número da cue de teste, como o `START:: 101`. Verificar cue 101 é seguro para iniciar. Mude o modo de volta para `"RUN"` e confirme que a cue começa uma vez. Desativar a linha com `--` e repetir.
