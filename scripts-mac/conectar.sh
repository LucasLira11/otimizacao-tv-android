#!/bin/bash
# Conecta o ADB a TV pelo Wi-Fi (ou pelo Tailscale).
# Uso: bash scripts-mac/conectar.sh 192.168.0.25 [porta]
. "$(dirname "$0")/_comum.sh"
IP="${1:?Uso: bash scripts-mac/conectar.sh IP-DA-TV [porta]}"; PORTA="${2:-5555}"

echo "Conectando em $IP:$PORTA ..."
adb_ connect "$IP:$PORTA"
sleep 2
ESTADO="$(adb_ devices)"; echo "$ESTADO"
if echo "$ESTADO" | grep -q "$IP:$PORTA[[:space:]]*device$"; then
  verde "Conectado e autorizado!"
elif echo "$ESTADO" | grep -q unauthorized; then
  amarelo "Olhe a TV: aceite 'Permitir depuracao USB?' marcando 'Sempre permitir'. Depois rode de novo."
else
  vermelho "Nao conectou. Confira: TV acordada, IP certo, Depuracao USB ligada, mesma rede."
  amarelo "No Mac: Ajustes do Sistema > Privacidade e Seguranca > Rede Local > deixe o Terminal LIGADO."
fi
