# Solução de problemas

Problemas que realmente aconteceram durante a otimização, e como foram resolvidos.

## Conexão ADB

### `cannot connect` / "tentativa de conexão falhou"
1. **A TV está acordada?** Aperte um botão no controle.
2. **O IP mudou?** Confira na TV (Rede e Internet → sua rede → Endereço IP) ou rode `arp -a` no PC e procure pelo MAC do fabricante (Xiaomi: `3c-bd-3e`).
3. **Mesma rede?** O PC e a TV precisam estar no mesmo roteador. Rede de convidados ou repetidor podem impedir.
4. **Reative a Depuração USB** (desligue e ligue) e rode:
   ```powershell
   .\adb kill-server
   .\adb connect IP:5555
   ```
5. Logo depois de um `adb reboot`, espere a tela inicial aparecer + 30 segundos.

### `unauthorized` / `device unauthorized`
O PC ainda não foi autorizado na TV (cada PC novo precisa disso uma vez).
1. Aperte **Home** na TV (o aviso pode ficar escondido atrás de um app).
2. `.\adb kill-server` e `.\adb connect IP:5555`, **olhando a TV**.
3. Marque **"Sempre permitir deste computador"** e aperte **OK**.
4. Se o aviso não aparecer: Opções do desenvolvedor → **Revogar autorizações de depuração USB** → desligue e ligue a Depuração USB → repita.

### `install requires an argument` / `failed to stat ... No such file`
O arquivo não está onde o comando procura. Procure:
```powershell
Get-ChildItem $env:USERPROFILE\Downloads | Sort-Object LastWriteTime -Descending | Select-Object -First 10 Name, Length
```

## Apps não conectam depois de ficar sem energia (data errada)

**Sintomas:** TizenTube mostra *"Can't connect right now"*, depois tela branca, ou *"JSDelivr is not reachable"*. O DNS privado também para.

**Causa:** sem energia, a TV volta a data para o passado (ex.: **2016**). Com a data errada, **toda conexão segura (HTTPS) falha**.

**Conferir:**
```powershell
.\adb shell date
```

**Corrigir:**
```powershell
.\adb shell settings put global auto_time 1
.\adb shell settings put global auto_time_zone 1
.\adb reboot
```
Se continuar errada, use o servidor de hora oficial do Brasil:
```powershell
.\adb shell settings put global ntp_server a.st1.ntp.br
.\adb reboot
```
Ou acerte à mão: **Configurações → Preferências do dispositivo → Data e hora**.

## "JSDelivr is not reachable" (TizenTube)

O TizenTube baixa o script que tira os anúncios do `cdn.jsdelivr.net`. Teste:
```powershell
.\adb shell ping -c 3 cdn.jsdelivr.net
```
- `unknown host` → problema de DNS. Desligue o DNS privado (`.\scripts\dns.ps1 -Modo desligar`) e teste de novo.
- Responde, mas o app continua com erro → confira a **data** (item acima) e reinicie a TV.
- Se ainda assim falhar, a operadora pode estar bloqueando: use o DNS comum da Cloudflare (`1.1.1.1`) na configuração de IP estático da rede.

## Home volta a abrir o launcher antigo (Projectivy)

O Android desligou o serviço de acessibilidade. Reative: **Configurações → Preferências do dispositivo → Acessibilidade → Projectivy Launcher → Ativar**.

## Banner antigo continua aparecendo no Projectivy

Limpe o cache do Projectivy e reinicie:
```powershell
.\adb shell am start -a android.settings.APPLICATION_DETAILS_SETTINGS -d package:com.spocky.projengmenu
```
(abre a tela do app na TV → **Limpar cache**; **não** "Limpar dados"). Ou: `.\adb shell pm trim-caches 999G`. Depois `.\adb reboot`.

## Tela colorida ao tentar ativar o modo desenvolvedor

Você clicou em **"Versão do Android"** em vez de **"Build"**. É uma brincadeira escondida do Android, não estraga nada. Aperte Voltar e clique 7x no **Build** (último item da lista).

## Um app parou de funcionar depois do DNS
Desligue o DNS privado para testar:
```powershell
.\adb shell settings put global private_dns_mode off
```
