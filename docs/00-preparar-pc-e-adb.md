# Preparar o PC e conectar o ADB pelo Wi-Fi

Vale para qualquer TV ou TV Box Android. Você só precisa de um **PC com Windows** na **mesma rede Wi-Fi** da TV.

## 1. Ativar as Opções do desenvolvedor na TV

O caminho muda um pouco conforme o aparelho:

| Aparelho | Onde fica o "Build" |
|---|---|
| Mi Box / Android TV 9 | Configurações → Preferências do dispositivo → Sobre → **Build** |
| TCL Android TV | Configurações → Preferências do dispositivo (ou Sistema) → Sobre → **Build** |
| TCL Google TV | Configurações → Sistema → Sobre → **Versão do SO Android TV / Build do SO Android TV** |

Selecione **Build** e aperte **OK 7 vezes** até aparecer *"Agora você é um desenvolvedor!"*.

> ⚠️ Não confunda com **"Versão do Android"**: clicar várias vezes nela abre uma tela colorida (é só uma brincadeira escondida do Android, não estraga nada). O **Build** costuma ser o último item da lista.

## 2. Ligar a Depuração USB

1. Volte uma tela e entre em **Opções do desenvolvedor** (aparece no fim da lista).
2. Ative **Depuração USB** e confirme.
3. Se existir **"Verificar apps por USB"**, desative (evita bloqueio ao instalar APKs).

> Em várias TVs (Mi Box, muitas TCL), ligar a Depuração USB já libera o ADB pelo Wi-Fi na porta **5555**. Se a sua TV tiver **Android 11 ou mais novo** e a conexão não funcionar, use a **Depuração sem fio** (item 6).

## 3. Descobrir o IP da TV

**Na TV:** Configurações → Rede e Internet → clique na rede conectada → **Endereço IP**.

**Pelo PC** (se preferir):
```powershell
arp -a
```
Procure o IP pelo **endereço físico (MAC)**. Os primeiros números indicam o fabricante — por exemplo `3c-bd-3e` é Xiaomi. Na dúvida, use o IP que aparece na TV.

> 💡 Dica: no roteador, faça uma **reserva de DHCP** para a TV. Assim o IP não muda.

## 4. Baixar o ADB (Platform-Tools)

1. Baixe o pacote oficial do Google: <https://dl.google.com/android/repository/platform-tools-latest-windows.zip>
2. Extraia em **`C:\platform-tools`** (ou outro disco, como `D:\platform-tools`).
3. Baixe este repositório (botão **Code → Download ZIP** no GitHub) e copie as pastas **`scripts`** e **`assets`** para dentro de `C:\platform-tools`.

## 5. Conectar

Abra o **PowerShell** e rode (troque pelo IP da sua TV):

```powershell
cd C:\platform-tools
.\adb connect 192.168.0.25:5555
.\adb devices
```

Ou use o script:
```powershell
cd C:\platform-tools
powershell -ExecutionPolicy Bypass -File .\scripts\conectar.ps1 -Ip 192.168.0.25
```

**Na TV vai aparecer "Permitir depuração USB?"** → marque **"Sempre permitir deste computador"** → **OK**.

O resultado certo do `adb devices` é:
```
List of devices attached
192.168.0.25:5555    device
```

| Apareceu | O que fazer |
|---|---|
| `failed to authenticate` | Normal na primeira vez. Aceite o aviso na TV e rode `.\adb devices` de novo |
| `unauthorized` | O aviso não foi aceito. Aperte **Home** na TV, rode `.\adb kill-server` e conecte de novo, olhando a TV |
| `cannot connect` / `tentativa de conexão falhou` | IP errado, TV dormindo, Depuração desligada ou PC em outra rede. Veja [Solução de problemas](solucao-de-problemas.md) |

> Cada **PC novo** precisa ser autorizado uma vez na TV.

## 6. Android 11+ : Depuração sem fio (se a porta 5555 não funcionar)

1. Em **Opções do desenvolvedor**, ative **Depuração sem fio** e entre nela.
2. Escolha **Parear dispositivo com código**. A TV mostra um **IP:porta** e um **código de 6 dígitos**.
3. No PC:
   ```powershell
   .\adb pair IP:PORTA-DO-PAREAMENTO
   ```
   Digite o código.
4. Depois conecte usando o **IP:porta** que aparece na tela principal da Depuração sem fio (é outra porta):
   ```powershell
   .\adb connect IP:PORTA
   ```

> Nem toda TV tem esse menu. Se não tiver, a porta 5555 do item 5 costuma funcionar.

## 7. Ao terminar

Desligue a **Depuração USB** em Opções do desenvolvedor. Quando precisar de novo, é só religar e conectar.
