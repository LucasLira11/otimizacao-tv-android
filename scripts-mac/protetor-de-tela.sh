#!/bin/bash
# Ativa o protetor de tela "Modo Ambiente" (fotos).
# Uso: bash scripts-mac/protetor-de-tela.sh [minutos]   (padrao 10)
. "$(dirname "$0")/_comum.sh"
exigir_conectado
MIN="${1:-10}"
if ! adb_ shell pm list packages com.google.android.backdrop | grep -q backdrop; then
  vermelho "O Modo Ambiente (com.google.android.backdrop) nao esta instalado nesta TV."; exit 1
fi
adb_ shell settings put secure screensaver_enabled 1
adb_ shell settings put secure screensaver_components com.google.android.backdrop/.Backdrop
adb_ shell settings put system screen_off_timeout $((MIN * 60000))
echo "Protetor de tela: $(adb_ shell settings get secure screensaver_components) (liga depois de $MIN min)"
echo "Testando agora (aperte qualquer botao do controle para sair)..."
adb_ shell am start -n com.android.systemui/.Somnambulator >/dev/null
