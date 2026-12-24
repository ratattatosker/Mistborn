#!/bin/bash
# Rehace assets/characters/combate.res. Uso: DATOS=/tmp/golpes tools/golpes/hacer.sh   (LEEME.md)
set -e
cd "$(dirname "$0")/../.."
export DATOS=${DATOS:-/tmp/golpes} CAPTURAS=14_01,14_02,14_03,17_10 SALIDA=${SALIDA:-res://assets/characters/combate.res}
mkdir -p "$DATOS"
for t in ${CAPTURAS//,/ }; do
	[ -s "$DATOS/$t.fbx" ] || curl -sSfL -o "$DATOS/$t.fbx" "https://huggingface.co/datasets/gbionics/cmu-fbx/resolve/main/animations/$t.fbx"
done
juego() { timeout 200 godot --headless --path . -s "tools/golpes/$1" 2>&1 | grep -E 'GOLPES|SCRIPT ERROR|Parse Error'; }
juego lee_capturas.gd
juego lee_personaje.gd
python3 tools/golpes/clips.py
juego escribe.gd
