[Scripts](Scripts)

# Marker Tools

Selecione uma cue com divisões e execute o Recall Marker Tools. Exporte um CSV para um novo arquivo antes de substituir, deslocar ou limpar marcadores. Reveja a operação antes de confirmar.

```csv
ms,playCount
1000,1
3500,2
```

Use até 2.000 posições em milissegundos, positivas, em ordem estritamente crescente e dentro dos limites da cue. Use um inteiro positivo para o número de reproduções ou -1 para repetição infinita. O CSV armazena apenas posições e contagens.

Markers to Memos cria uma linha do tempo desarmada para referência. Beat Grid abre Devamp Beat Grid. As operações CSV requerem Utilities 1.18.0+, ShowControl.py e Python 3.
