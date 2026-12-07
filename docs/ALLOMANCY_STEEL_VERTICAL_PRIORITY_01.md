# ALLOMANCY — STEEL VERTICAL PRIORITY 01

## Regla vigente

El objetivo de Steel se selecciona con el sistema normal. **La prioridad vertical NO es un criterio de selección**, ni en el ranking principal ni en su score secundario de accesibilidad aérea.

Después de adquirir el objetivo, y solo durante traversal aéreo, Steel puede aplicar una ayuda mecánica de gameplay si la dirección de reacción del jugador está dentro de un cono configurable frente a la cámara. La ayuda modifica exclusivamente el vector de fuerza del Steelpush: conserva el rumbo horizontal del objetivo y sesga progresivamente la reacción hacia arriba.

La secuencia es:

1. seleccionar el objetivo normalmente;
2. comprobar el cono mecánico;
3. si está dentro, aumentar el peso de movimiento vertical;
4. aplicar el Steelpush con el vector modificado.

Salir del cono elimina la ayuda; no cambia el objetivo.

## Valores iniciales

- Cono de ayuda: 45°.
- Intensidad máxima: 1.0.
- Peso ascendente máximo: 0.55.

Con 0.55, el vector asistido mantiene la dirección horizontal del objetivo pero hace dominante la componente ascendente.

## Alcance

Solo afecta al Steelpush aéreo. No modifica Iron, la adquisición del objetivo, el rango compartido, la fuerza base, la gravedad ni el Steelpush en suelo.
