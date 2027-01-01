# Mistborn — Luthadel (prototipo de movimiento alomántico)

Prototipo en Godot 4.8 (Forward+ por defecto; F8 reinicia en Compatibility).
Build actual: ver `BUILD_ID.txt` y `VERSION.txt`.

## Abrir y jugar
- Abre `project.godot` con Godot 4.8 y pulsa F5. La escena principal es `scenes/luthadel.tscn`.
- Por dónde empezar: `00_LEEME_PRIMERO.md`. En el juego, F1 muestra los controles.
- Tutorial jugable: T en el primer arranque, o Esc → Tutorial.

## Documentación
- `CURRENT_DOCUMENTATION_INDEX.md` — qué documento manda en cada tema. Empieza por ahí.
- `docs/INVESTIGACION/00_DECISIONES.md` — lo que ha decidido el director; manda sobre todo lo demás. Las reglas del juego, en `docs/BIBLIA/00_INDICE.md`.
- `PROJECT_STATE.md` — qué se puede jugar hoy. Lo que falta, en `docs/PLAN.md`.
- `CHANGELOG.md` — historial hasta el 2026-12-23. Documentos e informes antiguos: `docs/historico/`.

## Pruebas
- Regresión completa (todas las suites, sin ventana): `tools/run_regression.sh` usa el `godot` del PATH; `tools/run_regression.sh /ruta/a/godot` usa otro binario.
  Imprime PASS/FAIL por suite y termina con código 0 solo si todas pasan.
  GitHub la ejecuta en cada push (`.github/workflows/regression.yml`).
- Números de movimiento, Acero y Hierro (sin pasa/falla): `godot --headless --path . res://tests/feel_metrics_probe.tscn`. Con `-- --legacy` al final mide los números de antes de la investigación de gravedad.
- Sesiones de Claude Code en la nube: el entorno «mistborn» instala Godot 4.8 en `/usr/local/bin/godot` al arrancar (descarga oficial de GitHub, comprobada con SHA-512) e importa el proyecto.
- Pruebas estáticas en Python: `cd tools && python3 -m unittest test_traversal_district_static`.

## Estructura
- `scripts/` — código GDScript. En la raíz, el núcleo: `main.gd`, ajustes, entrada, calidad, tiempo del mundo y renderer. Subcarpetas:
  - `player/` — jugador, cámara, personaje y capa;
  - `allomancy/` — fuerza, apuntado, objetivos, monedas y Foco;
  - `metals/` — Acero, Hierro, Peltre, Estaño, reservas, frascos, vida y agarre;
  - `ui/` — HUD, menús, minimapa y medidor de FPS;
  - `city/` — ciudad, distrito de pruebas y generadores;
  - `atmosphere/` — atmósfera y bruma;
  - `ai/` — guardias;
  - `perception/` — sonido y escucha;
  - `tutorial/` — tutorial.
- `scenes/` — escenas; `tests/` — suites de prueba en Godot; `tools/` — utilidades y pruebas estáticas.
- `assets/` — modelos, audio y texturas; `docs/` — documentación de diseño y por pase.
