# Desativa (disable-user) os pacotes de um arquivo de texto, um por linha.
# Linhas vazias ou comecando com # sao ignoradas. Pergunta antes de cada um.
# Desfazer: .\adb shell pm enable NOME.DO.PACOTE
# Uso: .\scripts\desativar-lista.ps1 -Arquivo .\minha-lista.txt [-SemPerguntar]
param(
    [Parameter(Mandatory = $true)] [string] $Arquivo,
    [switch] $SemPerguntar
)
. "$PSScriptRoot\_comum.ps1"
Assert-Conectado

# Pacotes que nunca devem ser desativados (protecao contra engano)
$proibidos = @(
  "android", "com.android.systemui", "com.android.tv.settings", "com.android.vending",
  "com.google.android.gms", "com.google.android.gsf", "com.google.android.tungsten.setupwraith",
  "com.google.android.tvlauncher", "com.google.android.apps.tv.launcherx",
  "com.google.android.inputmethod.latin", "com.google.android.webview",
  "com.google.android.tv.remote.service", "com.android.location.fused",
  "com.tcl.tv", "com.tcl.tvinput", "com.tcl.suspension", "com.tcl.autopair"
)
$padroesPerigosos = "launcher|providers|mediatek|mtk|mstar|realtek|amlogic|droidlogic|hdmi|cec|bluetooth|inputmethod|keyboard|setupwizard"

$backup = Join-Path (Get-Location) ("pacotes-antes-de-desativar-" + (Get-Date -Format "yyyyMMdd-HHmm") + ".txt")
Save-ListaPacotes $backup

$instalados = Invoke-Adb shell pm list packages
$linhas = Get-Content $Arquivo | ForEach-Object { $_.Trim() } | Where-Object { $_ -and -not $_.StartsWith("#") }

foreach ($p in $linhas) {
    $p = $p -replace "^package:", ""
    if ($proibidos -contains $p) { Write-Host "$p -> PULADO (essencial)" -ForegroundColor Red; continue }
    if ($p -match $padroesPerigosos) { Write-Host "$p -> PULADO (parece pacote de sistema/hardware)" -ForegroundColor Red; continue }
    if ($instalados -notcontains "package:$p") { Write-Host "$p -> nao existe nesta TV"; continue }
    if (-not $SemPerguntar) {
        if ((Read-Host "Desativar $p ? (s/N)") -ne "s") { continue }
    }
    Write-Host "$p -> " -NoNewline
    Invoke-Adb shell pm disable-user --user 0 $p
}
Write-Host "`nPronto. Teste a TV (controle, entradas HDMI, volume). Para desfazer: .\adb shell pm enable PACOTE" -ForegroundColor Green
