# Configura o DNS privado da TV.
# Uso: .\scripts\dns.ps1 -Modo adguard | cloudflare | desligar
param([Parameter(Mandatory = $true)] [ValidateSet("adguard", "cloudflare", "desligar")] [string] $Modo)
. "$PSScriptRoot\_comum.ps1"
Assert-Conectado

switch ($Modo) {
    "adguard"    { Invoke-Adb shell settings put global private_dns_mode hostname
                   Invoke-Adb shell settings put global private_dns_specifier dns.adguard-dns.com }
    "cloudflare" { Invoke-Adb shell settings put global private_dns_mode hostname
                   Invoke-Adb shell settings put global private_dns_specifier one.one.one.one }
    "desligar"   { Invoke-Adb shell settings put global private_dns_mode off }
}
Write-Host ("private_dns_mode      = " + (Invoke-Adb shell settings get global private_dns_mode))
Write-Host ("private_dns_specifier = " + (Invoke-Adb shell settings get global private_dns_specifier))

Write-Host "`nTestando a internet da TV..." -ForegroundColor Cyan
Start-Sleep -Seconds 3
$teste = Invoke-Adb shell ping -c 2 cdn.jsdelivr.net 2>&1 | Out-String
if ($teste -match "bytes from") { Write-Host "OK: a TV esta resolvendo enderecos." -ForegroundColor Green }
else {
    Write-Host "FALHOU: a TV nao resolve enderecos com este DNS." -ForegroundColor Red
    Write-Host "Confira a data da TV (.\adb shell date) ou rode: .\scripts\dns.ps1 -Modo desligar" -ForegroundColor Yellow
}
