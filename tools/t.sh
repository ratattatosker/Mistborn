#!/usr/bin/env bash
# Una suite con salida mínima: tools/t.sh <suite> [timeout_s]
# Busca tests/<suite>.tscn, scenes/<suite>.tscn o tests/<suite>.gd (suite de script).
# Imprime solo errores de script, fallos y la línea de resultado; el log entero queda en
# $LOG (por defecto ${TMPDIR:-/tmp}/t_<suite>.log).
set -u
cd "$(dirname "$0")/.." || exit 1
S="${1:?uso: tools/t.sh <suite> [timeout_s]}"
T="${2:-900}"
LOG="${LOG:-${TMPDIR:-/tmp}/t_$S.log}"
if [ -f "tests/$S.tscn" ]; then ARGS=("res://tests/$S.tscn")
elif [ -f "scenes/$S.tscn" ]; then ARGS=("res://scenes/$S.tscn")
elif [ -f "tests/$S.gd" ]; then ARGS=(-s "tests/$S.gd")
else echo "no existe la suite: $S"; exit 2; fi
timeout "$T" "${GODOT:-godot}" --headless --path . "${ARGS[@]}" > "$LOG" 2>&1
rc=$?
grep -aE 'SCRIPT ERROR|Parse Error|\| FAIL \||^FAIL \||"status": "FAIL"|_RESULT \||=== RESULT' -B1 -A1 "$LOG" | grep -vE '^--$|BENCHMARK|^PASS \|' | head -40
[ "$rc" = 124 ] && echo "TIMEOUT ${T}s"
echo "exit=$rc log=$LOG"
