#!/usr/bin/env bash
# Roda a suíte gdUnit4 em modo headless.
# Uso: GODOT_BIN=/caminho/godot tools/run_tests.sh [res://test/...]
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GODOT_BIN:?defina GODOT_BIN com o caminho do Godot 4.4.1}"

"$GODOT_BIN" --headless --import >/dev/null 2>&1 || true

# Erro de sintaxe faz o gdUnit4 parar no debugger em vez de falhar; checa antes.
# O --check-only não conhece os autoloads: erros que só citam um autoload são ignorados.
autoloads=$(sed -n '/^\[autoload\]/,/^\[/p' project.godot | sed -n 's/^\([A-Za-z_]*\)=.*/\1/p' | paste -sd'|' -)
status=0
while IFS= read -r file; do
  errors=$("$GODOT_BIN" --headless --check-only --script "res://$file" </dev/null 2>&1 \
    | grep -a "Parse Error\|Compile Error" | grep -avE "Identifier not found: ($autoloads)\b" || true)
  if [ -n "$errors" ]; then
    echo "Erro de sintaxe: $file"
    echo "$errors"
    status=1
  fi
done < <(find sim game presentation ui autoload test -name '*.gd' 2>/dev/null | sort)
[ "$status" -eq 0 ] || exit "$status"

# Um erro de runtime (por exemplo, método que não existe) também para no debugger;
# o timeout transforma o travamento em falha (código 124).
timeout "${TEST_TIMEOUT:-300}" bash addons/gdUnit4/runtest.sh --godot_binary "$GODOT_BIN" --headless --ignoreHeadlessMode -a "${1:-res://test}" </dev/null
