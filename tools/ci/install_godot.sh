#!/usr/bin/env bash
# Baixa o Godot 4.4.1 padrão do release oficial, confere o SHA-512 fixado e
# exporta GODOT_BIN para os próximos passos do GitHub Actions.
set -euo pipefail

VERSION="4.4.1-stable"
BASE="https://github.com/godotengine/godot/releases/download/${VERSION}"
DEST=".ci/godot"

case "$(uname -s)" in
  Linux*)
    ZIP="Godot_v${VERSION}_linux.x86_64.zip"
    SHA512="ef4e76880a514257175544952c61191106fdef3095b909bafed9fcbeb230c3e5533920a0f3012882dd4bbde83028a67549825794e2d2c3cf76eba7918b71370e"
    BIN="Godot_v${VERSION}_linux.x86_64"
    ;;
  MINGW*|MSYS*|CYGWIN*)
    ZIP="Godot_v${VERSION}_win64.exe.zip"
    SHA512="266978b803f7532edc69bdd5d8c4fdced0ea97aef1224a8879616398a2559e135520e186add06b532aa92bdfeecf6ac024634024de4b3abd69f6c34e6d6d0563"
    BIN="Godot_v${VERSION}_win64_console.exe"
    ;;
  *) echo "Sistema não suportado: $(uname -s)"; exit 1 ;;
esac

# Já tem um Godot 4.4.1 apontado (máquina de desenvolvimento): usa esse.
if [ -n "${GODOT_BIN:-}" ] && [ -x "$GODOT_BIN" ]; then
  "$GODOT_BIN" --version
  return 0 2>/dev/null || exit 0
fi

mkdir -p "$DEST"
if [ ! -f "$DEST/$BIN" ]; then
  curl -fsSL -o "$DEST/$ZIP" "$BASE/$ZIP"
  echo "$SHA512  $DEST/$ZIP" | sha512sum -c -
  unzip -oq "$DEST/$ZIP" -d "$DEST"
  rm "$DEST/$ZIP"
fi
chmod +x "$DEST/$BIN" || true

GODOT_BIN="$(pwd)/$DEST/$BIN"
"$GODOT_BIN" --version
if [ -n "${GITHUB_ENV:-}" ]; then
  echo "GODOT_BIN=$GODOT_BIN" >> "$GITHUB_ENV"
fi
