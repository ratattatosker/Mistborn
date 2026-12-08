# Steel Force-Based Fall Recovery 001

## Comportamiento vigente

Cuando `Q` adquiere un objetivo válido mientras el jugador está cayendo, el controlador aplica el Steelpush sostenido en ese mismo tick físico. No se cancela primero la velocidad vertical, no se fija `velocity.y` a cero y no se omite el primer tramo de fuerza.

La trayectoria sale de la combinación de la velocidad descendente que ya existía, la fuerza Steel calculada por el resolver compartido y la gravedad que sigue actualizándose. Esto elimina la transición artificial de “frenar hasta cero y después salir disparado”.

## Lo que se conserva

- Fuerza base y `HERO_STRENGTH` compartidos.
- Alcance de 35 m y límite de traversal de 34 m/s.
- Reglas de masa/soporte y objetivo fijo por pulsación.
- Asistencia de caída existente mientras Steel continúa activo: escala de gravedad 0.24 y velocidad descendente máxima de 7.5 m/s.
- Cámara, Coin Jump, Iron y selección de objetivos.

## QA

`tests/player_core_playtest.gd` añade `STEEL_START_PRESERVES_FALL_MOMENTUM`: comprueba que Steel aplique fuerza en el primer tick sin borrar la velocidad descendente. La prueba necesita ejecución en Godot 4.7.2; aquí sólo se puede hacer revisión estática y verificar el paquete.
