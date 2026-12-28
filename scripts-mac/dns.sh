#!/bin/bash
# Configura o DNS privado da TV.
# Uso: bash scripts-mac/dns.sh adguard | cloudflare | desligar
. "$(dirname "$0")/_comum.sh"
exigir_conectado
case "${1:-}" in
  adguard)    adb_ shell settings put global private_dns_mode hostname
              adb_ shell settings put global private_dns_specifier dns.adguard-dns.com ;;
  cloudflare) adb_ shell settings put global private_dns_mode hostname
              adb_ shell settings put global private_dns_specifier one.one.one.one ;;
  desligar)   adb_ shell settings put global private_dns_mode off ;;
  *) echo "Uso: bash scripts-mac/dns.sh adguard | cloudflare | desligar"; exit 1 ;;
esac
echo "private_dns_mode      = $(adb_ shell settings get global private_dns_mode)"
echo "private_dns_specifier = $(adb_ shell settings get global private_dns_specifier)"
echo; echo "Testando a internet da TV..."; sleep 3
if adb_ shell ping -c 2 cdn.jsdelivr.net 2>&1 | grep -q "bytes from"; then
  verde "OK: a TV esta resolvendo enderecos."
else
  vermelho "FALHOU: a TV nao resolve enderecos com este DNS."
  amarelo "Confira a data da TV (adb shell date) ou rode: bash scripts-mac/dns.sh desligar"
fi
