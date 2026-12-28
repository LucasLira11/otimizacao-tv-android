#!/bin/bash
# Desativa (disable-user) os pacotes de um arquivo, um por linha. Pergunta antes de cada um.
# Linhas vazias ou com # sao ignoradas. Desfazer: adb shell pm enable PACOTE
# Uso: bash scripts-mac/desativar-lista.sh minha-lista.txt
. "$(dirname "$0")/_comum.sh"
exigir_conectado
ARQ="${1:?Uso: bash scripts-mac/desativar-lista.sh minha-lista.txt}"

PROIBIDOS=" android com.android.systemui com.android.tv.settings com.android.vending com.google.android.gms com.google.android.gsf com.google.android.tungsten.setupwraith com.google.android.tvlauncher com.google.android.apps.tv.launcherx com.google.android.inputmethod.latin com.google.android.webview com.google.android.tv.remote.service com.android.location.fused com.tcl.tv com.tcl.tvinput com.tcl.suspension com.tcl.autopair "
PERIGO='launcher|providers|mediatek|mtk|mstar|realtek|amlogic|droidlogic|hdmi|cec|bluetooth|inputmethod|keyboard|setupwizard'

salvar_pacotes "$PWD/pacotes-antes-de-desativar-$(date +%Y%m%d-%H%M).txt"
INSTALADOS="$(adb_ shell pm list packages)"

while IFS= read -r linha <&3 || [ -n "$linha" ]; do
  p="$(echo "$linha" | sed 's/^package://; s/[[:space:]]//g')"
  case "$p" in ""|\#*) continue;; esac
  if echo "$PROIBIDOS" | grep -q " $p "; then vermelho "$p -> PULADO (essencial)"; continue; fi
  if echo "$p" | grep -Eq "$PERIGO"; then vermelho "$p -> PULADO (parece sistema/hardware)"; continue; fi
  if ! echo "$INSTALADOS" | grep -qx "package:$p"; then echo "$p -> nao existe nesta TV"; continue; fi
  printf 'Desativar %s ? (s/N) ' "$p"; read -r r
  [ "$r" = "s" ] || continue
  printf '%s -> ' "$p"; adb_ shell pm disable-user --user 0 "$p"
done 3< "$ARQ"
verde "Pronto. Teste a TV (controle, entradas HDMI, volume)."
