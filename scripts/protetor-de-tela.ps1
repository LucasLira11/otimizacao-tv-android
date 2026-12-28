# Ativa o protetor de tela "Modo Ambiente" (fotos) do Android TV.
# Uso: .\scripts\protetor-de-tela.ps1 [-Minutos 10]
param([int] $Minutos = 10)
. "$PSScriptRoot\_comum.ps1"
Assert-Conectado

$tem = Invoke-Adb shell pm list packages com.google.android.backdrop
if (-not ($tem -match "backdrop")) {
    Write-Host "O Modo Ambiente (com.google.android.backdrop) nao esta instalado nesta TV." -ForegroundColor Red
    Write-Host "Se foi removido: .\adb shell cmd package install-existing com.google.android.backdrop" -ForegroundColor Yellow
    exit 1
}
Invoke-Adb shell settings put secure screensaver_enabled 1
Invoke-Adb shell settings put secure screensaver_components com.google.android.backdrop/.Backdrop
Invoke-Adb shell settings put system screen_off_timeout ($Minutos * 60000)
Write-Host ("Protetor de tela: " + (Invoke-Adb shell settings get secure screensaver_components))
Write-Host ("Liga depois de $Minutos minutos.")
Write-Host "Testando agora (aperte qualquer botao do controle para sair)..." -ForegroundColor Cyan
Invoke-Adb shell am start -n com.android.systemui/.Somnambulator | Out-Null
