# Remove bloatware da Xiaomi Mi Box 3 (Android 9). Reversivel com restaurar.ps1.
# Uso: .\scripts\remover-bloat-mibox3.ps1
. "$PSScriptRoot\_comum.ps1"
Assert-Conectado

$modelo = Invoke-Adb shell getprop ro.product.model
if ($modelo -notmatch "MIBOX3") {
    Write-Host "Atencao: este script foi feito para a Mi Box 3, mas o modelo e '$modelo'." -ForegroundColor Yellow
    if ((Read-Host "Continuar mesmo assim? (s/N)") -ne "s") { exit 0 }
}

$backup = "C:\platform-tools\pacotes-original.txt"
if (-not (Test-Path $backup)) { $backup = Join-Path (Get-Location) "pacotes-original.txt" }
if (-not (Test-Path $backup)) { Save-ListaPacotes $backup }

$pacotes = @(
  "tv.alphonso.alphonso_eula",
  "com.miui.tv.analytics",
  "com.google.android.tv.bugreportsender",
  "com.google.android.feedback",
  "com.google.android.play.games",
  "com.google.android.videos",
  "com.google.android.marvin.talkback",
  "com.android.printspooler",
  "com.android.camera2",
  "com.google.android.apps.inputmethod.hindi",
  "com.google.android.apps.inputmethod.zhuyin",
  "com.google.android.inputmethod.japanese",
  "com.google.android.inputmethod.pinyin",
  "com.mitv.tvhome.mitvplus",
  "com.google.android.youtube.tvmusic",
  "com.mitv.tvhome.michannel",
  "com.xm.webcontent"
)

$instalados = Invoke-Adb shell pm list packages
foreach ($p in $pacotes) {
    if ($instalados -notcontains "package:$p") { Write-Host "$p -> ja nao existe"; continue }
    Write-Host "$p -> " -NoNewline
    Invoke-Adb shell pm uninstall --user 0 $p
}
Write-Host "`nPronto. Reinicie com: .\adb reboot" -ForegroundColor Green
