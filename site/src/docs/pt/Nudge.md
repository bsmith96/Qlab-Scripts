[Início](Home) · [Script reference](Scripts)

# Nudge

No QLab 5, desloque a posição de reprodução das cues selecionadas em **−10, −5, +5 ou +10 segundos**. Escolha o script correspondente em [Workspace Scripts](https://github.com/antoniondc/Qlab-Scripts/tree/master/Tools/Workspace%20Scripts/Locais). São Script Cues incorporadas ao workspace, fora do catálogo de Recalls.

Selecione os alvos e acione um Nudge. O script ignora Script Cues e pausa os alvos em execução. Em seguida, envia o comando OSC `loadActionAt` com o tempo decorrido menos o pre-wait, mais o deslocamento escolhido. Por fim, retoma os alvos que estavam em reprodução.

Use a porta local OSC 53535. O comando não fornece um código workspace. Os scripts precisam do [Utilities](Utilities).

O **Run in separate process** está desligado. Teste numa cópia de ensaio antes de mostrar o uso. Verifique a posição e o estado de reprodução dos alvos pausados e em execução, especialmente perto do início e do fim de um cue. Um comando OSC mal- sucedido poderá deixar a posição inalterada.
