# Playtest Verification — Pass 12 · Focus Hard Pause

## Controles
- `Ctrl` mantener: Focus.
- `V` toggle: Sight.
- `Q`: Steel.
- `E`: Iron.
- `WASD` + `Space`: intención de desplazamiento/altura para el selector.

## Prueba 1 — parada en caída
1. Salta o lánzate desde una altura y deja que el personaje coja velocidad descendente.
2. Mantén Ctrl en pleno descenso.
3. Comprueba que el personaje se queda inmóvil exactamente en el punto donde activaste Focus: no sigue cayendo, no gana ni pierde velocidad y su pose deja de avanzar.
4. Mueve el ratón. La cámara debe seguir girando y el retículo debe responder. El personaje puede reorientar su facing hacia la cámara, pero no trasladarse.
5. Suelta Ctrl. Debe reanudar desde el mismo punto y continuar cayendo con su velocidad anterior, sin salto ni acelerón inventado.

## Prueba 2 — preparar una maniobra
1. Mantén Ctrl mientras estás en el aire.
2. Mantén `W + Space + E` (o Q). El personaje permanece fijo.
3. Gira la cámara hasta que una línea/objetivo metálico útil esté en la retícula. Sight puede alternarse con V.
4. Comprueba que la adquisición/preview cambia con la intención y la cámara, pero el personaje no recibe fuerza durante la pausa.
5. Manteniendo E/Q, suelta Ctrl. La fuerza debe empezar de inmediato, hacia el objetivo válido seleccionado.
6. Repite con W, Space, W+Space, A y D. Si no existe un objetivo con reacción física útil, el poder no debe inventar una fuerza.

## Prueba 3 — objetos del mundo
1. Lanza una moneda o activa Coin Jump y deja que la moneda esté en movimiento.
2. Mantén Ctrl. La moneda debe quedar totalmente inmóvil, no avanzar lentamente. Su temporizador de proyectil y recogida también deben detenerse.
3. Suelta Ctrl. Debe reanudar con la velocidad guardada.

## Prueba 4 — no debe hacer
- No debe seguir cayendo el jugador durante Focus.
- No debe congelarse el mouse look, retícula, Sight ni UI.
- No debe aplicar fuerza Steel/Iron mientras el mundo está parado.
- No debe cambiar la velocidad guardada al mantener Focus.
- No debe usar `Engine.time_scale` global.
- Focus no debe modificar gravedad, air steering, aceleración ni generar impulso.

## Datos útiles
- F3: mundo PAUSADO / jugador FIJO / estado de targeting.
- HUD: `WORLD + PLAYER FROZEN · CAMERA & AIM ACTIVE · HOLD Q/E, RELEASE CTRL TO ACT`.
- Resultado esperado: posición y velocidad constantes durante Ctrl; velocidad reanudada al soltar Ctrl.
