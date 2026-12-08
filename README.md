# Mistborn — Luthadel

Juego en Godot 4.7.2 (GDScript) basado en *Nacidos de la bruma*. Hoy es un distrito de Luthadel de noche, con bruma, donde te mueves con alomancia (Acero, Hierro, Coin Jump), quemas Peltre y Estaño, escuchas la ciudad y esquivas a los guardias.

- **Escena inicial:** `scenes/luthadel.tscn`
- **Renderer:** Compatibility (OpenGL 3). F8 reinicia en Forward+.
- **Equipo objetivo:** i3-7100U + Intel HD 620, 60 FPS con el 3D a ~720p.
- **Estado de cada sistema:** [`PROJECT_STATE.md`](PROJECT_STATE.md). Qué hay en esta build: [`00_LEEME_PRIMERO.md`](00_LEEME_PRIMERO.md).

## Controles

| Tecla | Acción |
|---|---|
| WASD · Shift · Espacio | moverse · correr · saltar / Coin Jump |
| Z | agacharse |
| Q / E | Acero (empujar) / Hierro (tirar) |
| V | Visión alomántica; con otro metal elegido, quemarlo o apagarlo |
| Ctrl (mantener) | Foco (tiempo bala); con otro metal elegido, avivarlo |
| Tab (mantener) | rueda de metales; suelta para elegir, Esc cancela |
| R | quemar Peltre |
| F (mantener) | escuchar |
| G | beber un frasco / descansar en un refugio |
| Rueda del ratón · botón central · X | cambiar, fijar, soltar objetivo |
| F1 ayuda · F3 depuración · F9 benchmark · F10 ambiente · Esc opciones | |

## Ejecutar las pruebas

Cada suite corre el motor de verdad, sin ventana:

```sh
godot --headless --path . res://scenes/player_core_playtest.tscn
godot --headless --path . res://tests/traversal_feel_pass_playtest.tscn
godot --headless --path . res://tests/pass17_systems_playtest.tscn
godot --headless --path . res://tests/pass18_city_playtest.tscn
godot --headless --path . res://tests/pass19_pewter_playtest.tscn
godot --headless --path . res://tests/pass20_systems_playtest.tscn
godot --headless --path . res://tests/pass20_city_playtest.tscn
godot --headless --path . res://tests/pass21_guards_playtest.tscn
godot --headless --path . res://tests/pass21_city_guards.tscn
```

Cada una imprime una línea `…RESULT | passed=N | failed=M` y sale con código 1 si algo falla. Las capturas (`tests/*_screenshot_probe.tscn`) necesitan una ventana o `xvfb-run`.

## Para quien toca el código

- Arquitectura y flujo de datos: [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)
- Vocabulario del proyecto: [`docs/GLOSSARY.md`](docs/GLOSSARY.md)
- Decisiones de arquitectura: [`docs/adr/`](docs/adr/)
- Índice de documentos vigentes: [`CURRENT_DOCUMENTATION_INDEX.md`](CURRENT_DOCUMENTATION_INDEX.md). Lo antiguo está en `docs/historico/`.
- Hook de pre-commit que comprueba el GDScript: `git config core.hooksPath .githooks`
