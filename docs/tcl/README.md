# TVs TCL (Android TV / Google TV)

Guia para deixar uma TV TCL **mais rápida, mais limpa** e com **YouTube sem anúncios**, sem root.

> ⚠️ **Importante:** a TCL tem muitos modelos e firmwares, e **os pacotes mudam de um para outro**. Não existe uma lista "universal" segura. Por isso este guia funciona assim: **primeiro listar o que tem na sua TV**, depois remover só o que foi identificado com certeza. Na dúvida, **não remova**.

> Antes de começar: siga **[Preparar o PC e conectar o ADB](../00-preparar-pc-e-adb.md)**.

## Resumo dos passos

0. [Descobrir o modelo e o sistema](#0-descobrir-o-modelo-e-o-sistema)
1. [Animações mais rápidas](#1-animações-mais-rápidas)
2. [Listar os pacotes (diagnóstico)](#2-listar-os-pacotes-diagnóstico)
3. [Desativar bloatware com segurança](#3-desativar-bloatware-com-segurança)
4. [Outras otimizações para TV que trava](#4-outras-otimizações-para-tv-que-trava)
5. [YouTube sem anúncios](#5-youtube-sem-anúncios)
6. [Launcher limpo (opcional)](#6-launcher-limpo-opcional)
7. [Bloqueio de anúncios por DNS](#7-bloqueio-de-anúncios-por-dns)

---

## 0. Descobrir o modelo e o sistema

Com o ADB conectado, rode:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\diagnostico.ps1
```
Ele mostra o **modelo**, a **versão do Android**, a **arquitetura** (importante para o YouTube sem anúncios), a **memória livre**, a **data/hora** e salva a **lista de pacotes** em `pacotes-AAAAMMDD.txt`.

Como saber se é **Google TV** ou **Android TV**:
- **Google TV:** a tela inicial tem abas no topo (*Para você*, *Filmes*, *Séries*, *Apps*...). Android 10/11/12+.
- **Android TV:** tela inicial com fileiras de apps e canais. Normalmente Android 9 a 11.

---

## 1. Animações mais rápidas

É a mudança que mais se sente numa TV lenta:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\animacoes.ps1
```
(ou `-Escala 0` para desligar de vez; `-Escala 1` volta ao normal.)

---

## 2. Listar os pacotes (diagnóstico)

O `diagnostico.ps1` já salvou a lista. Para ver só os apps da TCL e de terceiros:
```powershell
.\adb shell pm list packages | Select-String "tcl|tvos|netrange|alphonso|samba|zeasn|vewd|opera" | Sort-Object
```

👉 **Mande o arquivo `pacotes-AAAAMMDD.txt` para quem está te ajudando** antes de remover qualquer coisa da TCL. Assim dá para separar com certeza o que é seguro.

---

## 3. Desativar bloatware com segurança

Na TCL, prefira **desativar** (`disable-user`) em vez de desinstalar: é mais conservador e se desfaz com um comando.

```powershell
.\adb shell pm disable-user --user 0 NOME.DO.PACOTE      # desativar
.\adb shell pm enable NOME.DO.PACOTE                     # desfazer
```

Ou use o script com uma lista sua (um pacote por linha):
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\desativar-lista.ps1 -Arquivo .\minha-lista.txt
```
Ele salva um backup e pergunta antes de cada pacote.

### 🟢 Geralmente seguros (Google — confira se existem na sua TV)

| Pacote | O que é | Observação |
|---|---|---|
| `com.google.android.tv.bugreportsender` | Relatórios de erro | |
| `com.google.android.feedback` | Feedback | |
| `com.google.android.play.games` | Play Games | |
| `com.google.android.marvin.talkback` | TalkBack (acessibilidade) | |
| `com.android.printspooler` | Impressão | |
| `com.google.android.youtube.tvmusic` | YouTube Music | só se não usa |
| `com.google.android.videos` | Play Filmes | ⚠️ **Só no Android TV.** No **Google TV não mexa** — ele faz parte da tela inicial |
| `tv.alphonso.alphonso_eula` | Alphonso (rastreamento de anúncios) | se existir |

Apps de streaming que vieram instalados e **não são usados** (Netflix, Prime Video, Globoplay etc.) também podem ser desativados.

### 🟡 Apps da TCL: só depois de identificar
Exemplos que costumam aparecer em listas da comunidade (variam por modelo): apps de **loja/promoções da TCL**, **"Smart Manager"/limpador**, **guia de canais**, **TCL Channel**, **espelhamento**. Desative **um por vez** e teste a TV (controle, entradas HDMI, volume) antes do próximo.

### 🔴 Não mexa (na TCL isso pode travar ou desligar recursos)
- Launcher da tela inicial (`com.google.android.apps.tv.launcherx` no Google TV, `com.google.android.tvlauncher` no Android TV, ou o launcher da TCL) — **sem launcher a TV fica em tela preta**
- `com.tcl.tv`, `com.tcl.tvinput` e afins (entradas e sintonizador)
- `com.tcl.suspension` (há relato de que desligá-lo quebrou o botão **Entradas/Inputs** do controle)
- `com.tcl.autopair` (pareamento do controle)
- `com.android.location.fused` (há relato de **reinicialização em loop**)
- `com.android.tv.settings`, `setupwraith`, `gms`, `gsf`, `vending`, teclado, WebView, `systemui`, `providers.*`
- Qualquer coisa com `mediatek`, `mtk`, `mstar`, `realtek`, `amlogic`, `hdmi`, `cec`, `audio`, `remote`, `bluetooth`
- **Qualquer pacote que você não saiba o que é**

> Uma **atualização de firmware** da TCL pode trazer de volta o que foi desativado. É só repetir.

---

## 4. Outras otimizações para TV que trava

| O quê | Como |
|---|---|
| **Reiniciar de verdade** | Muitas TCL só "dormem" ao desligar. Reinicie 1x por semana: `.\adb reboot` ou tire da tomada por 30 s |
| **Desligar "Ligar instantâneo / Inicialização rápida"** | Configurações → Sistema → Energia. Deixa a TV ligar um pouco mais devagar, mas a memória fica limpa |
| **Tirar sugestões da tela inicial** | Google TV: Configurações → Contas e login → sua conta → **Modo somente apps**. Deixa a tela inicial muito mais leve e sem propaganda |
| **Desligar canais/fileiras** | Android TV: Configurações → Tela inicial (ou Apps) → Canais → desligue o que não usa |
| **Limpar cache de todos os apps** | `.\adb shell pm trim-caches 999G` |
| **Atualizar apps** | Play Store → Seu perfil → Gerenciar apps → Atualizar tudo |
| **Liberar espaço** | Desinstale apps que não usa. Pouco espaço deixa a TV lenta |

> ⚠️ **Modo somente apps** no Google TV desliga as recomendações e também o **Google Assistente** de algumas funções. Dá para voltar a qualquer momento.

---

## 5. YouTube sem anúncios

Veja **[YouTube sem anúncios (TizenTube)](../youtube-sem-anuncios.md)**.

Na TCL, **confira a arquitetura** antes de baixar (o `diagnostico.ps1` mostra):
```powershell
.\adb shell getprop ro.product.cpu.abilist
```
- Se aparecer **`armeabi-v7a`** (com ou sem arm64): use o **`cobalt-arm.apk`** — funciona na grande maioria das TCL.
- Se aparecer **só `arm64-v8a`**: use a versão **arm64** do TizenTube.

---

## 6. Launcher limpo (opcional)

No **Google TV**, o **Modo somente apps** (item 4) já resolve boa parte da poluição. Se quiser ir além, o **Projectivy Launcher** funciona igual ao da Mi Box — veja o [passo 3 do guia da Mi Box](../mibox3/README.md#3-launcher-leve-projectivy). **Não desative** o launcher original.

---

## 7. Bloqueio de anúncios por DNS

Veja **[Bloqueio de anúncios por DNS](../dns-bloqueio-de-anuncios.md)**.

---

## Ao terminar

- Desligue a **Depuração USB**.
- Guarde o arquivo de pacotes que o `diagnostico.ps1` salvou.
- Algo parou de funcionar? Veja **[Restaurar](../restaurar.md)**.

## Referências da comunidade

- [android-tv-debloat-toolkit (GitHub)](https://github.com/seun-novodev/android-tv-debloat-toolkit)
- [Debloat de TV TCL com benchmarks (HWBusters)](https://hwbusters.com/software/ai-tv-debloating-tcl-98c7k-benchmarks/6/)
- [Base de pacotes de sistema `com.tcl` (Bayton)](https://sysapps.bayton.org/packages/com.tcl)
