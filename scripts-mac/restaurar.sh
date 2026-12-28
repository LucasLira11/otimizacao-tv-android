#!/bin/bash
# Restaura pacotes removidos (comparando com o backup) e oferece reativar os desativados.
# Uso: bash scripts-mac/restaurar.sh pacotes-AAAAMMDD.txt
. "$(dirname "$0")/_comum.sh"
exigir_conectado
BK="${1:?Uso: bash scripts-mac/restaurar.sh ARQUIVO-DE-BACKUP.txt}"
AGORA="$(adb_ shell pm list packages)"
faltou=0
while IFS= read -r l <&3; do
  case "$l" in package:*) ;; *) continue;; esac
  echo "$AGORA" | grep -qx "$l" && continue
  faltou=1; p="${l#package:}"; printf '%s -> ' "$p"; adb_ shell cmd package install-existing "$p"
done 3< "$BK"
[ $faltou = 0 ] && verde "Nenhum pacote do backup esta faltando."
for p in $(adb_ shell pm list packages -d | sed 's/^package://'); do
  printf 'Reativar %s ? (s/N) ' "$p"; read -r r </dev/tty 2>/dev/null || r=n
  [ "$r" = "s" ] && adb_ shell pm enable "$p"
done
verde "Pronto. Reinicie com: adb reboot"
