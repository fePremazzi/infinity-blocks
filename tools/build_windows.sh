#!/usr/bin/env bash
# Build Windows (fatia 9): exporta o preset "Windows", aplica ícone e metadados com o rcedit,
# roda o jogo exportado em headless para pegar arquivo faltando no .pck e monta o zip.
# Uso: tools/build_windows.sh [versão]   (sem versão: a da tag do git, sem o "v")
# Precisa do Git Bash no Windows (o rcedit e o .exe exportado são do Windows).
set -euo pipefail
cd "$(dirname "$0")/.."

GAME_VERSION="${1:-$(git describe --tags --abbrev=0 2>/dev/null | sed 's/^v//' || true)}"
GAME_VERSION="${GAME_VERSION:-0.0.0-dev}"
OUT="build/windows"
ZIP_PATH="build/InfinityBlocks-v${GAME_VERSION}-windows.zip"
RCEDIT_URL="https://github.com/electron/rcedit/releases/download/v2.0.0/rcedit-x64.exe"
RCEDIT_SHA256="3e7801db1a5edbec91b49a24a094aad776cb4515488ea5a4ca2289c400eade2a"
RCEDIT=".ci/tools/rcedit-x64.exe"

# Godot e templates (num subshell: o instalador tem variáveis próprias).
GODOT_BIN="$(bash -c 'source tools/ci/install_godot.sh >/dev/null && echo "$GODOT_BIN"')"
bash tools/ci/install_templates.sh

# rcedit, conferido pelo SHA-256.
mkdir -p .ci/tools
[ -f "$RCEDIT" ] || curl -fsSL -o "$RCEDIT" "$RCEDIT_URL"
echo "$RCEDIT_SHA256  $RCEDIT" | sha256sum -c -

# Versão do jogo vinda da tag, só durante a exportação.
cp project.godot .ci/project.godot.bak
trap 'mv .ci/project.godot.bak project.godot' EXIT
sed -i "s/^config\/version=.*/config\/version=\"${GAME_VERSION}\"/" project.godot

rm -rf "$OUT" && mkdir -p "$OUT" build
"$GODOT_BIN" --headless --path . --import >/dev/null 2>&1 || true
"$GODOT_BIN" --headless --path . --export-release "Windows" "$OUT/InfinityBlocks.exe" > build/export.log 2>&1 || { tail -40 build/export.log; exit 1; }
[ -f "$OUT/InfinityBlocks.exe" ] && [ -f "$OUT/InfinityBlocks.pck" ] || { echo "exportação não gerou .exe e .pck"; exit 1; }

# Ícone e metadados. A versão de arquivo do Windows só aceita números: X.Y.Z.0.
NUMERIC="$(echo "$GAME_VERSION" | sed -E 's/^([0-9]+\.[0-9]+\.[0-9]+).*/\1/').0"
"$RCEDIT" "$OUT/InfinityBlocks.exe" \
  --set-icon assets/icons/icon.ico \
  --set-file-version "$NUMERIC" --set-product-version "$GAME_VERSION" \
  --set-version-string ProductName "Infinity Blocks" \
  --set-version-string FileDescription "Infinity Blocks" \
  --set-version-string CompanyName "fePremazzi" \
  --set-version-string LegalCopyright "© fePremazzi" \
  --set-version-string OriginalFilename "InfinityBlocks.exe"

# Fumaça: o jogo exportado abre, roda 300 frames e sai sem erro de script.
LOG="build/smoke.log"
set +e
"$OUT/InfinityBlocks.exe" --headless --quit-after 300 > "$LOG" 2>&1
CODE=$?
set -e
if [ "$CODE" -ne 0 ] || grep -qE "SCRIPT ERROR|Parse Error|Failed to load|Cannot open file" "$LOG"; then
  echo "fumaça falhou (saída $CODE):"; cat "$LOG"; exit 1
fi
grep -q "Infinity Blocks v${GAME_VERSION}" "$LOG" || { echo "a versão do build não é ${GAME_VERSION}:"; cat "$LOG"; exit 1; }

rm -f "$ZIP_PATH"
(cd "$OUT" && python -I -m zipfile -c "../$(basename "$ZIP_PATH")" InfinityBlocks.exe InfinityBlocks.pck)
echo "pronto: $ZIP_PATH"
