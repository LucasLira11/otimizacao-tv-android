#!/usr/bin/env bash
# Troca o banner e o icone de um APK de Android TV (ex.: TizenTube) e assina de novo.
#
# Uso:
#   ./aplicar-banner.sh ENTRADA.apk BANNER.png ICONE.png CHAVE.jks [SAIDA.apk]
#
# - BANNER.png: imagem 16:9 (ex.: 640x360). ICONE.png: quadrada (ex.: 512x512).
# - CHAVE.jks: se nao existir, e criada. GUARDE ESSA CHAVE: com ela as proximas
#   versoes instalam por cima (adb install -r) sem perder o login.
# - Senha da chave: variavel KS_PASS (padrao: pede no terminal).
#
# Requisitos (Ubuntu/Debian/WSL):
#   sudo apt install aapt zipalign apksigner default-jre-headless python3-pil zip unzip
set -euo pipefail

if [ $# -lt 4 ]; then
  sed -n '2,13p' "$0"; exit 1
fi

IN=$(realpath "$1"); BANNER=$(realpath "$2"); ICON=$(realpath "$3"); KS=$(realpath -m "$4")
OUT=$(realpath -m "${5:-${IN%.apk}-youtube.apk}")
for t in aapt zipalign apksigner keytool python3 zip unzip; do
  command -v "$t" >/dev/null || { echo "Falta instalar: $t"; exit 1; }
done

if [ -z "${KS_PASS:-}" ]; then
  read -r -s -p "Senha da chave (minimo 6 caracteres): " KS_PASS; echo
fi

WORK=$(mktemp -d); trap 'rm -rf "$WORK"' EXIT
BADGING=$(aapt dump badging "$IN")
ICON_RES=$(echo "$BADGING" | sed -n "s/^application: .* icon='\([^']*\)'.*/\1/p" | head -1)
BANNER_RES=$(echo "$BADGING" | sed -n "s/^application: .* banner='\([^']*\)'.*/\1/p" | head -1)
echo "Pacote: $(echo "$BADGING" | sed -n "s/^package: name='\([^']*\)'.*versionName='\([^']*\)'.*/\1 \2/p")"
echo "Icone:  ${ICON_RES:-nao encontrado}"
echo "Banner: ${BANNER_RES:-nao encontrado}"

# Todos os arquivos com o mesmo nome do icone/banner, em todas as densidades
mapfile -t ALVOS < <(unzip -Z1 "$IN" | while read -r f; do
  b=$(basename "$f")
  { [ -n "$ICON_RES" ] && [ "$b" = "$(basename "$ICON_RES")" ]; } && echo "I $f"
  { [ -n "$BANNER_RES" ] && [ "$b" = "$(basename "$BANNER_RES")" ]; } && echo "B $f"
done)
[ ${#ALVOS[@]} -gt 0 ] || { echo "Nenhum icone/banner encontrado no APK."; exit 1; }

mkdir -p "$WORK/x"
for a in "${ALVOS[@]}"; do unzip -q -o "$IN" "${a#? }" -d "$WORK/x"; done

python3 -I - "$WORK/x" "$BANNER" "$ICON" "${ALVOS[@]}" <<'PY'
import sys
from PIL import Image
base, banner, icon, *alvos = sys.argv[1:]
src = {"B": Image.open(banner).convert("RGBA"), "I": Image.open(icon).convert("RGBA")}
for a in alvos:
    tipo, caminho = a.split(" ", 1)
    f = f"{base}/{caminho}"
    try:
        tam = Image.open(f).size
    except Exception:
        print(f"  pulando (nao e imagem): {caminho}"); continue
    src[tipo].resize(tam, Image.LANCZOS).save(f, "PNG")
    print(f"  trocado: {caminho} {tam}")
PY

cp "$IN" "$WORK/mod.apk"
( cd "$WORK/x" && for a in "${ALVOS[@]}"; do p="${a#? }"; [ -f "$p" ] && zip -q -0 "$WORK/mod.apk" "$p"; done )
zip -q -d "$WORK/mod.apk" 'META-INF/*.SF' 'META-INF/*.RSA' 'META-INF/*.EC' 'META-INF/*.DSA' 'META-INF/MANIFEST.MF' >/dev/null 2>&1 || true
zipalign -f -p 4 "$WORK/mod.apk" "$WORK/aligned.apk"

if [ ! -f "$KS" ]; then
  echo "Criando chave nova em $KS (guarde este arquivo e a senha!)"
  keytool -genkeypair -keystore "$KS" -alias tv -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$KS_PASS" -keypass "$KS_PASS" -dname "CN=TV" >/dev/null 2>&1
fi
ALIAS=$(keytool -list -keystore "$KS" -storepass "$KS_PASS" 2>/dev/null | sed -n 's/^\([^,]*\),.*PrivateKeyEntry.*/\1/p' | head -1)
apksigner sign --ks "$KS" --ks-key-alias "${ALIAS:-tv}" --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" --out "$OUT" "$WORK/aligned.apk"
rm -f "$OUT.idsig"
apksigner verify "$OUT" && echo "Pronto: $OUT"
