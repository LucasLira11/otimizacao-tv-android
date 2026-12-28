# Baixa o ADB oficial do Google para %USERPROFILE%\platform-tools.
# Uso: powershell -ExecutionPolicy Bypass -File .\scripts\instalar-adb.ps1
$destino = Join-Path $env:USERPROFILE "platform-tools"
if (Test-Path (Join-Path $destino "adb.exe")) { Write-Host "O ADB ja esta instalado em $destino"; return }
Write-Host "Baixando o ADB oficial do Google..."
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$zip = Join-Path $env:TEMP "platform-tools.zip"
Invoke-WebRequest -UseBasicParsing -Uri "https://dl.google.com/android/repository/platform-tools-latest-windows.zip" -OutFile $zip
Expand-Archive -Path $zip -DestinationPath $env:USERPROFILE -Force
Remove-Item $zip -Force
& (Join-Path $destino "adb.exe") version | Select-Object -First 1
Write-Host "Pronto! ADB instalado em $destino" -ForegroundColor Green
