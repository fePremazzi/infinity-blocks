#!/usr/bin/env bash
# Instala os templates de exportação padrão do Godot 4.4.1 (só os do Windows x86_64) onde o
# Godot os procura. Baixa o .tpz do release oficial e confere o SHA-512 fixado. O .tpz fica em
# .ci/ (cache do CI); os templates mono que já existirem não são tocados.
set -euo pipefail

VERSION="4.4.1-stable"
TPZ="Godot_v${VERSION}_export_templates.tpz"
SHA512="8f461c7d6e91a0fbabfc95b1e4ca70ff1732c6f2920956a16b086ec2a85b5f7e238baf4dbce60dcc5630fae3bcb9a1fa2ae2027b92cb495c02d082705715e441"
URL="https://github.com/godotengine/godot/releases/download/${VERSION}/${TPZ}"

case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) DEST="$(cygpath -u "$APPDATA")/Godot/export_templates/4.4.1.stable" ;;
  Linux*) DEST="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.4.1.stable" ;;
  *) echo "Sistema não suportado: $(uname -s)"; exit 1 ;;
esac

if [ -f "$DEST/windows_release_x86_64.exe" ]; then
  echo "templates já instalados em $DEST"
  exit 0
fi
mkdir -p .ci "$DEST"
if [ ! -f ".ci/$TPZ" ]; then
  echo "baixando $TPZ (~1 GB)…"
  curl -fSL -o ".ci/$TPZ.part" "$URL"
  mv ".ci/$TPZ.part" ".ci/$TPZ"
fi
echo "$SHA512  .ci/$TPZ" | sha512sum -c -
unzip -joq ".ci/$TPZ" "templates/windows_release_x86_64.exe" "templates/windows_debug_x86_64.exe" "templates/version.txt" -d "$DEST"
echo "templates instalados em $DEST"
