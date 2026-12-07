# Input bindings — Pass 09

## Final bindings

- **Ctrl mantenido:** Allomantic Focus. `Input.is_action_pressed("allomantic_focus")` mantiene Focus activo mientras la tecla esté pulsada; al soltar Ctrl, el tiempo del mundo vuelve a 1×.
- **V pulsado:** Allomantic Sight, toggle. Una pulsación activa y la siguiente desactiva Sight.
- **Q:** Steel.
- **E:** Iron.
- **Space:** salto / doble pulsación para Coin Jump.

Ctrl y Sight ya no comparten entrada. Se movió Sight de Ctrl a V para que Focus pueda usar Ctrl como modificador de mantener. F deja de activar Focus.

## Cambios de implementación

- `scripts/input_setup.gd`: reemplaza explícitamente el evento de `allomantic_focus` por Ctrl y `target_sight` por V. Esto elimina eventos antiguos, no los acumula.
- HUD del distrito y overlay F3 actualizados.
- Prueba `FOCUS_CTRL_HOLD_AND_SIGHT_V_BINDINGS` comprueba las asignaciones y que no permanezcan bindings conflictivos.

## Verificación manual

1. Mantener Ctrl: F3 debe mostrar Focus activo y el mundo debe ralentizarse.
2. Soltar Ctrl: Focus debe apagarse y el mundo recuperar 1×.
3. Pulsar V: Sight se activa. Pulsar V otra vez: Sight se desactiva.
4. Mantener Ctrl y pulsar Q/E: Focus no debe alterar el objetivo fijo de Steel/Iron.
