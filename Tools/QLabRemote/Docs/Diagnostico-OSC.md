# Diagnóstico OSC do QLab Remote

O pacote requer Python 3.8 ou superior no Mac que executa o QLab. Não exige o Remote instalado. No Mojave, confira se a distribuição de Python escolhida suporta macOS 10.14.6.

1. Descompacte o ZIP e mantenha a pasta Engine ao lado de Diagnostico OSC.command.
2. Abra uma versão do QLab por vez. Use de preferência um workspace de teste com uma lista, um grupo, um áudio e um cart. Nenhum cue precisa estar rodando.
3. Abra Diagnostico OSC.command. Pressione Enter para continuar sem senha ou digite s para informar a senha OSC do workspace. Se houver vários workspaces, escolha pelo número.
4. No Finder, use Ir para Pasta e informe `~/QLab Remote Diagnostics`. Cada execução cria um JSON separado. Repita em cada versão e reúna os arquivos para comparação.

Alternativa pelo Terminal dentro da pasta extraída, com Python já instalado.

    python3 Engine/diagnostico.py

Use --senha para solicitar a senha e --saida para escolher a pasta. A senha não entra no relatório. O diagnóstico consulta apenas 127.0.0.1 por TCP 53000. A única mensagem com argumento é a autenticação opcional. Não dispara cues, não move o playhead e não altera a mixagem.

## Como interpretar

- ok indica resposta OSC aceita. Confira o tipo de dado, inclusive valores nulos. Não comprova que uma operação de escrita funcionaria.
- sem resposta indica espera superior a três segundos. Pode ocorrer por carga, permissões ou endereço indisponível.
- recusada ou resposta inválida exige conferir o acesso e o formato da resposta.
- sem_amostra indica ausência de item elegível. O diagnóstico usa apenas o primeiro exemplar de cada categoria.
- Coleta concluída indica que o roteiro terminou. Confira também os resultados individuais.

Os rótulos lista, cart, cue e midia substituem os endereços com UUID. O arquivo registra versões, horários, tempos, quantidades, tipos e campos conhecidos. Não inclui o conteúdo de notas, nomes, caminhos, UUIDs ou senhas. Nas versões 3 e 4 não consulta patches de áudio.
