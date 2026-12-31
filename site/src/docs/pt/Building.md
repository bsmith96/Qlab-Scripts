[Início](Home)  ›  [Índice](Contents)

# 🏗️ Compilar e testar o Manager

Compila o Manager da pasta de origem abaixo. Use um novo caminho de saída. A interface requer o dicionário QLab 5 no `/Applications/QLab.app`.

A partir da raiz do repositório, inspecione `Build.sh` e execute os comandos relevantes.

```sh
cd "Tools/QLab Advanced Scripts Manager 0.1.20/Source"
bash Tests/settings-and-git.sh
bash Tests/source-and-templates.sh
bash Tests/partial-compilation.sh
bash Build.sh
```

| Arquivo | Responsabilidade |
| --- | --- |
| Principal Manager AppleScript | Interface AppKit, preferências, revisões e edições workspace |
| `ManagerBackend.sh` | Obter, instantâneo, palco, comparar, aplicar, desinstalar e retroceder |
| `ImportNotes.applescript` | Leia metadados através do Utilities e retorne linhas para o Manager |
| `Build.sh` | Reúna o aplicativo e os recursos |

Use os scripts de teste para validação da tabela. Verifique o aplicativo real separadamente contra um workspace descartável. Verifique se a infraestrutura empacotada corresponde à fonte revisada.
