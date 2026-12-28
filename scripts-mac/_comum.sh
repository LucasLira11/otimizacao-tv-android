#!/bin/bash
# Funcoes compartilhadas (compativel com o bash 3.2 do macOS). Nao precisa rodar este arquivo.

ADB="$(command -v adb || true)"
for c in /opt/homebrew/bin/adb /usr/local/bin/adb "$HOME/platform-tools/adb"; do
  [ -z "$ADB" ] && [ -x "$c" ] && ADB="$c"
done
if [ -z "$ADB" ]; then
  echo "adb nao encontrado. Rode primeiro: bash scripts-mac/instalar-adb.sh"
  exit 1
fi

vermelho() { printf '\033[31m%s\033[0m\n' "$*"; }
verde()    { printf '\033[32m%s\033[0m\n' "$*"; }
amarelo()  { printf '\033[33m%s\033[0m\n' "$*"; }
titulo()   { printf '\n\033[36m=== %s ===\033[0m\n' "$*"; }

adb_() { "$ADB" "$@" | tr -d '\r'; }

exigir_conectado() {
  local lista
  lista="$("$ADB" devices | tr -d '\r' | sed '1d')"
  if ! echo "$lista" | grep -q "[[:space:]]device$"; then
    vermelho "Nenhuma TV conectada e autorizada."
    echo "$lista" | grep -q unauthorized && amarelo "A TV esta 'unauthorized': aceite o aviso 'Permitir depuracao USB?' na TV."
    amarelo "Rode primeiro: bash scripts-mac/conectar.sh IP-DA-TV"
    exit 1
  fi
}

salvar_pacotes() {
  adb_ shell pm list packages | sort > "$1"
  verde "Lista de pacotes salva em: $1"
}
