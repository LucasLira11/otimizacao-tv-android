# Funcoes compartilhadas pelos scripts. Nao precisa rodar este arquivo.
$ErrorActionPreference = "Continue"

function Get-Adb {
    $candidatos = @(
        (Join-Path $PSScriptRoot "..\adb.exe"),
        (Join-Path $PSScriptRoot "adb.exe"),
        (Join-Path $env:USERPROFILE "platform-tools\adb.exe"),
        "C:\platform-tools\adb.exe",
        "D:\platform-tools\adb.exe"
    )
    foreach ($c in $candidatos) { if (Test-Path $c) { return (Resolve-Path $c).Path } }
    $cmd = Get-Command adb -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw "adb.exe nao encontrado. Rode primeiro: .\scripts\instalar-adb.ps1"
}

$script:ADB = Get-Adb

# Funcao simples (sem param) para repassar opcoes como -c, -r, --user direto ao adb
function Invoke-Adb { & $script:ADB @args }

function Assert-Conectado {
    $lista = & $script:ADB devices | Select-Object -Skip 1 | Where-Object { $_ -match "\S" }
    if (-not ($lista -match "\sdevice$")) {
        Write-Host ""
        Write-Host "Nenhuma TV conectada e autorizada." -ForegroundColor Red
        Write-Host "Rode primeiro: .\scripts\conectar.ps1 -Ip IP-DA-TV" -ForegroundColor Yellow
        if ($lista -match "unauthorized") {
            Write-Host "A TV esta 'unauthorized': aceite o aviso 'Permitir depuracao USB?' na TV." -ForegroundColor Yellow
        }
        exit 1
    }
}

function Save-ListaPacotes {
    param([string] $Arquivo)
    & $script:ADB shell pm list packages | Sort-Object | Out-File -Encoding utf8 $Arquivo
    Write-Host "Lista de pacotes salva em: $Arquivo" -ForegroundColor Green
}
