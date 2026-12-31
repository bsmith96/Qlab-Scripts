# Ferramentas para QLab 4.7

## Instalação pelo Manager 0.1.28

1. Feche o Manager antigo e pare gravações e monitores antes de atualizar. Faça uma cópia do projeto de teste.
2. Mescle as pastas Scripts e Tools do pacote com as do repositório local. Preserve os demais arquivos do repositório.
3. Abra o Manager 0.1.28, selecione Local Folder e a raiz do repositório. Selecione QLab 4 e inclua Recall Scripts em Install / Update. Confira o plano e aplique.
4. Em Workspace, faça Scan na cópia do projeto em Edit Mode. Importe os novos Recalls e revise os já existentes antes de trocar o código. Preserve as opções locais, os rótulos de MARK e os identificadores de workspace personalizados. Os antigos Status e Stop do Cue Expiration e os Recalls vinculados do Logger podem conter uma referência fixa à V5.

## Ensaio na VM

- **Devamp Beat Grid**. Duplique um Audio ou Video, descarregue a cópia, ajuste Rate para 1 e Start Time para zero. Use um cue sem slices ou repetições. Em Manual, informe 120 BPM e quatro tempos por corte. Com início em zero, confira se o primeiro corte aparece em dois segundos. Em outra cópia, confira a estimativa automática antes de aplicar.
- **Marker Tools**. Exporte os slices para um novo CSV com as colunas ms e playCount. Em outra cópia, importe o CSV e confira tempos e repetições. Teste Offset e Markers to Memos em Edit Mode. A timeline é criada desarmada.
- **Cue Expiration**. Abra só o workspace de teste. Use uma lista chamada Script Files. Marque nas notas de um cue com alvo a linha EXP:: TRUE. No Recall Update Cue Expiration, use inicialmente set EXP_MOVE_PLAYHEAD to false. Execute Update, confira EXP.CONFIG e Status. Autorize Automação para o monitor se o macOS pedir. Com o playhead no cue marcado, observe o alvo em execução e depois parado. Confira Status e Stop. Só depois habilite o movimento e rode Update novamente. O monitor consulta o estado a cada 250 ms e usa uma janela de 450 ms antes do fim. Uma interrupção manual próxima do fim pode parecer um término natural. A mudança de playhead não dispara GO. Refaça Update quando mudar alvos, notas ou estrutura.
- **Show Logger**. Habilite acesso OSC local de leitura no QLab 4.7 pela porta TCP 53000. Use Start, Status, Marker, Stop e Report. Em Edit Mode teste Create Marks. Confira o relatório e o histórico. A V4 compara consultas de cues ativos ou pausados, com intervalo nominal de 250 ms, sem reproduzir eventos GO. Os inícios e fins são estimativas. Cues curtos e reinícios entre consultas podem passar despercebidos. Use MARKs explícitos para pontos importantes. O relógio da sessão e as marcas de operador independem dessa amostragem.

## Limites

Main Volume permanece na V5. A API OSC documentada da V4 não expõe o mesmo controle do master ao vivo do patch. O pacote não altera os níveis dos cues como substituição.

Referência técnica do fabricante em [QLab 4 OSC Dictionary](https://qlab.app/docs/v4/scripting/osc-dictionary-v4/).
