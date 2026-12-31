[Início](Home)  ›  [Índice](Contents)

# 🔄 QLab Exchange

**0.2 · Conversão experimental ** · Use Python 3.8+ e a pasta `QLabExchange` autônoma. O Manager não instala esta ferramenta.

Abra o `Converter.command` no macOS. Escolha uma fonte e uma base nativa workspace para a versão de destino. Para uma saída explícita, execute na pasta conversora.

```sh
python3 convert.py "Show.qlab5" "Base.qlab4" "Show converted.qlab4"
```

Use um novo destino. O resultado herda a identidade, patches, modelos e configuração de rede da base workspace. A mídia permanece externa. Inclua o grupo representativo, o fade e o cue de áudios na base.

Abra a cópia offline. Verifique alvos diretos, IDs literais em scripts ou OSC, roteamento, efeitos e comportamento do grupo. Uma conversão estrutural não prova a equivalência de reprodução. Veja o [converter source](https://github.com/antoniondc/Qlab-Scripts/tree/master/QLabExchange).
