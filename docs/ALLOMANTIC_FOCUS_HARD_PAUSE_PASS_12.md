# Allomantic Focus — Hard Pause · Pass 12

## Intención de diseño
Focus no es una bonificación de movilidad ni una cámara lenta parcial. Es una pausa táctica: detener el entorno y detener también la traslación/caída del jugador para que pueda mirar, decidir, apuntar y preparar una interacción alomántica.

## Durante Ctrl mantenido
- Mundo dinámico registrado: `0.0×` (pausa real).
- `Engine.time_scale`: permanece en `1.0`.
- Player: posición congelada; velocidad temporalmente puesta a cero; se guarda la velocidad 3D previa. No se ejecutan movimiento, gravedad, salto, Steel, Iron ni Coin Jump.
- Visual del jugador: AnimationPlayer conserva el fotograma con `speed_scale = 0`; orientación hacia la cámara sigue actualizándose.
- Cámara/mouse look/HUD/retícula/targeting/Sight: continúan a tiempo normal.
- WASD/Space: no trasladan al jugador; siguen expresando el vector de intención usado por el selector de objetivos.
- Q/E: el selector puede mostrar y preparar un candidato, pero los controladores de fuerza no se ejecutan durante la pausa. Si Q/E sigue mantenido al soltar Ctrl, la interacción comienza en el primer tick normal.

## Al soltar Ctrl
- Se restaura la posición congelada como salvaguarda contra desplazamientos externos.
- Se restaura exactamente el vector de velocidad guardado.
- Player vuelve a gravedad/movimiento/física normal en ese mismo tick. Si estaba cayendo, retoma la caída desde el mismo punto y con la velocidad previa; no se añade distancia ni tiempo de caída mientras Focus estaba activo.
- Los RigidBody registrados salen de `freeze` y recuperan su velocidad lineal/angular guardada.

## Código implicado
- `scripts/allomantic_focus_controller.gd`: lee Ctrl en modo hold y comunica el estado al controlador temporal.
- `scripts/world_time_controller.gd`: escala discreta 0/1; gestiona registro y pausa de actores de mundo.
- `scripts/player_controller.gd`: captura/restaura posición y velocidad; omite movimiento y gravedad durante Focus; solo actualiza facing visual.
- `scripts/coin.gd`: guarda velocidades y usa `RigidBody3D.freeze` para pausa completa.
- `scripts/external_character.gd`: congela/reanuda el avance de animación sin perder el clip/frame.
- `scripts/focus_hud.gd`: indica `WORLD PAUSED · AIM ACTIVE`.
- `scripts/debug_overlay.gd`: informa mundo PAUSADO y jugador FIJO.

## Límites presentes
En el distrito actual, las monedas son los actores dinámicos de gameplay. La ciudad, edificios, farolas y anclajes son estáticos. Los futuros enemigos, NPC y proyectiles deben registrarse en `mistborn_world_time_affected` e implementar `set_world_time_scale(0/1)` o una interfaz equivalente que congele AI, animación, timers y movimiento. Un `CharacterBody3D` enemigo no se detiene solo por pertenecer al grupo: su controlador debe respetar el tiempo de mundo.

## Tests añadidos/actualizados
- `ALLOMANTIC_FOCUS_WORLD_PAUSE`: mundo/moneda/player se detienen; cámara y targeting siguen vivos; Engine.time_scale permanece 1; velocidades se restauran.
- `ALLOMANTIC_FOCUS_FREEZES_FALL`: un jugador en caída permanece exactamente en posición mientras Ctrl está mantenido y retoma la caída tras soltarlo.
- `FOCUS_AIM_AND_RELEASE_POWER`: Q/E pueden preparar un objetivo durante Focus; la fuerza queda suspendida hasta soltar Ctrl y se inicia inmediatamente después.
