# Bloqueio de anúncios por DNS (AdGuard)

O **AdGuard DNS** é gratuito e bloqueia anúncios e rastreadores em **todos os apps** da TV, sem instalar nada.

> ⚠️ Ele **não tira anúncios que vêm dentro do vídeo** em apps de streaming (os anúncios vêm do mesmo servidor do vídeo). Para esses, só o plano pago do serviço resolve.

## Opção A — DNS privado (Android 9+)

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\dns.ps1 -Modo adguard
```
Ou manualmente:
```powershell
.\adb shell settings put global private_dns_mode hostname
.\adb shell settings put global private_dns_specifier dns.adguard-dns.com
```

**Sempre teste depois:**
```powershell
.\adb shell ping -c 3 cdn.jsdelivr.net
```
- `64 bytes from ...` → funcionando ✅
- `unknown host` → esta rede bloqueia DNS privado (ou a data da TV está errada). Desligue:
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\scripts\dns.ps1 -Modo desligar
  ```
  e use a Opção B.

## Opção B — DNS comum na rede Wi-Fi (quando a A não funciona)

Na TV: **Configurações → Rede e Internet** → sua rede → **Configurações de IP** → **Estático**
- IP: o IP atual da TV · Gateway: o do roteador (ex.: `192.168.1.1`) · Prefixo: `24`
- **DNS 1:** `94.140.14.14` · **DNS 2:** `94.140.15.15` (AdGuard)

> A Opção B vale só para aquela rede Wi-Fi. O DNS privado (Opção A) precisa estar **desligado**, porque tem prioridade.

## Outros DNS

| Modo do script | Servidor | Bloqueia anúncios? |
|---|---|---|
| `adguard` | `dns.adguard-dns.com` | ✅ |
| `cloudflare` | `one.one.one.one` | ❌ (só rápido e privado) |
| `desligar` | DNS da operadora | ❌ |
