# Mostra informacoes da TV e salva a lista de pacotes. Nao altera nada.
# Uso: .\scripts\diagnostico.ps1
. "$PSScriptRoot\_comum.ps1"
Assert-Conectado

function P($nome, $prop) { "{0,-22} {1}" -f $nome, (Invoke-Adb shell getprop $prop) }

Write-Host "=== Aparelho ===" -ForegroundColor Cyan
P "Fabricante"   ro.product.manufacturer
P "Modelo"       ro.product.model
P "Android"      ro.build.version.release
P "SDK"          ro.build.version.sdk
P "Arquitetura"  ro.product.cpu.abilist
P "Build"        ro.build.display.id

Write-Host "`n=== Data e hora da TV (precisa estar certa!) ===" -ForegroundColor Cyan
Invoke-Adb shell date

Write-Host "`n=== Memoria ===" -ForegroundColor Cyan
Invoke-Adb shell cat /proc/meminfo | Select-Object -First 3

Write-Host "`n=== Armazenamento ===" -ForegroundColor Cyan
Invoke-Adb shell df -h /data

Write-Host "`n=== Animacoes e DNS ===" -ForegroundColor Cyan
"window_animation_scale  " + (Invoke-Adb shell settings get global window_animation_scale)
"private_dns_mode        " + (Invoke-Adb shell settings get global private_dns_mode)
"private_dns_specifier   " + (Invoke-Adb shell settings get global private_dns_specifier)

Write-Host "`n=== Launcher atual ===" -ForegroundColor Cyan
Invoke-Adb shell cmd package resolve-activity --brief -c android.intent.category.HOME -a android.intent.action.MAIN | Select-Object -Last 1

$arquivo = Join-Path (Get-Location) ("pacotes-" + (Get-Date -Format "yyyyMMdd") + ".txt")
Write-Host ""
Save-ListaPacotes $arquivo
Write-Host "Mande esse arquivo para quem esta te ajudando antes de remover qualquer coisa." -ForegroundColor Yellow
