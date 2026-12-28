#!/bin/bash
# Mostra informacoes da TV e salva a lista de pacotes. Nao altera nada.
# Uso: bash scripts-mac/diagnostico.sh
. "$(dirname "$0")/_comum.sh"
exigir_conectado
p() { printf '%-22s %s\n' "$1" "$(adb_ shell getprop "$2")"; }

titulo "Aparelho"
p Fabricante  ro.product.manufacturer
p Modelo      ro.product.model
p Android     ro.build.version.release
p SDK         ro.build.version.sdk
p Arquitetura ro.product.cpu.abilist
p Build       ro.build.display.id

titulo "Data e hora da TV (precisa estar certa!)"
adb_ shell date

titulo "Memoria"
adb_ shell cat /proc/meminfo | head -3

titulo "Armazenamento"
adb_ shell df -h /data

titulo "Animacoes e DNS"
echo "window_animation_scale  $(adb_ shell settings get global window_animation_scale)"
echo "private_dns_mode        $(adb_ shell settings get global private_dns_mode)"
echo "private_dns_specifier   $(adb_ shell settings get global private_dns_specifier)"

titulo "Launcher atual"
adb_ shell cmd package resolve-activity --brief -c android.intent.category.HOME -a android.intent.action.MAIN | tail -1

ARQ="$PWD/pacotes-$(date +%Y%m%d).txt"
echo; salvar_pacotes "$ARQ"
amarelo "Mande esse arquivo para quem esta te ajudando antes de remover qualquer coisa."
