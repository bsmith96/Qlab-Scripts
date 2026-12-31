[Início](Home) · [Scripts](Scripts) · [Compatibilidade](Compatibility)

# Media Convert

QLab 4 e 5 · Edit Mode · Utilities 1.16.0 · Python 3 · MediaTools.py

O Media Convert Recall usa `SEPARATE_PROCESS = false`.

Salve o workspace e selecione cues Audio ou Video. Execute **Media Convert**. O Recall abre as opções quando `MEDIA_POPUP` está definido como true. Escolha uma operação e um formato compatível. A conversão substitui automaticamente o arquivo de destino da cue selecionada. Mantenha uma cópia de segurança do projeto.

| MEDIA_MODE | Resultado |
| --- | --- |
| AUTO | Converta conforme o tipo da cue. Os formatos automáticos são WAV e MOV. |
| AUDIO | Substitua o arquivo de destino da cue Audio. |
| VIDEO | Substitua o arquivo de destino da cue Video e inclua o áudio quando disponível. |
| EXTRACT_AUDIO | Crie uma cue Audio para cada faixa de áudio. |
| EXTRACT_VIDEO | Crie uma cue Video sem som para cada faixa de vídeo. |
| EXTRACT_SUBTITLES | Exporte as faixas de legenda compatíveis. Cada Memo indica o caminho do arquivo exportado. |
| DEMUX | Exporte separadamente áudio, vídeo e legendas. A ferramenta recodifica a mídia. |

A extração preserva o alvo da cue. O Subtítulo Memos não exibe legendas cronometradas. Teste os codecs resultantes no Mac de reprodução. As faixas não suportadas podem interromper uma exportação e os arquivos já escritos permanecem disponíveis.

## Motores e arquivos

`PREFERRED_TOOL` aceita `"auto"`, `"afconvert"` ou `"ffmpeg"`. Conversão de áudio automática tenta afconvert primeiro. Instale FFmpeg e FFprobe para vídeo, extração e retrocesso. Saídas de áudio comuns incluem WAV, AIFF, FLAC, ALAC, AAC e MP3. As opções de vídeo incluem MOV, MP4, MKV e WebM.

O padrão `SAMPLE_RATE` e `BIT_DEPTH` para `"auto"`. A precisão do código-fonte é usada quando é reportada e suportada. O padrão desconhecido de precisão PCM é de 24 bits. Os codecs perdidos têm suas próprias restrições.

A ferramenta usa as pastas de áudio e vídeo do projeto. Ele reutiliza arquivos idênticos e números de nomes de arquivos conflitantes. Para executar o conjunto sem acompanhamento `MEDIA_POPUP` para false e atribuir o modo, formato e motor no Recall.
