[Início](Home) · [Scripts](Scripts) · [Compatibilidade](Compatibility)

# Cue Expiration

QLab 5 · pacote de integração 1.4.3

O Manager 0.1.25 instala exp-engine.pl e exp-monitor.pl em V5/Tools com as ações e os Recalls. Escreva EXP:: TRUE/FALSE nas notas e execute Update Cue Expiration em Edit Mode. O Memo de configuração é EXP.CONFIG. O monitor acompanha a posição na lista atual e o alvo. Os Recalls Stop e Status exigem um único workspace. Configure o acesso autorizado ao OSC local pela porta TCP 53000. Preserve as restrições de acesso remoto.

Teste Panic, Stop, Reset, sequências e reconexões no ensaio. O avanço não é atômico e uma parada individual perto do fim pode parecer o término natural. Use o modo de diagnóstico EXP_MOVE_PLAYHEAD false para observar sem mover o cursor.

## Primeiro ensaio

Na atualização Recall, substitua o `set EXP_MOVE_PLAYHEAD to true` padrão pelo `set EXP_MOVE_PLAYHEAD to false`. Execute a atualização em um workspace duplicado. Use o status de expiração do Cue para verificar o monitor, então Cue Expiration Stop e verifique o resultado com o status. Teste o avanço real separadamente.

A ação Atualizar declara 1.4.0 e o Monitor declara 0.2.1. Mantenha ambos os arquivos Perl ao lado das ferramentas V5.
