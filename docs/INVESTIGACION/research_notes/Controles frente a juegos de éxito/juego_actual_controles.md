# Controles del juego actual (2026-12-09)

Leído del código en la rama `ccr-d9e3ccd1-sc3zzc` (commit fe223fa). Las teclas se registran en
`scripts/input_setup.gd` (`MistbornInputSetup.ensure_defaults`); la rueda y las teclas contextuales, en
`scripts/metals/allomancy_router.gd`. No hay `[input]` en `project.godot`.

## Mapa de hoy

| Tecla | Acción (`InputMap`) | Qué hace hoy | Decisión que la cambia |
|---|---|---|---|
| W A S D | `move_*` | Moverse | — |
| Ratón | — | Cámara; «Invertir eje Y» en Opciones | — |
| Espacio | `jump` | Saltar; mantener en el aire = Empujar abajo sobre un metal anclado debajo (S-AC-04); ×2 en 0,42 s = salto con moneda, freno con moneda en el aire o aterrizaje con moneda (S-PE-03). Solo ×2 suelta moneda (director, 2026-12-08) | — |
| Shift | `sprint` | Correr | E-2: Shift solo corre |
| C | `crouch` | Agacharse; mantener en el suelo con Peltre = salto cargado | — |
| Ctrl (mantener) | `allomantic_focus` | Acero/Hierro elegidos: Foco (mundo ×0,05, jugador más rápido). Otro metal elegido: **lo aviva** mientras se mantiene | Foco de travesía (mismo tiempo para todos); Estaño: suelo = escuchar, aire = Foco; **avivar prohibido** |
| Q / botón lateral 1 / clic izq. | `steel_push` | Empujar (y elige Acero) | E-3: Q empuja; clic izq. solo apuntando = moneda |
| E / botón lateral 2 / clic der. | `iron_pull` | Atraer (y elige Hierro) | E-3: clic der. mantenido = Foco de combate; E atrae |
| Botón central | `target_lock` | Fijar objetivo | — |
| Rueda del ratón | `target_cycle_next/previous` | Ciclar objetivo | — |
| X | `target_clear` | Soltar objetivo | X cancela (también el lanzamiento) |
| V | `target_sight` | Acero/Hierro: Vista alomántica (alternar). Otro metal: encender/apagar ese metal | Rueda: todos se encienden y apagan en la rueda; desaparecen las teclas de encender |
| R | `burn_pewter` | Encender/apagar Peltre | Desaparece (rueda) |
| Tab (mantener) | `metal_wheel` | Rueda: tiempo ×0,40, ratón libre, soltar confirma, Esc cancela. Solo **elige** el metal de foco; no enciende | Rueda: enciende/apaga cada metal |
| F | `listen` | Escuchar (Estaño) | F deja de escuchar (Ctrl en el suelo) |
| G | `drink_flask` | Beber el frasco único | Bolsa de cargas, 3 ranuras |
| T | (tutorial) | Aceptar el tutorial | — |
| Esc | `release_mouse` | Soltar ratón / Opciones / cancelar rueda | — |
| F1 F3 F4 F5 F6 F7 F8 F9 F10 | depuración | Ayuda, depuración, nivel de hover, prueba de travesía, escala de render, renderer, FPS, ambiente | Fuera del esquema del jugador |

## Hallazgos

1. **Cada clic hace dos cosas a la vez.** El clic izquierdo es `steel_push` y además elige Acero; el derecho,
   `iron_pull` y elige Hierro (`power_keys_select_steel_iron = true`). Con E-3 el clic derecho deja de ser Hierro.
2. **Ctrl aviva.** Con un metal que no es Acero ni Hierro elegido, mantener Ctrl lo aviva (router, comentario de
   cabecera y `_physics_process`). Choca con la regla «nada de avivar».
3. **V es contextual.** Con Acero/Hierro es la Vista; con otro metal enciende o apaga. La decisión de la rueda
   deja a V solo como Vista, o la libera.
4. **La rueda no enciende metales.** Solo cambia el metal de foco y ralentiza a ×0,40.
5. **Espacio tiene tres gestos**: pulsar, doble pulsación (0,42 s) y mantener en el aire. Las pautas de accesibilidad desaconsejan depender de la doble pulsación (ver
   `controles_mando_accesibilidad.md`).
6. **Sin mando.** No hay ningún `InputEventJoypadButton` ni `JoypadMotion` en `scripts/`.
7. **Sin reasignación.** Opciones solo tiene «Invertir eje Y» y la escucha mejorada; ninguna tecla se puede cambiar.
8. **Teclas libres tras las decisiones:** R (Peltre a la rueda), F (si escuchar va a Ctrl), botones laterales (si
   Q/E dejan de duplicarse en ellos), 1–4, Z.
