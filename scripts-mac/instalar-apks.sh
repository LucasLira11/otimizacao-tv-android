#!/bin/bash
# Instala (ou atualiza) todos os .apk de uma pasta.
# Uso: bash scripts-mac/instalar-apks.sh [pasta]   (padrao: ~/Downloads)
. "$(dirname "$0")/_comum.sh"
exigir_conectado
PASTA="${1:-$HOME/Downloads}"
achou=0
for a in "$PASTA"/*.apk; do
  [ -f "$a" ] || continue; achou=1
  printf '%s -> ' "$(basename "$a")"
  SAIDA="$("$ADB" install -r "$a" 2>&1 | tr -d '\r')"
  if echo "$SAIDA" | grep -q Success; then verde "Success"; else
    vermelho "$SAIDA"
    echo "$SAIDA" | grep -q NO_MATCHING_ABIS    && amarelo "  Arquitetura errada (arm x arm64)."
    echo "$SAIDA" | grep -q UPDATE_INCOMPATIBLE && amarelo "  Assinatura diferente: desinstale a versao antiga antes."
    echo "$SAIDA" | grep -q OLDER_SDK           && amarelo "  O app exige um Android mais novo."
  fi
done
[ $achou = 1 ] || vermelho "Nenhum .apk encontrado em $PASTA"
