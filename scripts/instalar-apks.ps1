# Instala (ou atualiza) todos os .apk de uma pasta.
# Uso: .\scripts\instalar-apks.ps1 [-Pasta C:\apks]
param([string] $Pasta = "C:\apks")
. "$PSScriptRoot\_comum.ps1"
Assert-Conectado

$apks = Get-ChildItem -Path $Pasta -Filter *.apk -ErrorAction SilentlyContinue
if (-not $apks) { Write-Host "Nenhum .apk encontrado em $Pasta" -ForegroundColor Red; exit 1 }

foreach ($a in $apks) {
    Write-Host "$($a.Name) -> " -NoNewline
    $saida = Invoke-Adb install -r "$($a.FullName)" 2>&1 | Out-String
    if ($saida -match "Success") { Write-Host "Success" -ForegroundColor Green }
    else {
        Write-Host $saida.Trim() -ForegroundColor Red
        if ($saida -match "NO_MATCHING_ABIS")      { Write-Host "  Arquitetura errada (arm x arm64)." -ForegroundColor Yellow }
        if ($saida -match "UPDATE_INCOMPATIBLE")   { Write-Host "  Assinatura diferente: desinstale a versao antiga antes." -ForegroundColor Yellow }
        if ($saida -match "OLDER_SDK")             { Write-Host "  O app exige um Android mais novo." -ForegroundColor Yellow }
    }
}
