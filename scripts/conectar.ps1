# Conecta o ADB a TV pelo Wi-Fi.
# Uso: .\scripts\conectar.ps1 -Ip 192.168.0.25   (porta padrao 5555)
param(
    [Parameter(Mandatory = $true)] [string] $Ip,
    [int] $Porta = 5555
)
. "$PSScriptRoot\_comum.ps1"

Write-Host "Conectando em ${Ip}:${Porta} ..." -ForegroundColor Cyan
Invoke-Adb connect "${Ip}:${Porta}"
Start-Sleep -Seconds 2
$estado = Invoke-Adb devices
$estado

if ($estado -match "${Ip}:${Porta}\s+device") {
    Write-Host "Conectado e autorizado!" -ForegroundColor Green
} elseif ($estado -match "unauthorized") {
    Write-Host ""
    Write-Host "Olhe a TV: aceite 'Permitir depuracao USB?' marcando 'Sempre permitir'." -ForegroundColor Yellow
    Write-Host "Depois rode este script de novo." -ForegroundColor Yellow
} else {
    Write-Host ""
    Write-Host "Nao conectou. Confira: TV acordada, IP certo, Depuracao USB ligada, mesma rede." -ForegroundColor Red
    Write-Host "Veja docs/solucao-de-problemas.md" -ForegroundColor Red
}
