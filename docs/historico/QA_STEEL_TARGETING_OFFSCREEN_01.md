# QA — Steel/Iron directional off-screen targeting 01

## Contrato verificado estáticamente

- Traversal aéreo + WASD activa adquisición direccional horizontal.
- La elegibilidad direccional no usa `velocity.y`.
- La elegibilidad direccional no exige que el target esté dentro del viewport ni delante de la cámara.
- Una reacción horizontal hacia atrás sigue siendo descartada.
- El ranking de traversal prioriza alineación horizontal antes que pantalla, distancia y metadatos.
- Steel vertical assist sigue aplicado después de seleccionar el target.

## Escenario de jugabilidad

Jugador mirando/avanzando hacia delante, target metálico detrás del personaje: si Steel sobre ese target produce una reacción horizontal hacia delante, el target permanece elegible aunque esté fuera de cámara.

No se ejecutó el proyecto en Godot en este entorno porque no hay un binario de Godot disponible.
