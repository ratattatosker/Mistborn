#!/usr/bin/env bash
# filma.sh <toma> <sub> <muestras> [desde hasta] : filma una toma con el juego y la deja en $TRAILER/final/<vídeo>.mkv
#   con desde y hasta, solo esos fotogramas, en final/<vídeo>.p<desde>.mkv: monta.py los pone en su sitio
#   CADA=12 filma.sh <toma> : vista previa, uno de cada 12 fotogramas a PNG en $TRAILER/previa
# GUARDIAS=1 : con guardias en la ciudad. ANCHO y ALTO : otro tamaño.
set -eu
cd "$(dirname "$0")/../.."
: "${TRAILER:?carpeta de trabajo, fuera del repositorio}"
A=${ANCHO:-1920}; L=${ALTO:-804}; CADA=${CADA:-0}; SUB=${2:-2}
if [ "$CADA" = 0 ]; then SALE=$(mktemp -d "$TRAILER/toma.XXXX"); else SALE=$TRAILER/previa; fi
mkdir -p "$SALE" "$TRAILER/final"
[ -n "${4:-}" ] && export DESDEF=$4 LIMITE=$5
MONEDA=$TRAILER/moneda SALE=$SALE TOMAS=$1 CADA=$CADA SUB=$SUB MUESTRAS=${3:-1} ANCHO=$A ALTO=$L GUARDIAS=${GUARDIAS:-0} SINMSAA=1 \
	xvfb-run -a -s "-screen 0 ${A}x${L}x24" "${GODOT:-godot}" --path . --audio-driver Dummy --resolution "${A}x$L" \
	--fixed-fps $((24 * SUB)) -s res://tools/trailer/rodaje.gd 2>&1 | { grep -E "TOMA|SCRIPT ERROR|Parse|Invalid|SHADER|rror:" || true; }
[ "$CADA" = 0 ] || exit 0
for v in "$SALE"/*.mkv; do
	until [ -f "$v.ok" ]; do sleep 1; done   # tubo.py termina después que el juego
	n=$(basename "$v" .mkv)
	echo "$n $(cat "$v.ok") fotogramas"
	mv "$v" "$TRAILER/final/$n${4:+.p$4}.mkv"
done
rm -r "$SALE"
