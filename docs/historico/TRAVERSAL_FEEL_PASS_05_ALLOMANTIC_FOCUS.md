# Traversal Feel Pass 05 — Allomantic Focus

**Build:** Mistborn 004 — Pass 05  
**Motor:** Godot 4.7.2  
**Estado:** primera implementación funcional; requiere playtest visual y humano.

## Intención de diseño

Allomantic Focus ralentiza el mundo dinámico alrededor del alomántico, mientras el personaje conserva su tiempo normal. No incrementa la fuerza de Steel/Iron, no cambia el objetivo seleccionado y no ofrece retargeting automático. Su papel es proporcionar más tiempo de lectura/decisión frente a elementos dinámicos y amenazas, sin ralentizar el movimiento, la cámara ni los controles del jugador.

El contrato original del usuario es que el mundo entero entra en cámara lenta excepto el personaje. En el distrito actual la geometría urbana es estática y no contiene enemigos/NPC móviles; por ello la primera versión demuestra la dilatación selectiva sobre las monedas y expone un contrato de registro para actores dinámicos futuros. No debe describirse como ralentización completa de todo el combate hasta integrar esos actores.

## Entrada y parámetros

- Input: mantener `F` activa; soltar `F` desactiva.
- Escala de mundo: `0.20×` por defecto.
- Transición: `0.08 s` lineal por defecto.
- Parámetros editables en el Inspector de la raíz de `scenes/main.tscn`:
  - `focus_world_time_scale` (`0.05–0.75`, default `0.20`).
  - `focus_transition_duration` (`0.0–0.30 s`, default `0.08`).
- `F3` muestra Focus, escala temporal del mundo, escala 1× del player/cámara y estado del manager.

## Arquitectura

### `MistbornWorldTimeController`

` scripts/world_time_controller.gd ` gestiona el objetivo de escala, interpolación, nodos dinámicos registrados y estado de depuración. Utiliza referencias débiles para no retener nodos destruidos. No cambia `Engine.time_scale`.

API:

- `set_focus_active(bool)`
- `is_focus_active()`
- `get_current_world_time_scale()`
- `get_world_delta(real_delta)`
- `get_world_force_multiplier()` → `s²`
- `get_world_impulse_multiplier()` → `s`
- `register_affected_node(node)` — requiere `set_world_time_scale(float)`
- `unregister_affected_node(node)`
- `get_debug_state()`

### `MistbornAllomanticFocusController`

` scripts/allomantic_focus_controller.gd ` vive como hijo del Player y lee el input en el paso de física del personaje. No referencia targeting, no adquiere objetivos y no altera el estado Steel/Iron.

### Actor afectado: `MistbornCoin`

Las monedas se registran en el manager al entrar al árbol. Su escala `s` aplica:

- Velocidad lineal y angular: al cambiar de escala, se multiplican por `s_new / s_old` para mantener continuidad de la velocidad temporal.
- Gravedad: `gravity_scale_base × s²`.
- Fuerzas aplicadas externamente: multiplicador `s²`.
- Impulsos: multiplicador `s`.
- Linear/angular damping: `base_damping × s`.
- Timers internos de recogida y vida de proyectil: delta real × `s`.
- Los proyectiles hacen su consulta de recorrido usando velocidad temporal reducida.

`MistbornTargetable` consulta `get_world_force_multiplier()` y `get_world_impulse_multiplier()` en cuerpos dinámicos que exponen esos métodos. La reacción sobre el Player permanece a escala normal.

## Invariantes

1. Player: `1.0×`.
2. Cámara y input: `1.0×`.
3. UI y procesos de depuración: `1.0×`.
4. `Engine.time_scale`: `1.0` antes, durante y después de Focus.
5. Steel e Iron mantienen objetivo fijo por pulsación y no adquieren otro objetivo por activar Focus.
6. Soltar F inicia la transición de regreso a `1.0×`.
7. La activación de Focus no cambia fuerza base, multiplicador allomántico, rango ni límite de velocidad.

## Actores futuros y cobertura incompleta

Enemigos y NPCs futuros no se ralentizan automáticamente por estar en la escena. Cada actor debe conectarse al manager y aplicar la escala a sus sistemas propios:

- CharacterBody: usar delta de mundo para AI, timers y movimiento; revisar animaciones y root motion.
- AnimationPlayer/AnimationTree: escalar avance de animación según el tiempo del mundo.
- RigidBody: adaptar velocidad, gravedad, fuerzas, impulsos y damping, como el contrato de Coin.
- Proyectiles: adaptar movimiento, colisión/consulta continua, lifetime y efectos.
- Timers/cooldowns de gameplay: usar delta de mundo, salvo que deban permanecer fuera del Focus.

La geometría estática no se mueve, por lo que no hay una variable temporal que reducir. Focus no hará que los anclajes estáticos se acerquen más despacio en la pantalla: el Player y la cámara continúan a velocidad normal. Esta es una limitación de diseño que se debe probar, no esconder.

## Pruebas automáticas

La suite Player Core verifica:

- La acción de input existe.
- El manager y el controlador existen.
- La moneda baja a `0.20×`.
- La velocidad de una moneda lanzada a 10 m/s baja aproximadamente a 2 m/s.
- Gravedad de moneda normal baja de 1.0 a 0.04.
- Force multiplier = `s²`, impulse multiplier = `s`.
- Player sigue recibiendo pasos de física y reporta 1×.
- Cámara reporta 1×.
- `Engine.time_scale` sigue a 1.
- La selección actual de targeting se conserva durante Focus.
- Al soltar F, escala y velocidad temporal se restauran.

Resultado Pass 05: **35/35 Player Core**.

## Pendiente manual

- ¿Focus mejora el control real durante una maniobra rápida o sólo ayuda con monedas/amenazas móviles?
- ¿0.20× es suficiente o se siente demasiado extremo?
- ¿0.08 s de transición se percibe inmediata, gradual o incómoda?
- ¿Mantener F es mejor que toggle? Primera versión usa hold.
- ¿Focus se debe consumir/limitar más adelante? No se ha añadido recurso, energía ni cooldown.
- Integrar NPC y objetos dinámicos de combate antes de afirmar cobertura total del mundo.

Consultar `docs/historico/PLAYTEST_VERIFICATION_PASS_05.md`.
