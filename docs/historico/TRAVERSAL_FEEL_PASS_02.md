> **ARCHIVED — SUPERSEDED BY TRAVERSAL FEEL PASS 03.** The A/B comparison and F4 mode toggle described below are historical. The active project uses one canonical continuous radial Iron pull. The tether controller snapshot is preserved in `docs/experiments/` and is not active gameplay. Current rules and controls are in `docs/historico/TRAVERSAL_FEEL_PASS_03_IRON_CANONICAL_RADIAL_PULL.md`.

# Traversal Feel Pass 02 — Iron A/B, cámara y medición

**Build:** Mistborn 004 — Traversal Feel Pass 02  
**Motor:** Godot 4.7.2  
**Escena de trabajo:** `scenes/traversal_test.tscn`  
**Estado:** instrumentación y modelos experimentales implementados; el feeling aún requiere pruebas humanas en tiempo real.

## Objetivo

Comparar dos interpretaciones de Iron con el mismo personaje, escenario, targeting y fuerza compartida. El pase también reduce el cambio de FOV provocado por activar un poder sin desplazamiento y añade una grabadora manual para comparar recorridos repetidos.

Este pase no implementa Allomantic Focus ni sustituye Steel, Coin Jump, Sight o el sistema central de targeting.

## Modelos Iron

### A — `CONTINUOUS_PULL` (referencia)

Es el comportamiento anterior y sigue siendo el modo predeterminado. Al iniciar una pulsación de E adquiere un objetivo. Ese objetivo queda fijado hasta soltar E; la dirección de la fuerza se recalcula según la posición actual del jugador. Conserva gravedad e inercia y mantiene la asistencia de llegada a farolas ya existente.

### B — `TETHER_CABLE` (experimental)

Al iniciar E:

1. adquiere un objetivo una sola vez;
2. captura la distancia inicial como longitud de cable;
3. conserva el mismo objetivo hasta soltar E;
4. no tira mientras la distancia esté dentro de la longitud capturada;
5. cuando el jugador estira la conexión más allá de esa longitud, aplica tensión hacia el anclaje;
6. aumenta la tensión según extensión y velocidad radial saliente, limitada por un máximo configurable.

La fuerza no elimina la componente tangencial de velocidad. Esto permite que el personaje pase alrededor del anclaje y describa arcos.

**Límite importante:** este modo es un tether elástico de fuerza suave, no una cuerda rígida con restricción geométrica exacta. No garantiza una longitud máxima inviolable y puede permitir cierta extensión. Se eligió así para una primera comparación controlada y para evitar introducir correcciones de posición/velocidad bruscas. Si el comportamiento de cuerda resulta más divertido, el siguiente experimento puede comparar una restricción más rígida.

El modo B no usa la asistencia de aterrizaje sobre farolas por defecto, porque esa asistencia puede guiar al jugador a la parte superior del anclaje e impedir que lo atraviese en un balanceo. Se puede activar desde el Inspector mediante `tether_use_lamp_arrival_assist`.

### Parámetros del tether en el Inspector

En el nodo `Player/Iron`:

- `traversal_mode`: `CONTINUOUS_PULL` o `TETHER_CABLE`.
- `tether_length_scale`: escala de la longitud capturada respecto a la distancia inicial.
- `tether_initial_slack_m`: holgura adicional o negativa.
- `tether_min_length_m`: longitud mínima.
- `tether_min_tension_strength`: tensión inicial al estirarse.
- `tether_extension_gain_per_m`: crecimiento por metro de extensión.
- `tether_radial_speed_gain`: contribución de la velocidad radial saliente.
- `tether_max_tension_strength`: límite de tensión.
- `tether_use_lamp_arrival_assist`: activa/desactiva la asistencia de llegada heredada.

El modo A conserva los parámetros anteriores de fuerza y llegada. No se ha añadido retargeting automático. Q y E continúan necesitando una nueva pulsación para realizar una adquisición nueva; cambiar de metal no añade un cooldown nuevo.

## Cámara

El FOV ya no salta desde 70° a un FOV más ancho solamente por activar Steel/Iron. La ampliación está ligada a la velocidad 3D real:

- FOV base: 70°.
- FOV de traversal a velocidad baja: 70°.
- FOV a la velocidad de referencia máxima (34 m/s): 86°.
- Curva de velocidad: exponente 1,35.
- El alejamiento adicional también crece con la velocidad.

Los valores son controles experimentales, no una declaración de que 86° sea el FOV definitivo. El panel F3 muestra el FOV actual para poder relacionarlo con sensación de velocidad y legibilidad de objetivos.

## Circuito y duraciones de ensayo

La grabadora usa la red de andamios existente. No se ha creado una pista que fuerce una secuencia concreta de poderes.

### Corto — North Skaa Rigging

- Inicio: `(-58, 11.05, 232)`.
- Cuatro plataformas en cuadrado, conectadas por cuatro pasarelas.
- Cada lado tiene aproximadamente 26 m; vuelta geométrica aproximada: 104 m.
- Categoría de observación: **8–12 s**.

### Medio — North Skaa + North Quarter

- Completar la vuelta de North Skaa.
- Trasladarse hasta `North_Quarter_Rigging`, centro `(-310, 0, 390)`, y completar su red.
- Distancia directa entre centros: aproximadamente 302 m; la ruta real será mayor por altura, geometría y obstáculos.
- Categoría de observación: **15–25 s**.

### Largo — añadir West Old Town

- Completar el recorrido medio.
- Trasladarse a `West_Old_Town_Rigging`, centro `(-565, 0, 55)`, y completar su red.
- Distancia directa entre North Quarter y West Old Town: aproximadamente 421 m; la ruta real será mayor.
- Categoría de observación: **30–45 s**.

Las categorías de duración son bandas de comparación elegidas para el playtest. No son duraciones óptimas demostradas por estudios externos. Si una vuelta tarda más o menos, se registra tal cual; no se debe forzar velocidad ni tomar atajos para entrar en una banda.

## Controles del laboratorio

- `F3`: mostrar/ocultar el panel de depuración.
- `F4`: alternar Iron A/B. Solo funciona con la prueba detenida y E liberada.
- `F5`: volver al punto inicial del circuito corto. Solo funciona con la prueba detenida y ambos poderes liberados.
- `F6`: iniciar/detener la grabación manual.
- `Q`: Steel.
- `E`: Iron.
- `Ctrl`: Allomantic Sight.

Para una comparación limpia:

1. Elige el modo con F4 antes de empezar.
2. Pulsa F5 para volver al mismo punto y orientación.
3. Pulsa F6, realiza una vuelta completa y vuelve al área de salida/meta.
4. Pulsa F6 para guardar.
5. Repite con el otro modo en el mismo recorrido.
6. Alterna el orden en las repeticiones siguientes (A-B, después B-A) para reducir el efecto de aprendizaje.

No hay secuencia obligatoria de Q/E. El jugador puede experimentar con balanceos, impulsos y combinaciones propias; el recorrido y las reglas de targeting deben mantenerse comparables.

## Datos guardados

La grabadora añade filas a `user://traversal_trials.csv` (la ubicación absoluta aparece en la consola Godot). Registra:

- modo Iron, duración y banda temporal;
- distancia recorrida y desplazamiento neto;
- velocidad media y máxima;
- tiempo en el aire y en el suelo;
- tiempo por encima de 15 y 25 m/s;
- tiempo de activación y adquisiciones de Steel/Iron;
- usos de Coin Jump y transiciones Steel ↔ Iron;
- posiciones inicial y final.

Los datos describen lo que ocurrió, no si fue divertido. Después de cada vuelta conviene anotar por separado, en una hoja de playtest, cuatro puntuaciones de 1 a 7: diversión, sensación de control, fluidez y frustración. Añadir comentarios sobre por qué se perdió velocidad, se falló un anclaje o se quiso seguir jugando.

## Protocolo de comparación recomendado

Para un primer piloto individual, ejecutar al menos 3 pares A/B por recorrido. Alternar el orden A-B y B-A. Descansar entre tandas si aparece fatiga. No comparar una vuelta aprendida en A con una primera vuelta en B sin registrar el orden.

Para una muestra más amplia, cada participante debería probar ambos modelos en cada recorrido, con el orden contrabalanceado. Comparar medianas además de medias, porque una colisión o una maniobra fallida puede alargar mucho una sola vuelta.

No interpretar una diferencia pequeña de puntuación como significativa con una muestra reducida. El objetivo inicial es detectar defectos claros y decidir qué modelo merece una iteración adicional.

## Validación técnica

- Godot 4.7.2 editor scan: sin errores de parseo.
- Runtime smoke test del distrito: 22/22 waypoints con superficie física.
- Test runtime específico de este pase: 5/5 comprobaciones.
- Pruebas estáticas Python: 30/30.
- La suite histórica `player_core_playtest` contiene fallos preexistentes en la build base; se documentan en `docs/historico/VALIDATION_REPORT.md`. Las pruebas automáticas no reemplazan el control humano.

## Fuera de alcance

- Allomantic Focus y ralentización selectiva del mundo.
- Física de cuerda rígida, cuerda con colisiones y enrollamiento alrededor de geometría.
- Cambios a la fuerza base compartida, techo de 34 m/s o reglas de masa/soporte.
- Rediseño completo de cámara, look-ahead o asistencia de orientación.
- Validación subjetiva en hardware del usuario.
