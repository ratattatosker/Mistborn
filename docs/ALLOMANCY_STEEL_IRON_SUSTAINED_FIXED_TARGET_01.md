# ALLOMANCY — STEEL / IRON SUSTAINED FIXED-TARGET 01

## Contrato vigente

- `Q` (Steel) y `E` (Iron) son acciones mantenibles.
- La primera pulsación adquiere y fija un objetivo.
- Mientras Q/E permanezca pulsada, se mantiene la interacción sobre **ese mismo objetivo**.
- Mantener la tecla NO permite retargeting automático, chaining ni preselección silenciosa de otro anclaje.
- Soltar la tecla detiene inmediatamente la interacción y libera el objetivo de acción.
- Una nueva pulsación, después de soltar, permite seleccionar un nuevo objetivo usando toda la autoridad de targeting vigente.
- La potencia compartida, la respuesta por masa, el rango de 45 m y el control de cámara no cambian en este pass.

## Intención de feel

Steel/Iron deben sentirse como una fuerza alomántica mantenida desde la cintura hacia un anclaje elegido, no como un interruptor de una sola ráfaga ni como un auto-traversal. El jugador decide cuándo terminar la relación y cuándo buscar el siguiente anclaje.

## Relación con targeting

Mientras Q/E sigue pulsada, el objetivo queda congelado. Las restricciones absolutas y prioridades del targeting se aplican al momento de adquirir el siguiente objetivo después de la liberación.

## QA

`ALLOMANCY_STEEL_POWER` y `ALLOMANCY_IRON_POWER` comprueban:

1. La primera pulsación activa la interacción.
2. Mantener la tecla produce múltiples frames de interacción sobre el mismo objetivo.
3. El objetivo no cambia mientras la tecla sigue pulsada.
4. Soltar termina la acción.
