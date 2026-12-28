# Comparar AppleScripts V4 e V5

Na raiz do repositório, com Python 3.8 ou superior, execute

```sh
python3 Tools/Compare/compare.py
python3 Tools/Compare/compare.py --diff
python3 -B Tools/Compare/test_compare.py
```

A ferramenta lê Scripts/V4 e Scripts/V5 pelo caminho relativo e lista arquivos sem par.
Use `--scripts /caminho/Scripts` para comparar outra árvore. Nenhum script é executado ou alterado.

A comparação textual aceita UTF-8 e UTF-16 com BOM. Ignora linhas vazias, comentários de linha isolados, recuos e referências de versão reconhecidas em application id, QLAB_COMPATIBILITY e beginExecution. O diff numera as linhas filtradas. Uma diferença pode ser intencional. Revise o original antes de editar, especialmente strings multilinha e comentários em bloco.
