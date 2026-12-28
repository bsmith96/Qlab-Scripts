# Registro de pré-validação

Os itens abaixo são relatos e propostas. Não representam testes concluídos nem funcionalidades disponíveis. SFX Variations fica pendente.

## Manager

- Seleção de pasta. Em Settings, abrir o painel de pastas, escolher o repositório e confirmar. Relato de erro `«class url » {} of «class ocid» id «data optr00000000008353C407000000» não entende a mensagem “path”.` Esperado que o caminho selecionado apareça sem erro. Verificar também cancelamento, espaços e acentos.
- Workspace. Exibir novos presets e atualizações na mesma lista. Conferir importar um, ignorar até a próxima leitura, proteger entre sessões e importar em lote sem incluir protegidos ou ignorados. Trocar de workspace depois da leitura deve bloquear a operação. Testar com um Recall renomeado que mantém SCRIPT_ID.

## Implementação em avaliação

Manager 0.1.23 e Utilities 1.16.0. Os relatos originais abaixo são o ponto de partida da auditoria. Para a operação atual, consulte a wiki. Foram executados testes isolados de conversão, faixas, colisões, filtros de importação, posições de restauração, níveis, nomes e números de cues. A execução nas workspaces V4 e V5 permanece pendente.

## Verificações de código

- Add Section Heading. A versão 2.4.2 instalada no domínio do usuário lê HEADING_POSITION. A observação de opção ignorada era específica ao fonte 2.4.1. Confirmar uma inserção antes, uma depois ou duas envolvendo a seleção conforme o valor. A opção comentada não define um valor.
- Move to Cut List. Testar corte e restauração com MIDI, hotkey, timecode e relógio, uma cue desarmada e um grupo reordenado. Comparar nome, número, Notes, estados e posição. Conferir que a ausência do grupo interrompe a restauração.
- AutoSave. Escopo V3 e V4. Desenvolvimento V3 e validação de ambas pendentes.
- Playhead e Devamp. Conferir que os Recalls usam o contexto correto e que trocar de workspace não altera outra sessão.

## Relatos originais e propostas por ação

GERAL
- podemos melhorar todos os recalls no caso do add cue que é um script completo, tem algumas funções que são exclusivas para o CUE_TYPE escolido. Vamos simplificar os recalls e colocar somente funções que realmente são para aquele CUE_TYPE.

ADD CUE
- se eu add uma cue list Dif de “” ele nao cria o cue na cue list desejada. Isso acontece em todos os CUE_TYPE. Por isso o CREATE_LIST_IF_MISSING ficou pendente.
    - O ADD_CUE_POPUP nao esta add a mensagem como antes, essa global nao foi unificada para todos os scripts? Temos que diferenciar popup para o user add um valor de outros que so mostram mensagens.
    - Esse tres set nao deveriam ser propiedades internas, embora estejam no global o user nao tem porque mexe-las, acredito eu. --set STORED_SELECTION to "" --set RESTORE_ORIGINAL_LIST to true --set SKIP_IF_LIST_EXISTS to true
    - Uma questão para melhorar o nome do cue especificamente para fades. Acho que isso pode ser = true sempre. Esse é o meu layout de nome de fade. “Q001 - FadeOut FadeIn FadeStop - AÇÃO - *Deixa*” dependendo do tipo de fade ficaria: FadeOut and Stop or FadeIn and Stop or FadeIn or FadeOut. Editando somente o trecho dos nomes que precisam ser editados.
    - O que seria exatamente o RELATIVE_MODE? Ele nao é a mesma coisa que USE_DIRECT_SELECTION_TARGET? Atualmente no fade ele nao muda nada. Mas o FADE_MODE funciona perfeitamente.
    - Acho que o FADE_POPUP pode evoluir para conseguir configurar qualquer tipo de fade via dialog. Tlz ter duas opções simples e avançado, uma so para definir o duration e outra que definisse todas as propiedades que ja controlamos no fade.
    - Precisamos add um novo global no add cue. Na v5 existe um checkbox “skip if disarmed” na propriedade do cue. Devemos poder altera-la via script.

Apply Cue Template
    - Uma pequena modficação. Quando o popup aparece ele ja deve estar previamente selecionado na primeira opção da lista. Mesma coisa para o popup do routing
    - O que exatamente o set TEMPLATE_LIST_NAME faz?


Audio Convert
- Vamos aprimorar esse script. Seria legal aparecer um popup para escolher on the fly as configs da conversão como o formato a ser convertido. Seria muito bom por default manter sample rate e bit depth em auto, sempre utilizar o mesmo que o source. 
- Fazer um modo de automatico para escolher o melhor decoding para o momento. Dar preferência para o afconvert
- Ao invés de dedicar somente a audio podemos ampliar para todos os formatos que ambas as engines aceitam. Seria muito bom converter video ou extrair  somente o audio do video ou split audio e video e outras medias dentro dos pacotes como MKV,MP4…(SRT…) Podemos chamar de Media Convert.

Level Normalize
- Esse script usa o Audio Convert para funcionar com formatos que o r128x-cli nao consegue decodificar. Precisamos fazer um jeito dele analisar sem converter e substituir a media da workspace. Caso o script precise realmente converter, deixe a copia dentro da pasta da workspace e consulte essa copia e escreve sua analise no arquivo original
- Acho que devemos padronizar os notes. Para usar :: em var notes. Ex: 
LUFS:: -20,0 / Adjust:: -4,0

Set Level
- Precisamos melhorar a UI do script. No popup para colocar o delta or relative number o txt precisa refletir a config que o script está
- Podemos esperar um keybind especial para definir em qualquer modo (somente pela escrita) se é relativo ou absoluto. Ex absoluto -> !-10 ex relativo -> @-10
- O script poderia funcionar tambem em cues que ref outros cues e que nao contem as configs de levels. Exemplo. Se eu executar o setlevel em um start cue espero que que o target (audio, video or fade) seja alterado para o volume solicitado.

QLab Multi Toggle
- É preciso verificar se em MULTITOGGLE_POPUP aceita valores específicos do qnumber ex: 021,022,Teste3,Q93,AMB_399….

Re-Target Files
- Ao usar o Replace file se espera que o arquivo escolhido seja copiado antes para dentro da workspace do projeto e dai faz o target. Importante se houver arquivos com o mesmo nome dentro da worksapce nao substitui-los criar uma variável no nome.


SPLIT selected Audio Cue at waveform cursor
- Ele nao está funcionando da forma que deveria. O que deve acontecer é: mover o end marker para onde o split estava, criar uma copia do audio, mover o end marker para o final do audio e o start marker do audio copiado vai começar exatamente onde split estava.

Trim Audio Silence
- Antes dele executar é preciso mostrar um popup de confirmação que x audios vão ser analisados. em uma versão bem antiga ele fazia isso, porem para avisar que o volume pode ficar bem alto momentaneamente.

AutoSave
- Vamos deixar dedicado esse script para versão 4 e 3 que nao tem um autosave nativo. Depois vamos desenvolver e validar esse script.


Save New Version
- Qual a real necessidade desse script se ja temos o save as? Vale manter ele na suite? Qual seu diferencial?


A pasta SFX Variations nao foi validade e nem verificada, deixe como pendente.


Inspeção	 mais delicada e completa
Cue Adjust Selection
- Parece que ele nao faz absolutamente nada


Clean or Reset Cue Name
- Parece que ele nao faz absolutamente nada, ele nao foi absorvido pelo Sanitize Q Name?

QLab Time & Loops Multi Toggle
- Preciso entender o propósito dess script.

Bundle & organize
- Temos que entender o que acontece nesse script. Esparava ter algumas globais para configrura-lo.

## Notas para triagem

- RELATIVE_MODE define soma ao nível existente ou atribuição absoluta no Set Level. USE_DIRECT_SELECTION_TARGET escolhe a cue selecionada ou o alvo dela. Para Fade a configuração específica é FADE_MODE.
- TARGET_LIST_NAME identifica a lista com o Memo Output channel count e o grupo TEMPLATE_GROUP_NAME. O seletor mostra o caminho dos modelos nos subgrupos.
- Save New Version automatiza a numeração major, minor e de teste com base no nome do projeto. Sugestão de manter como opção para equipes que usam essa convenção.
- Clean or Reset Cue Name compara o nome atual com o padrão, limpa caracteres e pode recuperar o nome padrão. Sanitize Q Name remove extensões e oferece renumeração. Os objetivos se sobrepõem parcialmente. Testar com nomes que exigem alteração antes de unificar.
- Cue Adjust Selection trabalha em lote com níveis, mídia, nomes, notas, tempos e MIDI. Conferir seleção, diálogo e efeito em uma única propriedade de cada vez.
- QLab Time & Loops Multi Toggle controla parâmetros de repetição, velocidade, pitch e tempo em seleção. Conferir a propriedade escolhida no Recall.
- Bundle & organize declara pastas e listas como propriedades do fonte da ação. Não presumir que sejam parâmetros públicos do Recall.
- O instalador mantém arquivos retirados da distribuição que já estejam instalados. Verificar AutoSave em uma instalação V5 preexistente separadamente. Nenhuma remoção da biblioteca instalada foi feita.
