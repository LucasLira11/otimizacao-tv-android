# Xiaomi Mi Box 3 (MDZ-16-AB) — Android 9

Guia testado na prática numa Mi Box 3 com Android 9. Sem root, sem abrir a caixa, tudo pelo Wi-Fi.

> Antes de começar: siga **[Preparar o PC e conectar o ADB](../00-preparar-pc-e-adb.md)**.

## Resumo dos passos

1. [Animações mais rápidas](#1-animações-mais-rápidas)
2. [Remover bloatware](#2-remover-bloatware)
3. [Launcher leve (Projectivy)](#3-launcher-leve-projectivy)
4. [YouTube sem anúncios](#4-youtube-sem-anúncios)
5. [Instalar outros APKs e apps](#5-instalar-outros-apks-e-apps)
6. [Bloqueio de anúncios por DNS](#6-bloqueio-de-anúncios-por-dns)
7. [Visual e protetor de tela](#7-visual-e-protetor-de-tela)

---

## 1. Animações mais rápidas

```powershell
.\adb shell settings put global window_animation_scale 0.5
.\adb shell settings put global transition_animation_scale 0.5
.\adb shell settings put global animator_duration_scale 0.5
```
Ou: `powershell -ExecutionPolicy Bypass -File .\scripts\animacoes.ps1`

Use `0` para desligar de vez, ou `1` para voltar ao normal.

---

## 2. Remover bloatware

### 2.1 Salvar a lista original (backup)
```powershell
.\adb shell pm list packages > C:\platform-tools\pacotes-original.txt
```

### 2.2 Remover
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\remover-bloat-mibox3.ps1
```
Cada linha deve terminar com **`Success`**. O script salva o backup sozinho se ele não existir.

### 🟢 Seguro remover (já está no script)

| Pacote | O que é |
|---|---|
| `tv.alphonso.alphonso_eula` | Alphonso — rastreamento de anúncios |
| `com.miui.tv.analytics` | Telemetria da Xiaomi |
| `com.google.android.tv.bugreportsender` | Envio de relatórios de erro |
| `com.google.android.feedback` | Envio de feedback |
| `com.google.android.play.games` | Google Play Games |
| `com.google.android.videos` | Google Play Filmes |
| `com.google.android.marvin.talkback` | TalkBack (acessibilidade) |
| `com.android.printspooler` | Impressão |
| `com.android.camera2` | Câmera (a Mi Box não tem) |
| `com.google.android.apps.inputmethod.hindi` | Teclado hindi |
| `com.google.android.apps.inputmethod.zhuyin` | Teclado chinês |
| `com.google.android.inputmethod.japanese` | Teclado japonês |
| `com.google.android.inputmethod.pinyin` | Teclado chinês |
| `com.mitv.tvhome.mitvplus` | Mi TV+ |
| `com.google.android.youtube.tvmusic` | YouTube Music |
| `com.mitv.tvhome.michannel` | Canais Xiaomi |
| `com.xm.webcontent` | Conteúdo web Xiaomi |

### 🟡 Opcionais (só se você não usa)

| Pacote | O que é |
|---|---|
| `com.google.android.backdrop` | Protetor de tela "Modo Ambiente" — **mantenha se quiser fotos no protetor de tela** |
| `com.google.android.apps.mediashell` | Chromecast integrado |
| `com.mitv.milinkservice` | Espelhamento Xiaomi |
| `com.mitv.videoplayer` | Player de vídeo Xiaomi |
| `com.google.android.youtube.tv` | YouTube oficial (se for usar só o TizenTube) |

Remover um opcional:
```powershell
.\adb shell pm uninstall --user 0 NOME.DO.PACOTE
```

### 🔴 Não mexa
`com.google.android.tvlauncher`, `com.google.android.tvrecommendations`, `com.google.android.tungsten.setupwraith`, `com.android.tv.settings`, `com.google.android.gms`, `com.google.android.gsf`, `com.android.vending`, `com.google.android.katniss` (busca por voz), `com.google.android.inputmethod.latin` (teclado), `com.google.android.tv.remote.service` (controle), `com.google.android.webview`, tudo com `droidlogic`, `com.android.providers.*`, `com.android.systemui`, `com.google.android.partnersetup`, `com.xiaomi.android.tvsetup.partnercustomizer`, `com.mitv.tvhome.atv`.

### 2.3 Reiniciar
```powershell
.\adb reboot
```
Depois, reconecte com `.\adb connect IP:5555`.

---

## 3. Launcher leve (Projectivy)

A Mi Box com Android 9 não deixa escolher outro launcher pelos menus. O **Projectivy Launcher** resolve isso com a opção **override**: ele intercepta o botão **Home** sem remover o launcher original.

1. Instale o **Projectivy Launcher** pela **Play Store** da TV.
2. Abra → **Configurações → Geral** → ative **"Substituir launcher atual"** (Override).
3. Ative o serviço de acessibilidade quando ele pedir. Se não abrir sozinho: **Configurações → Preferências do dispositivo → Acessibilidade → Projectivy Launcher → Ativar**.
4. Aperte **Home** para testar.

> Se o Home voltar a abrir o launcher antigo depois de reiniciar, reative o Projectivy em **Acessibilidade**.

**Visual mais limpo (grátis):**
- **Aparência → Papel de parede:** escolha um fundo escuro embutido e **desligue a cor dinâmica** (é o que deixa o fundo da cor do app selecionado).
- Ative um pouco de **escurecimento (dim)**.
- **Canais:** desligue **"Ver a seguir"** (aquela fileira de sugestões embaixo).

> No Projectivy, **ícones personalizados** e **plugins de papel de parede** (Sofadrop, Overflight, Daily Photos...) são do **Premium**.

---

## 4. YouTube sem anúncios

Veja o guia completo: **[YouTube sem anúncios (TizenTube)](../youtube-sem-anuncios.md)**.

Resumo para a Mi Box 3:
- Use o arquivo **`cobalt-arm.apk`** (ARM 32 bits). A Mi Box 3 **não** roda o `arm64`.
- Pacote: `io.gh.reisxd.tizentube.cobalt`

---

## 5. Instalar outros APKs e apps

**Pela Play Store (recomendado)** — atualiza sozinho e já vem com banner oficial:
```powershell
.\adb shell am start -a android.intent.action.VIEW -d "market://search?q=Kocowa"
```
Abre a busca na TV; é só clicar em **Instalar**. Também dá para instalar pelo site **play.google.com** no PC, escolhendo a Mi Box como dispositivo.

**Por APK:**
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\instalar-apks.ps1 -Pasta C:\apks
```

| Erro | Causa |
|---|---|
| `INSTALL_FAILED_NO_MATCHING_ABIS` | Arquitetura errada: precisa ser **armeabi-v7a** |
| `INSTALL_FAILED_OLDER_SDK` | O app exige Android mais novo que o 9 |
| `INSTALL_FAILED_UPDATE_INCOMPATIBLE` | Assinatura diferente: desinstale a versão antiga antes |
| `.apks`, `.xapk`, `.apkm` | Pacote dividido: não instala com `adb install` |

> Apps "extraídos" do celular geralmente não servem: costumam ser só 64 bits e feitos para tela de toque.

---

## 6. Bloqueio de anúncios por DNS

Veja **[Bloqueio de anúncios por DNS](../dns-bloqueio-de-anuncios.md)**.

---

## 7. Visual e protetor de tela

### Protetor de tela com fotos (Modo Ambiente)
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\protetor-de-tela.ps1 -Minutos 10
```
Depois, na TV: **Configurações → Preferências do dispositivo → Protetor de tela →** configurações do **Modo ambiente** → escolha **Galeria de arte**, **Paisagens** ou um álbum do **Google Fotos**.

> Quer os papéis de parede deste repositório no protetor de tela? Envie as imagens de [`assets/papeis-de-parede`](../../assets/papeis-de-parede) para um álbum do Google Fotos e escolha esse álbum no Modo Ambiente.

### Enviar papéis de parede para a TV
```powershell
.\adb shell mkdir -p /sdcard/Pictures/Fundos
Get-ChildItem .\assets\papeis-de-parede\*.jpg | ForEach-Object { .\adb push $_.FullName /sdcard/Pictures/Fundos/ }
```

---

## Ao terminar

- Desligue a **Depuração USB**.
- Guarde o arquivo `pacotes-original.txt`.
- Se a Mi Box ficar **sem energia** e os apps pararem de conectar, confira a **data e hora** — veja [Solução de problemas](../solucao-de-problemas.md#apps-não-conectam-depois-de-ficar-sem-energia-data-errada).
