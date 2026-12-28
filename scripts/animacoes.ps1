# Ajusta a velocidade das animacoes. 0.5 = mais rapido, 0 = sem animacao, 1 = padrao.
# Uso: .\scripts\animacoes.ps1 [-Escala 0.5]
param([string] $Escala = "0.5")
. "$PSScriptRoot\_comum.ps1"
Assert-Conectado

foreach ($k in "window_animation_scale", "transition_animation_scale", "animator_duration_scale") {
    Invoke-Adb shell settings put global $k $Escala
    $v = Invoke-Adb shell settings get global $k
    Write-Host ("{0,-28} = {1}" -f $k, $v)
}
Write-Host "Pronto." -ForegroundColor Green
