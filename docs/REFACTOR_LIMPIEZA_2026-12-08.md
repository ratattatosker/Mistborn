# Limpieza del código y de la documentación — 2026-12-08

Refactorización interna sin cambios de comportamiento. No cambia mecánicas, valores de juego, textos visibles ni escenas.
Punto de restauración: etiqueta local `pre-refactor-2026-12-08` (commit `4c795cc`, build Pass 25).

## Cómo se comprobó

- Antes de borrar algo se buscó su nombre en todo el repositorio (`.gd`, `.tscn`, `.tres`, `.py`, `.cfg`, `.md`), incluidas las llamadas por cadena (`call("…")`, `has_method("…")`, `get("…")`).
- Tras cada lote se cargaron todos los `.gd`, `.tscn` y `.gdshader` con Godot 4.7.2 (149 archivos en la primera tanda y 144 tras la segunda, 0 fallos) y se ejecutó `tools/run_regression.sh`. Tras mover los scripts arrancaron sin errores las cinco escenas jugables: `luthadel`, `tutorial`, `traversal_test`, `playground` y `agent_runtime`.
- Estado final: 17 suites, 0 fallos, y en cada suite el mismo número de casos superados que antes de empezar. Pruebas en Python: todas pasan.
- En la ejecución tras el lote 1 falló una vez `pass21_city_guards`. Es intermitente y ya fallaba antes de la limpieza (ver «Problemas que quedan»).

## Registro de borrados

### Funciones sin ninguna llamada

| Archivo | Función | Líneas | Por qué estaba muerta |
|---|---|---|---|
| `scripts/allomancy/targetable.gd` | `apply_allomantic_impulse_interaction` | 69 | Modelo de impulso discreto, sustituido por la interacción sostenida |
| `scripts/allomancy/targetable.gd` | `execute_allomantic_action` | 3 | Entrada del mismo modelo antiguo |
| `scripts/allomancy/targetable.gd` | `get_allomantic_reaction_shares` | 14 | Reparto de reacción del modelo antiguo |
| `scripts/allomancy/targetable.gd` | `is_actor_on_stand_surface` | 24 | Sin llamadas |
| `scripts/allomancy/targetable.gd` | `get_allomantic_action_distance` | 8 | Sin llamadas |
| `scripts/allomancy/targetable.gd` | `get_mount_stand_point` | 3 | Sin llamadas |
| `scripts/allomancy/targetable.gd` | `get_allomantic_stand_point` | 21 | Solo la usaba código borrado de esta lista |
| `scripts/allomancy/targetable.gd` | `_collision_top_y` | 14 | Solo la usaba `get_allomantic_stand_point` |
| `scripts/allomancy/coin.gd` | `launch_physical_projectile` | 23 | Lanzador antiguo; el vigente es el de la línea ~214 |
| `scripts/allomancy/coin.gd` | `is_projectile_active` | 3 | Sin llamadas |
| `scripts/allomancy/traversal_controller.gd` | `try_spend_coin_for_projectile` | 9 | Copia exacta de `try_spend_coin_for_steel_interaction` |
| `scripts/player/player_controller.gd` | `apply_allomantic_anchor_response` | 11 | Gancho de compatibilidad para objetivos antiguos |
| `scripts/player/player_controller.gd` | `apply_allomantic_impulse` | 15 | Solo lo usaba el modelo de impulso borrado |
| `scripts/player/player_controller.gd` | `set_allomantic_action_active` | 3 | La variable se asigna directamente en todos los sitios |
| `scripts/player/external_character.gd` | `set_focus_paused` | 11 | Pausa de animación del Foco antiguo; nunca se llamaba |
| `scripts/metals/steel_controller.gd` | `_get_web_origin` | 11 | Privada, sin llamadas |
| `scripts/ui/minimap.gd` | `_draw_world_line` | 11 | Privada, sin llamadas |
| `scripts/tutorial/tutorial_course.gd` | `_bollard` | 9 | Privada, sin llamadas |
| `scripts/allomancy/targeting_controller.gd` | `_get_sight_occlusion_factor` | 7 | Privada, sin llamadas |
| `scripts/allomancy/targeting_controller.gd` | `_is_action_candidate_valid` | 7 | Privada, sin llamadas |

### Constantes, variables y exports

| Archivo | Símbolo | Motivo |
|---|---|---|
| `scripts/allomancy/allomantic_force_model.gd` | `DISCRETE_PULSE_DURATION` | Solo la usaba `apply_allomantic_impulse_interaction` |
| `scripts/ui/allomancy_hud.gd` | `COL_BLUE_SOFT` | Sin uso |
| `scripts/city/luthadel_district.gd` | `ROAD` | Sin uso |
| `scripts/metals/allomancy_router.gd` | `PAIR_OF` | Sin uso |
| `scripts/player/player_controller.gd` | `@export allomantic_air_turn_rate`, `@export iron_release_cancels_lock_on_impact` | Nadie los leía ni los fijaba (ninguna escena los cambia) |
| `scripts/allomancy/targeting_controller.gd` | `@export selected_line_width` | Nadie lo leía |
| `scripts/allomancy/coin.gd` | `@export world_coin_selection_priority` | Nadie lo leía |
| `scripts/metals/pewter_controller.gd` | propiedad `drag_speed_multiplier` | «Para llamadas de Pass 19» que ya no existen |
| `scripts/city/luthadel_district.gd` | `_glint_boost` | Solo se escribía |
| `scripts/player/external_character.gd` | `_fallback_animation_names` | Solo se escribía |
| `scripts/player/external_character.gd` | `_focus_animation_paused`, `_focus_saved_animation_speed` | Siempre `false`/sin leer tras borrar `set_focus_paused`; se quitaron también sus dos comprobaciones, que siempre daban `false` |
| `scripts/city/traversal_test_district.gd` | `_detailed_building_count` | Solo se escribía |
| `scripts/input_setup.gd` | borrado de las acciones `dash`, `mode_wheel`, `toggle_aim_mode` | Ninguna fuente crea esas acciones (ni `project.godot` ni el código), así que el borrado no hacía nada |

### Archivos

| Archivo | Motivo |
|---|---|
| `tools/capture_architecture_style.gd.uid` | `.uid` huérfano: su `.gd` no existe |
| `MISTBORN_PASS_05_VALIDATION_REPORT.md` (raíz) | Idéntico byte a byte a la copia de `docs/`, que se movió a `docs/historico/` |
| `PLAYER_CORE_REPAIR_REPORT_PASS_05.md` (raíz) | Idéntico byte a byte a `docs/PLAYER_CORE_REPAIR_PASS_05.md`, que se movió a `docs/historico/` |
| `docs/CHANGELOG.md` | Su contenido (entradas sin fecha de Iron) se pasó al final de `CHANGELOG.md` |

## Movimientos

A `docs/historico/`:
- los informes de validación de Pass 05 y Pass 07 a Pass 13;
- `PERFORMANCE_OPTIMIZATION_PASS_08.md`, `PLAYER_CORE_REPAIR_PASS_05.md` y `VALIDATION_REPORT.md`;
- `BUILD_BASELINE_HOUSE_LIBRARY_V0.3.txt` y `BUILD_BASELINE_HOUSE_LIBRARY_V0.3_REPAIRED.md`;
- `README.md` de Pass 13, como `README_PASS_13.md`; hay un `README.md` nuevo y corto;
- las secciones de Pass 04 a Pass 21 de `00_LEEME_PRIMERO.md`, como `LEEME_PASADAS_04_A_21.md`.

Ningún código ni escena referenciaba estos archivos. Los enlaces de los documentos se actualizaron, y no hay ningún enlace roto nuevo.

## Duplicados unificados

- `scripts/quality_manager.gd`: la clase interna `GameSettingsFallback` era una copia a mano del preset Medio. Ahora el respaldo lee `PRESETS[QUALITY_MEDIUM]` de `scripts/game_settings.gd`. Se comprobó que los 17 valores son idénticos.
- `KIND_PAINT`, `KIND_METAL` y `KIND_GLOW` (tipo de superficie en el alfa del color de vértice, que lee `city_painted.gdshader`):
  - estaban copiados en `city_mesh_builder.gd`, `luthadel_district.gd` y `tutorial_course.gd`;
  - ahora solo `CityMeshBuilder` los define;
  - los otros dos archivos los toman de él, con los mismos valores: 1.0, 0.66 y 0.33.

## Llamadas directas en vez de `call("…")`

En `scripts/player/player_controller.gd`, `_steel` e `_iron` ya tienen tipo (`MistbornSteelController`, `MistbornIronController`). Sus métodos se llamaban por cadena con `has_method` + `call`. Ahora se llaman directamente y el analizador de Godot comprueba que existen.

Métodos afectados: `suspend_for_focus`, `begin_coin_push`, `begin_push_below`, `interrupt_for_mantle`, `is_push_input_down`.

## Pruebas y herramientas

- Nuevo `tools/run_regression.sh`: la lista única de suites de regresión (15 escenas y 2 scripts `-s`). Imprime PASS/FAIL por suite y falla si alguna falla o si su log tiene `SCRIPT ERROR` o `Parse Error`.
- `tools/test_luthadel_expansion_static.py` y `tools/test_traversal_district_static.py`:
  - comprobaban que la escena de inicio era `traversal_test.tscn`;
  - desde Pass 21 es `luthadel.tscn`, así que ahora comprueban esa;
  - antes fallaban 1 caso cada uno; ahora pasan todos.

## Documentación

- `README.md` nuevo y corto: abrir, jugar, documentación y pruebas.
- `00_LEEME_PRIMERO.md`: queda solo lo vigente (Pass 25, Tutorial y Pass 22); pasa de 279 a 55 líneas. Una nota en la sección de Pass 23 avisa de que Pass 25 devolvió la moneda a Espacio×2.
- `CURRENT_DOCUMENTATION_INDEX.md`:
  - nombra el contrato maestro: la Biblia, `PROJECT_STATE.md` y el índice, en ese orden de autoridad;
  - corrige las entradas de Pass 23, Pass 24 y de la especificación;
  - añade los documentos técnicos vigentes que faltaban, la sección de pruebas y la regla para el histórico.
- `docs/CURRENT_ALLOMANCY_SPEC.md`: nueva cabecera Pass 25, con los valores comprobados en el código:
  - moneda con Espacio×2;
  - `HERO_STRENGTH = 2.60`;
  - alcance de 35 a 42 m;
  - gravedad de 15 m/s².
- Avisos de vigencia en la primera línea:
  - `PASS_20` a `PASS_24`;
  - y 9 documentos antiguos que se presentaban como «actual» o «fuente de verdad».
- `CHANGELOG.md`: el bloque «Estado vigente» de octubre de 2026 queda marcado como histórico.

## Revisado y dejado igual

| Qué | Por qué se deja |
|---|---|
| 43 funciones públicas sin llamadas (consultas `get_*`/`is_*` de una línea, la API de `world_time_controller` documentada en `TRAVERSAL_FEEL_PASS_05`, `play_action` documentado para uso futuro) | Son la interfaz pública de cada sistema. Borrarlas no gana nada |
| `power_pose_modifier._process_modification_with_delta` | Lo llama el motor (método virtual) |
| `camera_rig.bible_camera_override` | Interruptor de inspector para depurar; quitarlo elimina una opción |
| Variable pública `player_vitals.last_impact_capped` | Estado público de diagnóstico |
| `_stream()` en `sfx_player.gd` y `sound_bus.gd` | Unificar 4 líneas exige acoplar los dos sistemas |
| Valores de respaldo en `player_vitals.gd` y `wall_grab.gd` (9.81, 0.31, 7.75) | Solo se usan si el jugador no tiene la propiedad; cambiarlos cambiaría ese caso |
| Restos de los experimentos de bruma descartados | No hay ninguno. Todo el código de bruma está en uso (`mist_volume`). El comentario del shader que explica por qué no se usan planos apilados se conserva a propósito |
| `docs/luthadel_art_direction/` | Política de librerías congeladas |
| Notas cortas que redirigen a otros documentos (`STEEL_COIN_SUSTAINED_PUSHPULL_001`, `IRON_FIXED_PROPULSOR_QUADRATIC_001`) | Registro histórico; una está enlazada desde otros documentos |

## Segunda tanda (autorizada por el usuario)

Hecho:
1. **Ciudad antigua (PR177) borrada.**
   - Archivos: `luthadel_city.gd`, `luthadel_city_expansion.gd`, `tools/test_luthadel_expansion_runtime.gd` y `tools/test_luthadel_expansion_static.py`.
   - `main.tscn` suelto (pruebas, `agent_runtime.tscn` y `playground.tscn`) construye siempre el campo de pruebas llano. Ya lo usaban 9 suites.
   - El indicador `playground_mode` sobraba y se quitó de `main.gd`, de `playground.tscn` y de las 9 suites.
   - Los dos tests de Python que cubrían código vivo (`fps_meter`, generador de edificios) se pasaron a `tools/test_traversal_district_static.py`.
   - La librería de arquitectura, el generador y el batcher siguen: los usan el distrito de pruebas, la ciudad y el tutorial.
2. **Interruptores de Pass 15 quitados.**
   - `use_pass15_hud` y `use_pass15_atmosphere` en `main.gd`.
   - Con ellos se fueron `focus_hud.gd`, `reticle.gd`, `_build_focus_hud`, `_build_reticle` y `_build_environment_lighting`.
   - Ninguna escena ni prueba los ponía a `false`.
3. **Texto del tutorial, lección 7.**
   - Los dos mensajes de `tutorial_director.gd` decían «mantén {ESPACIO}». Ahora dicen «{ESPACIO}×2», como el resto de la lección desde Pass 25.
   - `docs/TUTORIAL.md` está actualizado.
4. **Nombres de Pass 14.** `_apply_flight_gravity_v2` pasa a `_apply_flight_gravity`, y `_steer_air_force_v2` a `_steer_air_force`. También en `player_core_playtest`.
5. **Documentos antiguos.**
   - Los 90 documentos de `docs/` que no estaban en el índice, y `QA_STATIC_RESULT.json`, pasan a `docs/historico/`.
   - Las rutas `docs/…` que apuntaban a ellos se reescribieron.
6. **Scripts a subcarpetas.**
   - 34 scripts y 3 shaders salen de la raíz de `scripts/` hacia `player/`, `allomancy/`, `ui/` (carpetas nuevas), `metals/`, `city/` y `atmosphere/`, cada uno con su `.uid`.
   - En la raíz quedan los 9 del núcleo.
   - Se reescribieron 110 rutas en 38 archivos: código, escenas, pruebas, herramientas y documentos vigentes.
   - `docs/historico/` y `CHANGELOG.md` conservan las rutas de su época.
7. **Error previo corregido.**
   - `playtest_agent_bridge.gd` llamaba a `PacketPeerUDP.listen()`, que no existe en Godot 4 (es `bind()`). El arnés de agentes fallaba al arrancar.
   - Ahora arranca, responde por UDP, y su reset deja al jugador en el suelo del campo de pruebas.

Revisado y no hecho, con motivo:
- **Camino `bible_controls = false`.**
  - Lo usan 22 sitios del código y 5 suites (unos 165 casos), que prueban esquemas antiguos sobre código compartido.
  - Quitarlo obliga a reescribir o borrar esos casos: se pierde cobertura a cambio de muy poco.
- **Clase base común para Acero y Hierro.** Son 4 funciones de 1 a 5 líneas. Una herencia nueva acopla más de lo que ahorra.
- **Partir las funciones largas** (`camera_rig._process` y otras). Las pruebas no cubren el tacto de la cámara lo bastante para garantizar que no cambia.
- **Constantes para los nombres de grupo.** Supondría tocar más de 40 archivos por unos nombres que no cambian.
- **Título de la ventana** (`config/name` en `project.godot`). Godot usa ese nombre para la carpeta `user://`: cambiarlo haría perder los ajustes guardados y el progreso del tutorial.

## Problemas que quedan

- `tests/pass21_city_guards` falla a veces.
  - Con el código anterior a esta limpieza falló 1 de 5 ejecuciones («patrols_walk_and_reach_waypoints» `[6, 5, 6]`).
  - Con el código limpio, 1 de 8. En esa ejecución también falló «guards_stay_on_the_street_level»: `Guard_Quay` a y = −1,2.
  - Es un problema previo, probablemente de tiempo de física cerca del muelle. Sin corregir.
- 12 menciones en documentos a archivos que ya no existen (`allomantic_action_line.gd`, `world_time_scale_coordinator.gd`, …). Están en registros históricos y se dejan como historia.
- Acceso por cadena a datos de otro sistema:
  - `steel_controller.gd` llama a un método privado del jugador con `call("_get_world_move_direction")`;
  - `targeting_controller.gd` lee `get("steel_intent_*")`.
- 13 señales se emiten pero nadie las conecta. Son API inofensiva y se conservan.
