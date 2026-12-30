#!/usr/bin/env bash
# todo.sh : todas las tomas, con los valores del montaje. Unas tres horas sin tarjeta gráfica.
# Sub: pasos de juego por fotograma; muestras: cuántos de ellos se dibujan. Lo rápido lleva más.
set -eu
cd "$(dirname "$0")"
toma() { GUARDIAS=$1 ./filma.sh "${@:2}"; }
toma 0 s01 8 4
toma 0 s02 8 4
toma 1 s03 8 4
toma 0 s04 8 4
toma 0 s04b 8 4
toma 0 s04b 16 8 37 53
toma 0 s05 8 4
toma 1 s06 8 4
toma 1 s06 32 16 0 24
toma 1 s07 8 4
toma 1 s07 48 24 80 89
toma 1 s08a 8 6
toma 1 s08b 8 6
toma 1 s08c 8 6
toma 0 s09 8 6
toma 1 s10a 8 6
toma 1 s10b 8 6
toma 1 s10c 8 6
toma 0 s11 8 4
toma 0 s11 16 8 66 81
