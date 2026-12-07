# Pass 14 — Pulido de Hierro y Acero (game feel)

**Base:** Pass 13 (Allomantic Focus Maneuver Assist). No se tocaron fuerza (1450 N × 1.40), masa de referencia (75 kg), rango (35 m), techo (34 m/s), targeting, Focus ni las reglas de masa/soporte.

**Estado de validación:** escrito leyendo el código; **no se ejecutó Godot** al hacerlo. Primero corre las suites de siempre (ver al final). Sólo está verificado con simulación numérica externa (curvas de techo suave, giro aéreo y llegada de Hierro) y con revisión estática de sintaxis.

## Qué cambia y por qué

| # | Cambio | Archivo | Síntoma que ataca |
|---|---|---|---|
| 1 | **El tope de caída ya no recorta velocidad que dio el metal.** La gravedad deja de sumar al llegar a 7.5 m/s (8.5 en Focus), pero una bajada más rápida ganada con Acero/Hierro no se toca. | `scripts/player_controller.gd` → `_apply_assisted_fall_gravity` | "Al tirar hacia una farola más baja me frena en vertical." |
| 2 | **Techo de velocidad suave.** La fuerza alineada con tu movimiento se desvanece entre 26 y 34 m/s (curva suave) en vez de recortar todo el vector a 34. El recorte duro queda como red de seguridad. | `scripts/allomantic_force_model.gd` (`SOFT_CAP_START_SPEED`, `soft_cap_factor`) y `player_controller.gd` (`_soft_cap_scale`) | "Al ir muy rápido es como chocar con una pared de aire." |
| 3 | **Giro aéreo con inercia y freno.** El giro es una rotación real (antes, pedir la dirección contraria casi no hacía nada); a alta velocidad los giros son más pesados; empujar *en contra* de tu movimiento frena (≈9 m/s²) en vez de girarte en U. A baja velocidad vuelve el control normal. | `player_controller.gd` → `_steer_air_horizontal` | "No puedo frenar en el aire", "los giros se sienten sobre rieles". |
| 4 | **Moneda lanzada hacia abajo** (8 m/s iniciales) en el Space×2. La moneda llega antes al suelo y el despegue tarda menos. | `scripts/traversal_controller.gd` (`steel_coin_initial_drop_speed`), `scripts/coin.gd` (`begin_steel_special_drop`) | Retraso entre el segundo Space y el impulso. |
| 5 | **Patada de FOV** (hasta +3°) mientras el metal te acelera con fuerza. Escala con la velocidad: un poder parado no ensancha la lente. | `scripts/camera_rig.gd`, alimentado desde `player_controller.gd` | Los empujones no se "sienten" en cámara. |
| 6 | **Bloqueo de inercia de Hierro cancelado por choque.** Si al soltar E te chocas con una pared y pierdes >40% de velocidad horizontal, deja de reinyectar el vector viejo contra la pared. | `player_controller.gd` | Empujarse contra paredes tras soltar Hierro. |
| 7 | *(Experimento, apagado)* Suavizado de llegada de Hierro por tiempo-hasta-llegar. | `scripts/iron_controller.gd` (`arrival_softening_enabled`) | La simulación mostró efecto pequeño (~-7% velocidad de llegada); queda para probar A/B. |

Además: comentario obsoleto "45 m" corregido a 35 m en el modelo de fuerza, y F3 ahora incluye `speed_3d`, `soft_speed_cap_enabled` y `legacy_hard_fall_clamp`; Iron incluye `arrival_factor`.

## Cómo volver al comportamiento de Pass 13 (un interruptor por cambio)

- Cambio 1: `legacy_hard_fall_clamp = true` (Player, Inspector).
- Cambio 2: `soft_speed_cap_enabled = false`.
- Cambio 3: `air_steer_inertia_at_max_speed = 1.0` y `air_brake_deceleration = 0` (aproximado: el giro sigue siendo rotación real).
- Cambio 4: `steel_coin_initial_drop_speed = 0` (Traversal).
- Cambio 5: `power_kick_fov_degrees = 0` (CameraRig).
- Cambio 6: `iron_release_cancels_lock_on_impact = false`.

## Variantes para probar (dime la sensación y ajusto)

**"Sigue sintiéndose flotante al caer con metal"**
- A) `allomantic_fall_gravity_scale` 0.24 → 0.35 (cae más natural).
- B) 0.24 → 0.50 y `allomantic_max_fall_speed` 7.5 → 11.
- C) Dejar 0.24 y activar `legacy_hard_fall_clamp` sólo para comparar.

**"El techo de velocidad se nota / me falta velocidad punta"**
- A) `SOFT_CAP_START_SPEED` 26 → 22 (frena antes, más gradual).
- B) 26 → 30 (acelera casi libre y frena seco al final).
- C) `soft_speed_cap_enabled = false` (techo duro como antes).

**"Los giros en el aire pesan demasiado / son blandos"**
- A) `air_steer_inertia_at_max_speed` 0.6 → 1.0 (sin peso).
- B) 0.6 → 0.4 (muy pesado a 30 m/s).
- C) `air_steer_inertia_start_speed` 12 → 20 (el peso sólo aparece cuando ya vas muy rápido).

**"El freno aéreo es demasiado fuerte o débil"**
- A) `air_brake_deceleration` 9 → 5 (suave).
- B) 9 → 14 (casi un freno de emergencia).
- C) `air_brake_angle_degrees` 125 → 150 (sólo frena si empujas casi exactamente hacia atrás).

**"El salto con moneda aún tarda / sale seco"**
- A) `steel_coin_initial_drop_speed` 8 → 14.
- B) `steel_coin_spawn_height` 1.35 → 1.0 (la moneda nace más abajo).
- C) 8 → 0 para comparar con Pass 13.

**"La patada de cámara molesta o no se nota"**
- A) `power_kick_fov_degrees` 3 → 5.
- B) 3 → 0 (apagada).
- C) `power_kick_reference_acceleration` 22 → 14 (reacciona con empujones más suaves).

## Lista de prueba manual (15 min)

1. Acero desde una placa del spawn hacia arriba y cadena de 3 anclajes: ¿la cadena fluye o se corta?
2. Hierro a una farola más baja desde arriba: ¿la bajada se siente continua (sin freno vertical)?
3. Sostener Acero largo rato en línea recta: ¿hay "pared" cerca de 34 m/s? (F3 muestra `speed_3d`).
4. En el aire a >20 m/s: pulsar A/D (giro), luego S (freno). ¿Se siente como peso y no como rieles?
5. Salto con moneda (Space×2) en suelo y en aire: ¿cuánto tarda el despegue comparado con antes?
6. Soltar Hierro contra una pared: ¿ya no "empuja" contra ella?
7. Focus (Ctrl) en caída con Q/E preparado: debe seguir igual que Pass 13.

## Comandos de regresión (de Pass 13) y pruebas nuevas

```bash
godot --headless --path . --editor --quit
godot --headless --path . res://scenes/player_core_playtest.tscn
godot --headless --path . res://tests/traversal_feel_pass_playtest.tscn
python3 tools/test_traversal_district_static.py
python3 tools/test_luthadel_expansion_static.py
```

Se añadieron 4 pruebas a `tests/player_core_playtest.gd` (esperado: 47 → 51): `SOFT_SPEED_CAP_CONTRACT`, `IRON_ARRIVAL_SOFTENING_CONTRACT`, `ALLOMANCY_FALL_CAP_KEEPS_METAL_SPEED`, `AIR_STEERING_INERTIA_AND_LEAN_BACK`.

## Siguiente en la lista (no incluido aquí)

- Masa proporcional (hoy es todo-o-nada: lo más ligero se mueve, igual o más pesado te mueve a ti). Es el cambio con más riesgo de romper pruebas de masa/soporte, por eso queda para un pase propio.
- Revisión de `targeting_controller.gd` (1463 líneas): retroalimentación cuando Q/E no encuentra objetivo compatible.
