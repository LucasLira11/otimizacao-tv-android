# Restaura os pacotes que estavam no backup e foram removidos com pm uninstall --user 0,
# e reativa os que foram desativados.
# Uso: .\scripts\restaurar.ps1 -Backup C:\platform-tools\pacotes-original.txt
param([Parameter(Mandatory = $true)] [string] $Backup)
. "$PSScriptRoot\_comum.ps1"
Assert-Conectado

$antes  = Get-Content $Backup | Where-Object { $_ -match "^package:" }
$agora  = Invoke-Adb shell pm list packages
$faltam = $antes | Where-Object { $agora -notcontains $_ }

if (-not $faltam) { Write-Host "Nenhum pacote do backup esta faltando." -ForegroundColor Green }
foreach ($linha in $faltam) {
    $p = $linha -replace "^package:", ""
    Write-Host "$p -> " -NoNewline
    Invoke-Adb shell cmd package install-existing $p
}

$desativados = Invoke-Adb shell pm list packages -d
foreach ($linha in $desativados) {
    $p = $linha -replace "^package:", ""
    if (-not $p) { continue }
    if ((Read-Host "Reativar $p ? (s/N)") -eq "s") { Invoke-Adb shell pm enable $p }
}
Write-Host "`nPronto. Reinicie com: .\adb reboot" -ForegroundColor Green
