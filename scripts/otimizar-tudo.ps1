# ASSISTENTE DE OTIMIZACAO DA TV (Windows)
# Faz tudo com perguntas simples. Nada e removido de verdade: os apps sao
# apenas DESATIVADOS e voltam com o script restaurar.ps1.
# Uso: clique duas vezes em INICIAR-WINDOWS.bat

$ErrorActionPreference = "Continue"
$PASTA = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$LOG = Join-Path $PASTA ("relatorio-" + (Get-Date -Format "yyyyMMdd-HHmm") + ".txt")
Start-Transcript -Path $LOG | Out-Null

function Passo($t) { Write-Host ""; Write-Host ("=" * 55) -ForegroundColor Cyan; Write-Host " $t" -ForegroundColor Cyan; Write-Host ("=" * 55) -ForegroundColor Cyan }
function Ok($t)    { Write-Host "  OK: $t" -ForegroundColor Green }
function Aviso($t) { Write-Host "  ATENCAO: $t" -ForegroundColor Yellow }
function Erro($t)  { Write-Host "  ERRO: $t" -ForegroundColor Red }
function Pergunta($t) { $r = Read-Host "`n$t (s/n)"; return ($r -eq "s" -or $r -eq "S") }
function Enter($t = "Aperte ENTER para continuar...") { Read-Host "`n$t" | Out-Null }

Clear-Host
Write-Host "Assistente de otimizacao da TV" -ForegroundColor Green
Write-Host "Ele vai: deixar a TV mais rapida, desativar apps inuteis, instalar o"
Write-Host "YouTube sem anuncios e bloquear propagandas. Tudo pode ser desfeito."
Write-Host "Um relatorio fica salvo em: $LOG"
Enter

# ---------------------------------------------------------------- ADB
Passo "1/9  Preparando o ADB"
$temAdb = (Test-Path (Join-Path $env:USERPROFILE "platform-tools\adb.exe")) -or (Test-Path "C:\platform-tools\adb.exe") -or (Get-Command adb -ErrorAction SilentlyContinue)
if (-not $temAdb) {
    try { & (Join-Path $PSScriptRoot "instalar-adb.ps1") } catch { Erro "Nao consegui baixar o ADB. Confira a internet."; Stop-Transcript | Out-Null; exit 1 }
}
. (Join-Path $PSScriptRoot "_comum.ps1")
Ok "ADB pronto ($script:ADB)"

# ---------------------------------------------------------------- Conectar
Passo "2/9  Conectando na TV"
Write-Host "  Na TV: Configuracoes > Rede e Internet > clique na rede conectada"
Write-Host "  e veja o 'Endereco IP' (algo como 192.168.0.25)."
while ($true) {
    $IP = (Read-Host "`nDigite o IP da TV").Trim() -replace ":5555$", ""
    if (-not $IP) { continue }
    $ALVO = "${IP}:5555"
    Invoke-Adb disconnect 2>&1 | Out-Null
    Invoke-Adb connect $ALVO
    for ($i = 0; $i -lt 12; $i++) {
        $E = (Invoke-Adb devices) -join "`n"
        if ($E -match [regex]::Escape($ALVO) + "\s+device") { break }
        if ($E -match [regex]::Escape($ALVO) + "\s+unauthorized") {
            Aviso "OLHE A TV: apareceu 'Permitir depuracao USB?'."
            Aviso "Marque 'Sempre permitir deste computador' e aperte OK."
            Start-Sleep -Seconds 5
        } else { Start-Sleep -Seconds 2; Invoke-Adb connect $ALVO | Out-Null }
    }
    if (((Invoke-Adb devices) -join "`n") -match [regex]::Escape($ALVO) + "\s+device") { Ok "Conectado na TV!"; break }
    Erro "Nao conectou. Confira:"
    Write-Host "   - a TV esta ligada e o IP esta certo?"
    Write-Host "   - a Depuracao USB esta ligada (Opcoes do desenvolvedor)?"
    Write-Host "   - o PC e a TV estao no mesmo Wi-Fi?"
    Write-Host "   - se o Windows perguntou sobre o Firewall, clique em Permitir"
    if (-not (Pergunta "Tentar de novo?")) { Stop-Transcript | Out-Null; exit 1 }
}
function A { & $script:ADB -s $ALVO @args }

# ---------------------------------------------------------------- Diagnostico
Passo "3/9  Conhecendo a TV"
$MODELO = A shell getprop ro.product.model; $MARCA = A shell getprop ro.product.manufacturer
$ANDROID = A shell getprop ro.build.version.release; $ABI = A shell getprop ro.product.cpu.abilist
$GOOGLETV = [bool]((A shell pm list packages com.google.android.apps.tv.launcherx) -match "launcherx")
Write-Host "  Marca/Modelo: $MARCA $MODELO"
Write-Host ("  Android:      $ANDROID   (" + $(if ($GOOGLETV) { "Google TV" } else { "Android TV" }) + ")")
Write-Host "  Arquitetura:  $ABI"
$pastaBk = Join-Path $PASTA "backup"; New-Item -ItemType Directory -Force -Path $pastaBk | Out-Null
$BACKUP = Join-Path $pastaBk ("pacotes-" + (Get-Date -Format "yyyyMMdd-HHmm") + ".txt")
A shell pm list packages | Sort-Object | Out-File -Encoding utf8 $BACKUP
Ok "Lista de apps salva (backup): $BACKUP"

# ---------------------------------------------------------------- Data
Passo "4/9  Conferindo a data e hora da TV"
$tv = [int64](A shell date +%s); $pc = [int64][DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
if ([math]::Abs($tv - $pc) -gt 3600) {
    Aviso ("A data da TV esta errada: " + (A shell date))
    Aviso "Com a data errada, o YouTube e outros apps NAO conectam."
    A shell settings put global auto_time 1
    A shell settings put global auto_time_zone 1
    A shell settings put global ntp_server a.st1.ntp.br
    Aviso "Liguei a hora automatica. Ela corrige ao reiniciar (fazemos no final)."
    Aviso "Se continuar errada: na TV, Configuracoes > Sistema > Data e hora > acerte a mao."
} else { Ok ("Data certa: " + (A shell date)) }

# ---------------------------------------------------------------- Animacoes
Passo "5/9  Deixando a TV mais rapida (animacoes)"
foreach ($k in "window_animation_scale", "transition_animation_scale", "animator_duration_scale") { A shell settings put global $k 0.5 }
Ok "Animacoes encurtadas pela metade."

# ---------------------------------------------------------------- Limpeza
Passo "6/9  Desativando apps inuteis"
$INST = A shell pm list packages
function Tem($p) { return ($INST -contains "package:$p") }
function Desativar($p) { Write-Host "  $p -> " -NoNewline; A shell pm disable-user --user 0 $p }

$seguros = @("tv.alphonso.alphonso_eula", "com.google.android.tv.bugreportsender", "com.google.android.feedback",
             "com.google.android.play.games", "com.google.android.marvin.talkback", "com.android.printspooler")
if (-not $GOOGLETV) { $seguros += "com.google.android.videos" }
$lista = $seguros | Where-Object { Tem $_ }
if ($lista) {
    Write-Host "  Apps que ninguem usa na TV (relatorios, jogos, impressao, rastreamento):"
    $lista | ForEach-Object { Write-Host "   - $_" }
    if (Pergunta "Desativar esses apps?") { $lista | ForEach-Object { Desativar $_ } }
} else { Ok "Nenhum app inutil conhecido encontrado." }

Write-Host "`n  Agora os apps de streaming que vieram instalados."
Write-Host "  Responda 'n' para os que voce NAO usa (eles serao desativados)."
$streaming = [ordered]@{
  "com.netflix.ninja" = "Netflix"; "com.amazon.amazonvideo.livingroom" = "Prime Video"; "com.globo.globotv" = "Globoplay"
  "com.disney.disneyplus" = "Disney+"; "com.wbd.stream" = "Max (HBO)"; "com.spotify.tv.android" = "Spotify"
  "com.google.android.youtube.tvmusic" = "YouTube Music"; "com.pluto.tv" = "Pluto TV"; "com.deezer.android.tv" = "Deezer"
  "com.paramount.android.pplus" = "Paramount+"
}
foreach ($p in $streaming.Keys) {
    if (-not (Tem $p)) { continue }
    if (-not (Pergunta ("Voce usa o " + $streaming[$p] + "?"))) { Desativar $p }
}
A shell pm trim-caches 999G 2>&1 | Out-Null; Ok "Cache dos apps limpo."

# ---------------------------------------------------------------- YouTube
Passo "7/9  YouTube sem anuncios (TizenTube)"
$APK = Get-ChildItem -Path (Join-Path $PASTA "apk") -Filter *.apk -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $APK) { Aviso "Nao achei o APK na pasta 'apk'. Pulando." }
elseif ($ABI -notmatch "armeabi-v7a") {
    Aviso "Esta TV nao roda o APK incluido (arquitetura: $ABI)."
    Aviso "Baixe a versao arm64 em github.com/reisxd/TizenTubeCobalt/releases."
}
elseif (Pergunta "Instalar o YouTube sem anuncios?") {
    Write-Host "  Instalando (pode levar 1 minuto)..."
    $R = (A install -r "$($APK.FullName)" 2>&1 | Out-String)
    if ($R -match "UPDATE_INCOMPATIBLE") {
        A uninstall io.gh.reisxd.tizentube.cobalt | Out-Null
        $R = (A install "$($APK.FullName)" 2>&1 | Out-String)
    }
    if ($R -match "Success") { Ok "Instalado! Ele aparece como TizenTube, com o banner do YouTube." } else { Erro $R.Trim() }
}

# ---------------------------------------------------------------- DNS
Passo "8/9  Bloqueio de propagandas (AdGuard DNS)"
Write-Host "  Bloqueia propagandas e rastreadores em todos os apps da TV."
if (Pergunta "Ativar o bloqueio?") {
    A shell settings put global private_dns_mode hostname
    A shell settings put global private_dns_specifier dns.adguard-dns.com
    Start-Sleep -Seconds 4
    if ((A shell ping -c 2 cdn.jsdelivr.net 2>&1 | Out-String) -match "bytes from") { Ok "Bloqueio ativado e internet funcionando." }
    else {
        A shell settings put global private_dns_mode off
        Aviso "Esta rede nao aceita o bloqueio (ou a data esta errada). Desliguei para nao dar problema."
    }
}

# ---------------------------------------------------------------- Fim
Passo "9/9  Reiniciando a TV"
A reboot
Ok "A TV esta reiniciando. Espere a tela inicial aparecer."
Write-Host ""
Write-Host "PRONTO! Falta so fazer isto com o controle da TV:" -ForegroundColor Green
if ($GOOGLETV) { Write-Host "  - Tela inicial mais leve: Configuracoes > Contas e login > sua conta > ative 'Modo somente apps'." }
Write-Host "  - Abra o TizenTube e entre na sua conta do YouTube."
Write-Host "  - Confira a data: Configuracoes > Sistema > Data e hora."
Write-Host "  - Por seguranca, desligue a 'Depuracao USB' em Opcoes do desenvolvedor."
Write-Host ""
Write-Host "Deu algum problema? O relatorio esta em: $LOG"
Write-Host "Para desfazer: powershell -ExecutionPolicy Bypass -File .\scripts\restaurar.ps1 -Backup `"$BACKUP`""
Stop-Transcript | Out-Null
