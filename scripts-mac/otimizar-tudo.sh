#!/bin/bash
# ASSISTENTE DE OTIMIZACAO DA TV (macOS)
# Faz tudo com perguntas simples. Nada e removido de verdade: os apps sao
# apenas DESATIVADOS e voltam com o script restaurar.sh.
# Uso: bash scripts-mac/otimizar-tudo.sh

PASTA="$(cd "$(dirname "$0")/.." && pwd)"
LOG="$PASTA/relatorio-$(date +%Y%m%d-%H%M).txt"
exec > >(tee -a "$LOG") 2>&1

c() { printf '\033[%sm%s\033[0m\n' "$1" "$2"; }
passo() { echo; c "1;36" "==================================================="; c "1;36" " $*"; c "1;36" "==================================================="; }
ok() { c 32 "  OK: $*"; }
aviso() { c 33 "  ATENCAO: $*"; }
erro() { c 31 "  ERRO: $*"; }
pergunta() { local r; printf '\n\033[1m%s (s/n) \033[0m' "$1"; { read -r r </dev/tty || read -r r; } 2>/dev/null; [ "$r" = "s" ] || [ "$r" = "S" ]; }
enter() { printf '\n\033[1m%s\033[0m' "${1:-Aperte ENTER para continuar...}"; { read -r _ </dev/tty || read -r _; } 2>/dev/null; }

clear
c "1;32" "Assistente de otimizacao da TV"
echo "Ele vai: deixar a TV mais rapida, desativar apps inuteis, instalar o"
echo "YouTube sem anuncios e bloquear propagandas. Tudo pode ser desfeito."
echo "Um relatorio fica salvo em: $LOG"
enter

# ---------------------------------------------------------------- ADB
passo "1/9  Preparando o ADB"
if ! command -v adb >/dev/null 2>&1 && [ ! -x "$HOME/platform-tools/adb" ]; then
  bash "$PASTA/scripts-mac/instalar-adb.sh" || { erro "Nao consegui baixar o ADB. Confira a internet."; exit 1; }
fi
. "$PASTA/scripts-mac/_comum.sh"
ok "ADB pronto ($ADB)"

# ---------------------------------------------------------------- Conectar
passo "2/9  Conectando na TV"
echo "  Na TV: Configuracoes > Rede e Internet > clique na rede conectada"
echo "  e veja o 'Endereco IP' (algo como 192.168.0.25)."
while true; do
  printf '\n\033[1mDigite o IP da TV: \033[0m'; { read -r IP </dev/tty || read -r IP; } 2>/dev/null
  IP="$(echo "$IP" | tr -d ' ')"; IP="${IP%:5555}"
  [ -n "$IP" ] || continue
  adb_ disconnect >/dev/null 2>&1
  adb_ connect "$IP:5555"
  for i in 1 2 3 4 5 6 7 8 9 10 11 12; do
    E="$(adb_ devices)"
    echo "$E" | grep -q "$IP:5555[[:space:]]*device$" && break
    if echo "$E" | grep -q "$IP:5555[[:space:]]*unauthorized"; then
      aviso "OLHE A TV: apareceu 'Permitir depuracao USB?'."
      aviso "Marque 'Sempre permitir deste computador' e aperte OK."
      sleep 5
    else
      sleep 2; adb_ connect "$IP:5555" >/dev/null
    fi
  done
  if adb_ devices | grep -q "$IP:5555[[:space:]]*device$"; then ok "Conectado na TV!"; break; fi
  erro "Nao conectou. Confira:"
  echo "   - a TV esta ligada e o IP esta certo?"
  echo "   - a Depuracao USB esta ligada (Opcoes do desenvolvedor)?"
  echo "   - o Mac e a TV estao no mesmo Wi-Fi?"
  echo "   - Mac: Ajustes do Sistema > Privacidade e Seguranca > Rede Local > Terminal LIGADO"
  pergunta "Tentar de novo?" || exit 1
done
a() { adb_ -s "$IP:5555" "$@"; }

# ---------------------------------------------------------------- Diagnostico
passo "3/9  Conhecendo a TV"
MODELO="$(a shell getprop ro.product.model)"; MARCA="$(a shell getprop ro.product.manufacturer)"
ANDROID="$(a shell getprop ro.build.version.release)"; ABI="$(a shell getprop ro.product.cpu.abilist)"
GOOGLETV=0; a shell pm list packages com.google.android.apps.tv.launcherx | grep -q launcherx && GOOGLETV=1
echo "  Marca/Modelo: $MARCA $MODELO"
echo "  Android:      $ANDROID   ($( [ $GOOGLETV = 1 ] && echo 'Google TV' || echo 'Android TV'))"
echo "  Arquitetura:  $ABI"
mkdir -p "$PASTA/backup"
BACKUP="$PASTA/backup/pacotes-$(date +%Y%m%d-%H%M).txt"
a shell pm list packages | sort > "$BACKUP"
ok "Lista de apps salva (backup): $BACKUP"

# ---------------------------------------------------------------- Data
passo "4/9  Conferindo a data e hora da TV"
TV=$(a shell date +%s); MAC=$(date +%s); DIF=$(( TV > MAC ? TV - MAC : MAC - TV ))
if [ "$DIF" -gt 3600 ]; then
  aviso "A data da TV esta errada: $(a shell date)"
  aviso "Com a data errada, o YouTube e outros apps NAO conectam."
  a shell settings put global auto_time 1
  a shell settings put global auto_time_zone 1
  a shell settings put global ntp_server a.st1.ntp.br
  aviso "Liguei a hora automatica. Ela corrige ao reiniciar (fazemos no final)."
  aviso "Se continuar errada: na TV, Configuracoes > Sistema > Data e hora > acerte a mao."
else
  ok "Data certa: $(a shell date)"
fi

# ---------------------------------------------------------------- Animacoes
passo "5/9  Deixando a TV mais rapida (animacoes)"
for k in window_animation_scale transition_animation_scale animator_duration_scale; do
  a shell settings put global "$k" 0.5
done
ok "Animacoes encurtadas pela metade."

# ---------------------------------------------------------------- Limpeza
passo "6/9  Desativando apps inuteis"
INST="$(a shell pm list packages)"
tem() { echo "$INST" | grep -qx "package:$1"; }
desativar() { printf '  %s -> ' "$1"; a shell pm disable-user --user 0 "$1"; }

SEGUROS="tv.alphonso.alphonso_eula com.google.android.tv.bugreportsender com.google.android.feedback com.google.android.play.games com.google.android.marvin.talkback com.android.printspooler"
[ $GOOGLETV = 0 ] && SEGUROS="$SEGUROS com.google.android.videos"
LISTA=""; for p in $SEGUROS; do tem "$p" && LISTA="$LISTA $p"; done
if [ -n "$LISTA" ]; then
  echo "  Apps que ninguem usa na TV (relatorios, jogos, impressao, rastreamento):"
  for p in $LISTA; do echo "   - $p"; done
  if pergunta "Desativar esses apps?"; then for p in $LISTA; do desativar "$p"; done; fi
else
  ok "Nenhum app inutil conhecido encontrado."
fi

echo; echo "  Agora os apps de streaming que vieram instalados."
echo "  Responda 'n' para os que voce NAO usa (eles serao desativados)."
for par in "com.netflix.ninja:Netflix" "com.amazon.amazonvideo.livingroom:Prime Video" "com.globo.globotv:Globoplay" \
           "com.disney.disneyplus:Disney+" "com.wbd.stream:Max (HBO)" "com.spotify.tv.android:Spotify" \
           "com.google.android.youtube.tvmusic:YouTube Music" \
           "com.pluto.tv:Pluto TV" "com.deezer.android.tv:Deezer" "com.paramount.android.pplus:Paramount+"; do
  p="${par%%:*}"; nome="${par#*:}"
  tem "$p" || continue
  if ! pergunta "Voce usa o $nome?"; then desativar "$p"; fi
done
a shell pm trim-caches 999G >/dev/null 2>&1 && ok "Cache dos apps limpo."

# ---------------------------------------------------------------- YouTube
passo "7/9  YouTube sem anuncios (TizenTube)"
APK="$(ls "$PASTA"/apk/*.apk 2>/dev/null | head -1)"
if [ -z "$APK" ]; then
  aviso "Nao achei o APK na pasta 'apk'. Pulando."
elif ! echo "$ABI" | grep -q "armeabi-v7a"; then
  aviso "Esta TV nao roda o APK incluido (arquitetura: $ABI)."
  aviso "Baixe a versao arm64 em github.com/reisxd/TizenTubeCobalt/releases."
elif pergunta "Instalar o YouTube sem anuncios?"; then
  echo "  Instalando (pode levar 1 minuto)..."
  R="$(a install -r "$APK" 2>&1)"
  if echo "$R" | grep -q UPDATE_INCOMPATIBLE; then
    a uninstall io.gh.reisxd.tizentube.cobalt >/dev/null; R="$(a install "$APK" 2>&1)"
  fi
  if echo "$R" | grep -q Success; then ok "Instalado! Ele aparece como TizenTube, com o banner do YouTube."
  else erro "$R"; fi
fi

# ---------------------------------------------------------------- DNS
passo "8/9  Bloqueio de propagandas (AdGuard DNS)"
echo "  Bloqueia propagandas e rastreadores em todos os apps da TV."
if pergunta "Ativar o bloqueio?"; then
  a shell settings put global private_dns_mode hostname
  a shell settings put global private_dns_specifier dns.adguard-dns.com
  sleep 4
  if a shell ping -c 2 cdn.jsdelivr.net 2>&1 | grep -q "bytes from"; then
    ok "Bloqueio ativado e internet funcionando."
  else
    a shell settings put global private_dns_mode off
    aviso "Esta rede nao aceita o bloqueio (ou a data esta errada). Desliguei para nao dar problema."
  fi
fi

# ---------------------------------------------------------------- Fim
passo "9/9  Reiniciando a TV"
a reboot
ok "A TV esta reiniciando. Espere a tela inicial aparecer."
echo
c "1;32" "PRONTO! Falta so fazer isto com o controle da TV:"
[ $GOOGLETV = 1 ] && echo "  - Tela inicial mais leve: Configuracoes > Contas e login > sua conta > ative 'Modo somente apps'."
echo "  - Abra o TizenTube e entre na sua conta do YouTube."
echo "  - Confira a data: Configuracoes > Sistema > Data e hora."
echo "  - Por seguranca, desligue a 'Depuracao USB' em Opcoes do desenvolvedor."
echo
echo "Deu algum problema? O relatorio esta em: $LOG"
echo "Para desfazer tudo: bash scripts-mac/restaurar.sh \"$BACKUP\""
enter "Aperte ENTER para fechar."
