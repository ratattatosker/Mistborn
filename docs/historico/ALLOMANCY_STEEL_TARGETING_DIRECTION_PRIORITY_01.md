# ALLOMANCY — STEEL/IRON TARGETING: HORIZONTAL TRAVEL PRIORITY

## Estado
Vigente en la build experimental actual. Sustituye la prioridad histórica de recuperación vertical descrita más abajo en versiones anteriores.

## Regla vigente

### Prioridad 1 — Dirección horizontal del jugador

Durante traversal aéreo, la dirección de WASD es una restricción dura sobre la reacción horizontal del siguiente Steel/Iron. Si la reacción horizontal llevaría al jugador hacia atrás respecto a la dirección solicitada, el objetivo queda completamente descartado.

Una reacción puramente vertical es neutral respecto a esta restricción, pero no recibe ninguna bonificación de selección por ser vertical.

### Prioridad 2 — Mejor continuidad horizontal

Entre los candidatos compatibles, se maximiza la alineación horizontal entre la dirección deseada del jugador y la reacción horizontal producida por el objetivo. Esta es la señal principal de ranking.

La prioridad no depende de: altura del objetivo, componente vertical de la reacción, velocidad vertical del jugador ni estado de subida/caída.

### Prioridad 3 — Cámara como desempate

Durante adquisición direccional aérea, un objetivo puede estar fuera de cámara o detrás del personaje. No se descarta por eso. La posición en pantalla sólo participa después de la alineación horizontal, como criterio de legibilidad/desempate.

Esto permite continuar avanzando con `W` utilizando metales que estén detrás del jugador si su reacción empuja al jugador hacia delante.

## Cono direccional

El cono de adquisición direccional es horizontal y usa una mitad angular inicial de **80°**. Se compara:

`dirección horizontal deseada del jugador` ↔ `reacción horizontal del jugador`

Nunca se introduce `velocity.y` en esa comparación.

## Aplicación

La misma autoridad se utiliza para:

- adquisición automática durante traversal;
- objetivo de recuperación;
- siguiente objetivo de traversal;
- cycle manual durante traversal;
- validación de un objetivo asignado a la acción.

Mientras una pulsación discreta está activa, el objetivo no cambia. Una nueva pulsación permite una nueva adquisición.

## Nota histórica

Cualquier referencia anterior a "recuperación vertical" como prioridad de selección queda superseded. La preferencia vertical que exista en Steel sigue siendo una **trampa mecánica posterior a la selección**, no un criterio para escoger metal.
