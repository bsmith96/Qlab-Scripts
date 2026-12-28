# Show Logger

Abra **Iniciar.command** para escolher o projeto e iniciar o registro. Consulte o [guia de instalação e uso](Docs/Guia.md) antes de executar **Instalar.command** ou **Configurar Workspace.command**.

- **Engine** contém o gravador, as opções de exportação e os utilitários de instalação.
- **Native** contém os AppleScripts, o leitor MIDI e o emissor de marcadores.
- **Web** contém o modelo HTML dos relatórios.
- **Tests** contém os testes automatizados.
- **Docs** contém o guia completo.

Execute os exemplos do guia e os testes a partir desta pasta.

```sh
PYTHONPATH=Engine python3 -m unittest discover -s Tests
```

Para instalar a partir desta estrutura pelo Manager, use uma versão recompilada com o ManagerBackend.sh atualizado. A versão 0.1.25 original procura os arquivos na raiz.
