# YouTube sem anúncios — TizenTube Cobalt

O **TizenTube Cobalt** roda a **mesma interface do YouTube oficial de TV**, mas **sem anúncios** e com **SponsorBlock** (pula trechos patrocinados). É um projeto de código aberto.

- Projeto oficial: <https://github.com/reisxd/TizenTubeCobalt>
- Pacote: `io.gh.reisxd.tizentube.cobalt`

> Alternativa: o **SmartTube** (<https://github.com/yuliskov/SmartTube>) também tira anúncios, mas tem visual próprio, diferente do YouTube.

## 1. Baixar o APK certo

Em <https://github.com/reisxd/TizenTubeCobalt/releases>, na versão mais recente, abra **Assets**:

| Arquivo | Para quem |
|---|---|
| `cobalt-arm.apk` | Mi Box 3, Mi Box S e a maioria das TVs (ARM 32 bits) |
| versão `arm64` | Só se a TV mostrar **apenas** `arm64-v8a` |

Para conferir a arquitetura:
```powershell
.\adb shell getprop ro.product.cpu.abilist
```

> ⚠️ Baixe **só** do GitHub oficial. Existem cópias falsas com malware.

## 2. Instalar

Coloque o APK em `C:\apks` e rode:
```powershell
.\adb install -r "C:\apks\cobalt-arm.apk"
```
Deve aparecer **`Success`**. Abra o app e entre na sua conta.

## 3. (Opcional) Banner do YouTube no launcher

Por padrão o app aparece com o logo do TizenTube. Para mostrar o banner do YouTube **sem pagar nada**, dá para trocar o ícone e o banner **dentro do APK** e assiná-lo de novo:

- Imagens prontas: [`assets/banners`](../assets/banners) (versão escura e clara, sem marca d'água)
- Script: [`ferramentas/aplicar-banner.sh`](../ferramentas/aplicar-banner.sh) (Linux ou WSL no Windows)

```bash
./ferramentas/aplicar-banner.sh cobalt-arm.apk assets/banners/banner-youtube-escuro.png assets/banners/icone-youtube.png minha-chave.jks
```

**Regras importantes do APK modificado:**
1. Ele é assinado com **outra chave**. Na **primeira vez**, desinstale o TizenTube original antes:
   ```powershell
   .\adb uninstall io.gh.reisxd.tizentube.cobalt
   .\adb install "C:\apks\TizenTube-YouTube.apk"
   ```
2. **Guarde a chave (`.jks`) e a senha.** Com a mesma chave, as próximas versões instalam **por cima** com `adb install -r`, sem perder o login.
3. **Não atualize pelo aviso do próprio app** — a assinatura não bate. Baixe a versão nova, aplique o banner de novo e instale com `-r`.
4. Se o Projectivy ainda mostrar o banner antigo: **Configurações → Apps → Projectivy → Limpar cache** e reinicie (`.\adb reboot`).
5. Não publique o APK modificado: use só nos seus aparelhos.

> No Projectivy **Premium** dá para trocar o ícone direto no launcher, sem modificar o APK.

## Problemas comuns

| Sintoma | Causa provável |
|---|---|
| **"Can't connect right now"** e depois tela branca | Data/hora errada ou DNS. Veja [Solução de problemas](solucao-de-problemas.md) |
| **"JSDelivr is not reachable"** | O DNS não resolve `cdn.jsdelivr.net` ou a data está errada. Veja [Solução de problemas](solucao-de-problemas.md) |
| Parou depois de um tempo funcionando | Versão desatualizada: baixe a mais recente |
| `NO_MATCHING_ABIS` | Arquitetura errada (arm × arm64) |
