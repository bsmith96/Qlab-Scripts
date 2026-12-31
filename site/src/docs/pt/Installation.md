[Início](Home)  ›  [Índice](Contents)

# 📥 Instalar a suíte

Abra `Tools/QLab Advanced Scripts Manager 0.1.25.app` ou [compile o Manager](Building). Selecione a versão principal do QLab em que os scripts serão executados. As duas versões compartilham a pasta de instalação.

![Settings do Manager com QLab 5 detectado e fontes dos Recalls ativadas](/Imagens/Screenshots/settings.svg)

## Antes de instalar

Use um Mac com QLab, Script Editor e as ferramentas de linha de comando do macOS exigidas pelo pacote. A instalação via GitHub usa Git e a compilação usa `osacompile`. Confira se a licença do QLab inclui Script Cue. Conceda a permissão Automation apenas a aplicativos confiáveis que precisem controlar o QLab.

1. Abra o Manager incluído no [projeto](https://github.com/antoniondc/Qlab-Scripts) e acesse **Settings**.
2. Para usar um repositório, selecione **GitHub**, atualize e escolha uma branch ou tag. Para uma cópia local ou um arquivo extraído, selecione **Local Folder** e indique a raiz do repositório ou a pasta `Scripts`. A instalação local inclui alterações ainda sem commit.
3. Confira **Package version**. Se a detecção automática escolher a versão errada, desative-a. Ative **Include Recall Scripts**.
4. Selecione **Overview → Install / Update**. Leia o [plano de atualização](Update-Plan). Resolva as dependências ausentes antes de aceitar uma instalação parcial.
5. Escolha **Apply Reviewed Update → Apply**. Aguarde o fim da atualização antes de executar scripts. Confira o resultado em **Refresh status**.

No Finder, escolha **Go → Go to Folder** e digite `~/Library/Script Libraries/Qlab/`. Procure `Applescript Utilities.scpt`, `Cue/Add Cue.scpt` e `Recall Script/Add Cue - Fade Out.applescript`. Depois, [importe os Recalls no workspace](Import).

O instalador antigo aparece como **Legacy**. Use o Manager para instalar ou atualizar os scripts. Baixar o pacote de scripts não atualiza o próprio Manager.
