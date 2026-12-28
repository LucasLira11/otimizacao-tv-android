# Como deixar a sua TV mais rápida e sem propaganda

Tutorial passo a passo. Funciona com **computador Windows** ou **Mac**, e com TVs **TCL** (Android TV ou Google TV) e outras TVs Android.

⏱️ **Tempo:** uns 20 minutos.

✅ **É seguro:** nada é apagado de verdade. Os apps só são **desativados** e dá para desfazer tudo (veja o fim deste tutorial).

**O que vai mudar na TV:**
- ⚡ fica mais rápida (menos travamento)
- 🧹 apps inúteis e de propaganda desativados
- ▶️ **YouTube sem anúncios** (com o logo do YouTube)
- 🛡️ bloqueio de propagandas e rastreadores

**Você vai precisar de:**
- a TV e o controle remoto
- um computador (Windows ou Mac) **ligado no mesmo Wi-Fi da TV**
- esta pasta, já descompactada no computador

---

## PARTE 1 — Na TV, com o controle

### 1.1 Ativar o "modo desenvolvedor"

1. Abra as **Configurações** (ícone de engrenagem ⚙️ no canto de cima da tela).
2. Vá até a tela **Sobre**:
   - **Google TV** (tela inicial com abas *Para você*, *Filmes*, *Apps*): **Sistema → Sobre**
   - **Android TV** (tela inicial com fileiras de apps): **Preferências do dispositivo → Sobre**
3. Desça até o item **Build** (pode aparecer como *"Build do SO Android TV"*). Ele costuma ser **o último da lista**.
4. Com ele selecionado, aperte o botão **OK do controle 7 vezes**, devagar.
5. Vai aparecer: **"Agora você é um desenvolvedor!"** 🎉

> ⚠️ Se aparecer uma **tela colorida**, você clicou em **"Versão do Android"** por engano. Não estraga nada! Aperte **Voltar** e clique no **Build**, que fica mais abaixo.

### 1.2 Ligar a "Depuração USB"

1. Aperte **Voltar** uma vez.
2. Agora aparece um item novo: **Opções do desenvolvedor**. Entre nele.
   - Google TV: **Configurações → Sistema → Opções do desenvolvedor**
   - Android TV: **Configurações → Preferências do dispositivo → Opções do desenvolvedor**
3. Ligue **Depuração USB** e confirme com **OK**.

### 1.3 Anotar o número da TV na rede (IP)

1. Vá em **Configurações → Rede e Internet**.
2. Clique no nome do seu **Wi-Fi** (o que diz "Conectado").
3. Anote o **Endereço IP**. É algo parecido com `192.168.0.25`.

📝 Meu IP: ______________________

### 1.4 Conferir a data e hora

Em **Configurações → Sistema → Data e hora** (no Android TV: **Preferências do dispositivo → Data e hora**), veja se a data está **certa**. Se não estiver, ligue **"Data e hora automáticas"**.

> Isso é importante: com a data errada, o YouTube e outros apps **não conectam**.

---

## PARTE 2 — No computador

Escolha o seu computador:

### 🪟 Se for Windows

1. Abra esta pasta e dê **dois cliques** em **`INICIAR-WINDOWS.bat`**.
2. Se aparecer uma tela azul **"O Windows protegeu o computador"**:
   clique em **Mais informações** → **Executar assim mesmo**.
3. Se aparecer um aviso do **Firewall do Windows** sobre o "adb": clique em **Permitir**.
4. Uma janela preta vai abrir com o assistente. Vá para a **PARTE 3**.

### 🍎 Se for Mac

1. Abra esta pasta no **Finder**.
2. Clique com o **botão direito** (ou Control + clique) em **`INICIAR-MAC.command`** → **Abrir** → **Abrir**.
3. **Se o Mac não deixar abrir** ("não pode ser aberto porque é de um desenvolvedor não identificado"):
   - Vá em **Ajustes do Sistema → Privacidade e Segurança**, desça até o fim e clique em **Abrir Mesmo Assim**.
   - **Ou**, sem mexer em ajuste nenhum: abra o app **Terminal** (aperte ⌘ Espaço e digite *Terminal*), digite `bash ` (com um espaço no fim), **arraste** o arquivo `INICIAR-MAC.command` para dentro da janela do Terminal e aperte **Enter**.
4. Se aparecer **"Permitir que o Terminal encontre dispositivos na rede local?"**: clique em **Permitir**. (Sem isso o computador não acha a TV.)
5. Vá para a **PARTE 3**.

---

## PARTE 3 — Seguir o assistente

O assistente faz tudo sozinho e só pergunta o necessário. Responda digitando **`s`** (sim) ou **`n`** (não) e apertando **Enter**.

1. **Digite o IP da TV** que você anotou e aperte Enter.
2. 👀 **OLHE A TV!** Vai aparecer **"Permitir depuração USB?"**.
   Use o controle para **marcar "Sempre permitir deste computador"** e aperte **OK**.
3. Depois ele vai, um passo de cada vez:

| Passo | O que ele faz | Você responde |
|---|---|---|
| Conhecer a TV | Mostra o modelo e salva um **backup** da lista de apps | nada |
| Data e hora | Corrige se estiver errada | nada |
| Animações | Deixa a TV mais rápida | nada |
| Apps inúteis | Mostra a lista de apps que ninguém usa (relatórios, jogos, impressão, rastreamento) | **s** para desativar |
| Streaming | Pergunta **"Você usa o Netflix?"**, **"Você usa o Globoplay?"**... | **s** se usa (fica), **n** se não usa (é desativado) |
| YouTube sem anúncios | Instala o YouTube sem propaganda | **s** |
| Bloqueio de propaganda | Ativa o AdGuard e **testa a internet**. Se der problema, ele desliga sozinho | **s** |
| Reiniciar | Reinicia a TV | nada |

> Se ele disser **"Não conectou"**: confira se a TV está ligada, se o IP está certo e se o computador está no mesmo Wi-Fi. Responda **s** para tentar de novo.

---

## PARTE 4 — Depois que a TV reiniciar (com o controle)

1. **Abra o app TizenTube** (ele aparece com o logo do YouTube) e **entre na sua conta**.
   - Na TV vai aparecer um **código**. No celular, abra **yt.be/activate** e digite o código.
2. **Só no Google TV — tela inicial mais limpa e rápida:**
   **Configurações → Contas e login →** sua conta → ligue **"Modo somente apps"**.
   (Tira as sugestões e propagandas da tela inicial. Dá para desligar depois.)
3. **Por segurança**, desligue a **Depuração USB**:
   **Opções do desenvolvedor → Depuração USB → desligar.**

**Pronto! 🎉**

### Dicas para a TV continuar rápida
- **Reinicie a TV 1 vez por semana** (ou tire da tomada por 30 segundos). Muitas TVs só "dormem" quando você desliga no controle.
- Mantenha os apps atualizados: **Play Store → seu perfil → Gerenciar apps → Atualizar tudo**.
- Desinstale apps que você não usa. Pouco espaço livre deixa a TV lenta.

---

## Deu problema?

| O que aconteceu | O que fazer |
|---|---|
| O YouTube (TizenTube) mostra **"Can't connect right now"** ou **"JSDelivr is not reachable"** | Quase sempre é a **data da TV errada**. Acerte em Configurações → Sistema → Data e hora. Se continuar, rode o assistente de novo e responda **n** no bloqueio de propaganda |
| O aviso **"Permitir depuração USB?"** não apareceu na TV | Aperte **Home** no controle e rode o assistente de novo. Ou desligue e ligue a Depuração USB |
| "Não conectou" | TV ligada? IP certo? Mesmo Wi-Fi? No Mac: Ajustes do Sistema → Privacidade e Segurança → **Rede Local** → Terminal **ligado** |
| Algum app parou de funcionar | Desfaça (abaixo) |
| O assistente disse que a TV **não roda o APK** | A TV é de outro tipo (arm64). Baixe a versão "arm64" em github.com/reisxd/TizenTubeCobalt/releases e instale com o assistente (coloque o arquivo na pasta `apk`) |

📄 O assistente salva um **relatório** nesta pasta (`relatorio-....txt`). Se precisar de ajuda, mande esse arquivo para quem está te ajudando.

---

## Desfazer tudo

O assistente salvou um backup na pasta **`backup`**. Antes de desfazer, a TV precisa estar com a **Depuração USB ligada** e conectada:

- **Windows:** `powershell -ExecutionPolicy Bypass -File .\scripts\conectar.ps1 -Ip IP-DA-TV`
- **Mac:** `bash scripts-mac/conectar.sh IP-DA-TV`

Depois:

- **Windows:** abra o PowerShell nesta pasta e rode:
  `powershell -ExecutionPolicy Bypass -File .\scripts\restaurar.ps1 -Backup .\backup\NOME-DO-ARQUIVO.txt`
- **Mac:** no Terminal, nesta pasta:
  `bash scripts-mac/restaurar.sh backup/NOME-DO-ARQUIVO.txt`

Ele pergunta, app por app, quais você quer **reativar**.

**Último recurso:** a restauração de fábrica da TV (Configurações → Sistema → Redefinir) volta tudo como saiu da loja, mas apaga contas e apps instalados.
