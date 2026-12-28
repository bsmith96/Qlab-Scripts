# Ensaio A/B com QLab 5

Use uma cópia idêntica da workspace em cada Mac, com a mesma lista, mídias e identificadores. Abra só essa workspace em cada um. Use uma rede privada com OSC TCP 53000 permitido, sem desafio de senha. Use um único coordenador com acesso aos dois Macs, de preferência independente de A. O perfil fica apenas nele.

1. Confira o Memo Output channel count em Script Files. Para seis saídas, use 6. Cada patch gerenciado precisa ter essa quantidade. Confira o destino real de cada canal na mesa para Dante, USB, MADI ou analógico. Cada Mac precisa ter um caminho próprio até o destino.
2. Execute Iniciar.command no Mac A, informe o IP de B e copie os dois UUIDs na aba Redundância. Confira a ordem, o cursor e a reprodução. A diferença de tempo é uma estimativa entre consultas. A comparação não valida o conteúdo dos arquivos.
3. Na pasta deste guia, substitua os argumentos de exemplo e consulte o estado.

```sh
python3 redundancia.py IP_A IP_B UUID_WORKSPACE UUID_LISTA status
```

Troque o último argumento conforme a operação.

- **alinhar-B** posiciona B como A com os dois parados.
- **preparar** exige os dois parados. Confira os mutes e overrides normais em ambas as máquinas. Digite PREPARAR para gravá-los em ~/Library/Application Support/QLab AB/UUID_WORKSPACE.json e silenciar B. A captura é exclusiva. Para trocar de perfil, pare o show, restaure e confira manualmente os estados originais e arquive o JSON anterior.
- **go** envia GO aos dois após comparar o estado. Confira o avanço antes do próximo disparo. Uma falha parcial pode deixar apenas um Mac tocando. Nunca repita às cegas.
- **B** ou **A** silencia o outro lado, verifica a leitura e restaura o perfil escolhido. Pode haver silêncio durante a troca. Se ocorrer erro, confira os dois lados antes de prosseguir.
- **assumir-B-isolado** só deve ser usado após verificar presencialmente que A parou de emitir e B está na cena certa. Perder a rede não comprova que A parou. Digite A ISOLADO. Mantenha A fora da saída até conferir seus mutes e realinhar os dois.

## Limites do ensaio

A troca atua nos mutes de áudio e nos overrides globais configurados para MIDI, MSC, SysEx, rede externa, timecode e DMX. Teste os destinos separadamente com a saída de programa isolada. Confira também scripts e emissores externos que possam continuar enviando comandos. A contagem de stages serve para monitorar vídeo. A projeção precisa de seleção independente.

O software não reconecta uma interface perdida, não troca cabos e não garante sincronismo de amostras ou continuidade sem interrupção. Ensaie a troca nos dois sentidos, divergência de cursor, perda de rede e retorno de A antes de considerar uso em espetáculo.

## Manager A/B

Abra Backup B → Configuração A/B no QLab Remote.app com a engine iniciada. A simulação inicial exibe um exemplo fixo sem consultar as máquinas. Os testes automatizados em Tools/Tests/test_remote_manager.py usam dados fictícios para testar troca e reversão.

Informe IPs, UUIDs e nome do patch em B. O navegador guarda os campos. Desmarcar Simulação e clicar em Monitorar inicia leituras periódicas. O painel compara as máquinas enquanto a página estiver ativa e tenta ler novamente após uma falha. Não copia mídias, não substitui workspaces e não move o cursor automaticamente. Use o procedimento alinhar-B para reposicionar o backup parado.

### Preparar o áudio do backup

Em B, mantenha somente a workspace de backup aberta, em Edit Mode e com a reprodução parada. Faça uma cópia da workspace antes do ensaio. Use Prévia de patches e confira o nome e a quantidade de mudanças. A prévia percorre Audio, Video, Mic e Camera nas listas, carts e grupos retornados pelo QLab. Preserva saídas NDI especiais e cues sem patch. O destino precisa corresponder à contagem do Memo. A troca afeta o patch de áudio, preservando o arquivo alvo da mídia.

Aplicar em B exige digitar APLICAR B e revalida a prévia. O Manager registra os IDs anteriores em ~/Library/Application Support/QLab AB antes de escrever, verifica cada retorno e tenta desfazer mudanças se houver falha. Se perder a conexão, confirme manualmente o resultado com o registro antes de prosseguir. A operação não é atômica. Confira níveis e roteamento antes de preparar os perfis A/B.
