[Início](Home)  ›  [Índice](Contents)

# 🤝 Contribuir com o QLab Advanced Scripts

Um erro reprodutível, uma predefinição útil ou um exemplo mais claro é uma boa primeira contribuição. [Open an issue](https://github.com/antoniondc/Qlab-Scripts/issues/new) com o nome do script, versões, seleção, passos, resultado esperado e comportamento real. Remova dados de apresentação privados.

## Testar um fork

1. [Crie um fork do repositório](https://github.com/antoniondc/Qlab-Scripts/fork). Clone seu fork, crie um ramo e mude um comportamento.

```sh
git clone https://github.com/YOUR-USERNAME/Qlab-Scripts.git
cd Qlab-Scripts
git switch -c recall/master-minus-three
```

2. Siga o [Criar um Recall](Creating-a-Recall) ou [Primeiro script](First-Script). No Manager, escolha o **Local Folder** para testar as alterações não comprometidas. Para uma ramificação publicada, escolha o GitHub, insira o seu fork URL, atualize e selecione o branch.
3. Reveja `git diff` e `git status`. Só estacione os arquivos pretendidos. Persista e empurre o seu branch para o seu fork.
4. [Open a pull request](https://github.com/antoniondc/Qlab-Scripts/compare) contra o projeto. Inclua a mudança de comportamento, majors afetados, dependências, [tests](Testing), riscos e alterações de documentação.

O Wiki tem um histórico Git separado. Anexar o Markdown proposto ou vincular um problema de documentação do código PR. Preservar a atribuição original e seguir o [coding standards](Coding-Standards).
