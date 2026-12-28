# Restaurar / desfazer

Tudo neste repositório pode ser desfeito sem root.

## App removido com `pm uninstall --user 0`
```powershell
.\adb shell cmd package install-existing NOME.DO.PACOTE
```
Restaurar **tudo** que foi removido, comparando com o backup:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\restaurar.ps1 -Backup C:\platform-tools\pacotes-original.txt
```

## App desativado com `pm disable-user`
```powershell
.\adb shell pm enable NOME.DO.PACOTE
```
Ver o que está desativado:
```powershell
.\adb shell pm list packages -d
```

## Animações
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\animacoes.ps1 -Escala 1
```

## DNS
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\dns.ps1 -Modo desligar
```

## Launcher
Desative o **override** no Projectivy (Configurações → Geral) ou desinstale o Projectivy. O launcher original nunca foi removido.

## Último recurso
**Restauração de fábrica** (Configurações → Sistema/Preferências do dispositivo → Redefinir). Ela traz de volta todos os apps do sistema, mas **apaga tudo** (contas, apps instalados, configurações).
