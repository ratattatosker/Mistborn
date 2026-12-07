# ALLOMANCY USE CONE 01

## Regla vigente

Steel e Iron no pueden adquirir cualquier metal del radio de 45 m como si todos fueran utilizables desde cualquier dirección. La adquisición de una acción alomántica usa un cono espacial centrado en la dirección frontal de la cámara.

### Parámetro actual
- `allomantic_use_cone_half_angle_degrees = 45°`
- Total aproximado del cono: `90°`.
- El alcance compartido de Steel/Iron sigue siendo `45 m`.

### Qué hace
- Filtra la adquisición de Steel/Iron.
- Filtra el cycle/manual target durante adquisición.
- Filtra los candidatos de traversal.
- Filtra una selección explícita de traversal antes de fijarla.

### Qué NO hace
- Allomantic Sight no está limitado por este cono: Sight sigue siendo una herramienta de percepción.
- Una vez que Steel/Iron han fijado un objetivo al comenzar una pulsación, mover la cámara fuera del cono no rompe la interacción: el cono es una regla de **adquisición**, no de interrupción.
- No reemplaza la restricción absoluta de dirección WASD del traversal.
- No cambia masa, potencia, gravedad ni rango.

### Motivo de diseño
El cono evita que el jugador obtenga accidentalmente un objetivo que no estaba intentando usar sólo porque existe metal dentro de 45 m. La pantalla/retícula y el cono colaboran: el cono define la zona espacial de uso y las métricas de pantalla mantienen la legibilidad.

## QA
`ALLOMANCY_USE_CONE` verifica clasificación de objetivos dentro, en el borde y fuera del cono.

Clasificación: **Prompt de producción #3** (pieza nueva de targeting del Bloque 1).
