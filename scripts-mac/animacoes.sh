#!/bin/bash
# Ajusta as animacoes. 0.5 = mais rapido (padrao), 0 = sem animacao, 1 = normal.
# Uso: bash scripts-mac/animacoes.sh [escala]
. "$(dirname "$0")/_comum.sh"
exigir_conectado
E="${1:-0.5}"
for k in window_animation_scale transition_animation_scale animator_duration_scale; do
  adb_ shell settings put global "$k" "$E"
  printf '%-28s = %s\n' "$k" "$(adb_ shell settings get global "$k")"
done
verde "Pronto."
