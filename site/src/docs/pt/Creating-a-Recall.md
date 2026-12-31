[Início](Home)  ›  [Índice](Contents)

# 🔗 Criar um Recall

Para uma primeira contribuição, faça uma predefinição **Set level -3**.

1. Copie `Scripts/Recall Script/Set level -2.5.applescript` no seu fork. Renomeie a cópia e mantenha o carregador e verificação de versão.
2. Substituir as configurações existentes para a posição da matriz master, delta e modo relativo.

```applescript
set LEVEL_MATRIX_LIST to {{0, 0}}
set LEVEL_DB to -3
set RELATIVE_MODE to true
```

3. Mantenha `utils's runRecall("Cue:Inspector:Audio Level:Set Level.scpt")`. Para chamar outra implementação, use o caminho instalado com dois-pontos como separadores. Atualize a descrição, a dependência e as versões principais compatíveis.
4. Instale a partir da sua pasta local com o Recalls ativado. [Import](Import) a nova fonte. Um master de −10 dB deve tornar-se −13 dB após uma execução. Confirme que uma segunda execução dá −16 dB.

Escolha um nome de base único para evitar colisões de importação. Inclua uma linha no [catalog](Recalls) e um resultado de teste no [pull request](Contributing).
