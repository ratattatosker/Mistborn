#!/bin/bash
# Los andares de cada clase de persona, a assets/characters/andares.res. LEEME.md dice qué hace falta antes.
set -e
cd "$(dirname "$0")/../.."; export ANDARES="${ANDARES:-/tmp/andares}" DATOS="${DATOS:-/tmp/golpes}"; mkdir -p "$ANDARES/bvh"
[ -f "$DATOS/personaje.json" ] || DATOS="$DATOS" tools/golpes/hacer.sh   # el esqueleto del juego en números
if [ ! -f "$ANDARES/bvh/Frame_Cuts.csv" ]; then
	python3 tools/andares/baja.py "https://zenodo.org/records/8127870/files/100STYLE.zip" Frame_Cuts.csv $(python3 -c "
import json; print(*(x['de'] + '.bvh' for x in json.load(open('tools/andares/lista.json'))))")
fi
OMP_NUM_THREADS=1 python3 tools/andares/andar.py
DATOS="$ANDARES" godot --headless --path . -s tools/andares/escribe.gd | grep -E "ANDARES|ERROR"
cp "$ANDARES/andares.res" assets/characters/andares.res
