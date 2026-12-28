#!/bin/bash
# Baixa o ADB oficial do Google para ~/platform-tools (sem Homebrew, sem senha).
# Uso: bash scripts-mac/instalar-adb.sh
set -e
if [ -x "$HOME/platform-tools/adb" ] || command -v adb >/dev/null 2>&1; then
  echo "O ADB ja esta instalado."; exit 0
fi
echo "Baixando o ADB oficial do Google..."
TMP="$(mktemp -d)"
curl -fL --progress-bar -o "$TMP/pt.zip" "https://dl.google.com/android/repository/platform-tools-latest-darwin.zip"
unzip -q -o "$TMP/pt.zip" -d "$HOME"
rm -rf "$TMP"
xattr -dr com.apple.quarantine "$HOME/platform-tools" 2>/dev/null || true
"$HOME/platform-tools/adb" version | head -1
echo "Pronto! ADB instalado em $HOME/platform-tools"
