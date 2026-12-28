# Otimização de TVs Android (sem root)

Guias passo a passo e scripts de PowerShell para deixar **TV Boxes e Smart TVs com Android TV / Google TV** mais rápidas e limpas, **sem root e sem abrir o aparelho**, tudo pelo Wi-Fi a partir de um PC com Windows.

| Aparelho | Guia |
|---|---|
| **Xiaomi Mi Box 3** (MDZ-16-AB, Android 9) | [docs/mibox3](docs/mibox3/README.md) |
| **TVs TCL** (Android TV / Google TV) | [docs/tcl](docs/tcl/README.md) |

## O que dá para fazer

- ⚡ Encurtar as animações (a interface fica mais ágil)
- 🧹 Remover bloatware, rastreadores e apps inúteis (com volta garantida)
- 🏠 Trocar para um launcher leve e limpo (Projectivy)
- ▶️ YouTube sem anúncios com o **TizenTube Cobalt** (com banner do YouTube, opcional)
- 🛡️ Bloquear anúncios e rastreadores por DNS (AdGuard)
- 🖼️ Protetor de tela com fotos bonitas e papéis de parede escuros

## 🚀 Jeito mais fácil (para qualquer pessoa)

Abra o **[COMECE-AQUI](COMECE-AQUI.md)** (ou o `COMECE-AQUI.html` no navegador) e siga. Um **assistente guiado** faz tudo com perguntas de sim/não:

- **Windows:** dois cliques em `INICIAR-WINDOWS.bat`
- **Mac:** botão direito em `INICIAR-MAC.command` → Abrir

Ele baixa o ADB sozinho, corrige a data da TV, acelera as animações, desativa apps inúteis (perguntando), instala o YouTube sem anúncios (se o APK estiver na pasta `apk/`), ativa o AdGuard DNS testando a internet e salva backup + relatório.

## Por onde começar (modo manual, passo a passo)

1. **[Preparar o PC e conectar o ADB](docs/00-preparar-pc-e-adb.md)** — vale para qualquer aparelho.
2. Siga o guia do seu aparelho (tabela acima).
3. Deu problema? Veja **[Solução de problemas](docs/solucao-de-problemas.md)**.
4. Quer desfazer algo? Veja **[Restaurar](docs/restaurar.md)**.

Guias extras:
- [YouTube sem anúncios (TizenTube)](docs/youtube-sem-anuncios.md)
- [Bloqueio de anúncios por DNS](docs/dns-bloqueio-de-anuncios.md)

## Estrutura do repositório

```
docs/                     Guias em português
  00-preparar-pc-e-adb.md
  mibox3/                 Guia da Mi Box 3
  tcl/                    Guia das TVs TCL
COMECE-AQUI.md / .html    Tutorial simples para leigos (Windows e Mac)
INICIAR-WINDOWS.bat       Assistente guiado (Windows)
INICIAR-MAC.command       Assistente guiado (Mac)
apk/                      Coloque aqui o APK do TizenTube (nao vai para o Git)
scripts/                  Scripts de PowerShell (Windows)
scripts-mac/              Os mesmos scripts para macOS (bash)
assets/banners/           Banner e ícone do YouTube para o launcher
assets/papeis-de-parede/  5 papéis de parede escuros (1920x1080)
ferramentas/              Script para aplicar o banner num APK (Linux/WSL)
```

## Regras de segurança (leia antes)

- **Nada aqui precisa de root.** Remover com `pm uninstall --user 0` só esconde o app do usuário; ele continua no sistema e volta com um comando (veja [Restaurar](docs/restaurar.md)) ou com uma restauração de fábrica.
- **Nunca remova** launcher, configurações (`tv.settings`), `setupwraith`, `gms`, `gsf`, `vending` (Play Store), teclado, WebView, serviço do controle remoto nem pacotes de hardware (`droidlogic`, `mediatek`, `mstar`, `tcl.tvinput` e afins).
- Antes de remover qualquer coisa, **salve a lista de pacotes** (os scripts já fazem isso).
- Baixe APKs **só de fontes oficiais** (GitHub do projeto, site oficial, APKMirror).
- Ao terminar, **desligue a Depuração USB** — ligada, qualquer aparelho da rede pode mandar comandos para a TV.
- Conteúdo pago (Viki Pass, Kocowa+, Paramount+, Telecine etc.) se usa **assinando**. Este repositório não ensina a burlar assinaturas.

## Aviso

Feito para uso pessoal, sem garantias. Use por sua conta e risco. Nomes de apps e marcas pertencem aos seus donos; este projeto não tem ligação com Xiaomi, TCL, Google ou YouTube.
