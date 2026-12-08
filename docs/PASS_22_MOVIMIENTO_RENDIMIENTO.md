> **Vigencia (2026-12-08):** describe la build Pass 22. Donde choque con Pass 25 (`docs/PASS_25_CONTROLES_NPC_TEJADOS.md` y `docs/PASS_25_FEEDBACK_BETA.md`), manda Pass 25. Pass 25 cambió la gravedad, el salto, la fuerza y el daño por caída. Índice: `CURRENT_DOCUMENTATION_INDEX.md`.

# Pass 22 — Movimiento, caídas, apuntado y rendimiento

Build: `MISTBORN_004_PASS_022_MOVEMENT_PERFORMANCE` · Godot 4.7.2 · rama `claude/pass22-movimiento-rendimiento`.

Esta pasada aplica el plan de la investigación previa (secciones A–G):

- Calidad gráfica real por preset.
- Q/E mantenidos que se rearman.
- Caídas que se pueden salvar.
- Cornisas durante los poderes y Hierro que termina en la cornisa.
- Un único sistema de apuntado con Acero en el ratón.
- Optimización de CPU, limpieza de código muerto y un benchmark F9 que dice qué limita.

**No se ha medido nada en tu equipo** (i3-7100U + HD 620). Las decisiones de rendimiento se tomaron por intuición, como pediste. Las pruebas automáticas usan un renderer ficticio sin GPU. Para medir, usa **F9** (§9).

---

## 1. Calidad gráfica

### Presets
Cada preset es ahora una **fracción de la ventana con un tope de líneas**. Antes los tres acababan en la misma escala mínima.

| Preset | Escala 3D | Tope | Mínimo dinámico | Bruma nocturna | Personas | Luces de farola | Farolas con halo |
|---|---|---|---|---|---|---|---|
| Bajo | 60 % | 540 p | 0,42 | ×0,75 | 55 m | 2 | 3 |
| Medio | 80 % | 720 p | 0,50 | ×1,0 | 80 m | 4 | 5 |
| Alto | 100 % | 900 p | 0,55 | ×1,35 | 110 m | 6 | 8 |

- **Opciones** muestra «Bajo · 60 % (≤540p)», etc.
- **VSync desactivado por defecto.** Los ajustes guardados se migran una vez: `settings_version` 22 pone VSync en «no». Con VSync activo el juego no puede bajar de 16,7 ms y la resolución dinámica medía la espera del monitor como si fuera coste.
- **Resolución dinámica con prueba y vuelta atrás** (`quality_manager.gd`):
  - Solo baja si el fotograma es lento y la CPU **no** es la causa (CPU < 80 % del fotograma).
  - Cada bajada es una prueba: si el segundo siguiente no es al menos un 4 % más rápido, vuelve a la escala anterior y no lo intenta durante 20 s.
  - Si la CPU es el límite, F3 lo indica: «CPU al límite: bajar resolución no ayuda».
- **Sombras del sol** solo cuando el preset las activa y **no** en la noche de bruma, donde no se ven.
- **Personas lejanas** (más de 90 m): se actualizan a 5 Hz con el paso escalado. La distancia de dibujo depende del preset.
- **F3** muestra el trabajo de CPU y de GPU por fotograma, qué limita, el estado de VSync y el de la resolución dinámica.

## 2. Q/E mantenidos y alcance

- **Rearme:** con Q o E mantenidos, cuando el impulso termina (fuera de alcance, objetivo perdido o nada que coger al pulsar) se busca otro metal cada 0,1 s.
  - El metal recién usado queda excluido 0,6 s.
  - Nunca cambia de objetivo **mientras** un impulso está activo.
  - Tras subir a una cornisa no se rearma hasta soltar la tecla, para que no te lance del tejado al que acabas de subir.
- **Alcance con histéresis:** se empieza a 35 m como siempre. Un impulso en marcha continúa hasta 42 m, con la fuerza bajando suavemente entre 35 y 42 m (`HOLD_RANGE`). Ya no hay corte en seco a 35 m.

## 3. Caídas

- **Moneda de frenado:** una sola pulsación de **Espacio** en el aire, con más de 2,6 m de vacío debajo, suelta una moneda y la empuja hacia abajo (la misma interacción que Espacio×2). Cerca del suelo, Espacio sigue siendo el salto con búfer.
- **Reflejo de Peltre** (Opciones → Juego, activado por defecto): al aterrizar demasiado rápido se gasta Peltre automáticamente, 2 unidades por cada m/s de exceso, para absorber el golpe. Si no alcanza, absorbe una parte.
- **Daño limitado a 70** salvo caídas extremas, cuando el exceso es de 14 m/s o más. Una caída normal ya no te mata de un golpe.
- **Aviso de impacto:** mientras caes se predice la velocidad de impacto con la misma física de vuelo (gravedad + arrastre cuadrático).
  - El HUD muestra «IMPACTO −N» en ámbar o rojo, o «IMPACTO MORTAL».
  - Pista: «Espacio: moneda de frenado · Q: empuja un metal de abajo».
  - No aparece mientras Acero o Hierro están activos.
- **Tropiezo:** saltar, o usar Acero/Hierro, te saca del tropiezo al instante.

## 4. Cornisas, llegada de Hierro y control aéreo

- **Cornisa durante los poderes:** se puede agarrar una cornisa con Q/E pulsados, salvo si te alejas de la pared o subes a más de 8 m/s. Al empezar la subida se cortan Acero y Hierro.
- **Llegada de Hierro:** a 2,6 m o menos de un anclaje con superficie encima, el tirón termina subiéndote a ella (el movimiento de cornisa) en vez de dejarte colgando. Sustituye a la asistencia de llegada a farolas, que estaba desactivada y ya no existe.
- **Control aéreo en vuelo:** 17 m/s².

## 5. Apuntado: un solo sistema, Acero en el ratón

- Desaparecen los modos RETÍCULA y DIRECCIÓN y la tecla **F2**. Queda el antiguo HÍBRIDO:
  - **Acero (Q / clic izquierdo):** elige el metal que te lleva adonde miras (WASD lo inclina). Puede estar detrás o debajo; si está fuera de pantalla, una flecha en el borde lo señala.
  - **Selección explícita «Q · ESTE»:** si dejas la retícula quieta unos 0,1 s sobre un metal pesado (uno que te movería a ti, como la farola de delante), ese metal pasa a ser el de Acero. Sirve para frenar o invertir.
    - Se mantiene hasta que la retícula sale del doble del radio de entrada.
    - Con metales muy juntos desempata el más centrado, después el más pesado y después el más cercano.
    - Solo cuenta para una pulsación nueva: el rearme con la tecla mantenida sigue usando la intención.
  - Si apuntas justo a algo **ligero**, Acero lo lanza (como antes).
  - **Hierro (E / clic derecho):** tira del metal que marca la retícula.
- **Clic izquierdo = Acero, clic derecho = Hierro.** Q, E y los botones laterales siguen funcionando. El clic que recupera el ratón tras Esc no dispara ningún poder.
- El marcador del HUD siempre enseña lo que usará la tecla: la previsión y la pulsación usan la misma función.
- Ayuda F1 actualizada.

### 5b. Modo opcional «Acero al soltar» (estilo Dishonored)

Se activa en **Esc → Opciones → Juego → «Acero al soltar»**. Está desactivado por defecto; sirve para compararlo con el esquema normal.

- **Mantener Q:** solo apunta. No hay fuerza. Acero elige por **retícula** (lo que miras es lo que empujas, igual que Hierro) y el marcador dice **«SUELTA Q»**.
- **Soltar Q:** empuja ese metal durante **0,45 s** (`aim_release_push_seconds`). Si no había nada bajo la retícula, no pasa nada.
- **Pulsar Q durante ese empujón** lo corta y vuelves a apuntar.
- En este modo no hay rearme con la tecla mantenida, ni «Q · ESTE», ni flotación (la flotación necesita Q mantenido).
- Sin cambios: Hierro, el salto con moneda (Espacio ×2) y la moneda de frenado.
- Qué comparar: si apuntar antes de empujar te da más control al frenar o elegir farola, frente a la pérdida de empuje sostenido (vuelos largos, trípode, flotar).

## 6. CPU (por intuición, sin medir)

- **Selección de objetivos** (`targeting_controller.gd`), lo más caro que corre cada fotograma:
  - El resaltado y la previsión del HUD comparten una sola pasada cada 0,06 s. Antes había una pasada completa de candidatos y luego dos previsiones más.
  - El imán de la retícula filtra primero con reglas baratas (alcance, pantalla, cono) y lanza rayos de visión **solo** a uno o dos candidatos, en orden. Antes lanzaba un rayo por cada metal en pantalla, varias veces por fotograma.
  - `_get_targetables()` ya no copia la lista en cada llamada, y la distancia en pantalla ya no crea un diccionario.
  - La selección explícita se comprueba 30 veces por segundo.
- **Personas lejanas** a 5 Hz. Referencias en caché en la bruma y la atmósfera, que antes buscaban grupos cada fotograma.

## 7. Limpieza

Código retirado:
- `scripts/allomantic_action_line.gd`, sin uso.
- `docs/experiments/iron_controller_with_tether_ab.gd.txt`, que sigue en el historial de git.
- Los modos de apuntado y F2, con unas 30 funciones de selección direccional sin uso. También las funciones muertas de recuperación y encadenado de `traversal_controller.gd`.
- La física de Pass 14 que estaba tras `physics_v2_enabled`: tope de caída asistida y giro por rotación. Lleva apagada desde Pass 15.
- En Hierro, los experimentos desactivados:
  - impulso cuadrático del cono superior;
  - suavizado de llegada;
  - asistencia de llegada a farolas.
- La ruta antigua de escala 3D fija en `main.gd`, que ahora gestiona solo el gestor de calidad.

Pruebas afectadas:
- **Retiradas:** 5 pruebas de Player Core que solo cubrían código eliminado, por eso pasa de 51 a 46:
  - entorno de captura;
  - guía de llegada;
  - punto de despeje;
  - impulso cuadrático;
  - suavizado de llegada.
- **Reescritas sobre el sistema vigente:** puerta de intención, intención 3D, control aéreo y contrato de vuelo.

## 8. Benchmark F9

- Durante la prueba se desactivan VSync, el límite de FPS y la resolución dinámica. Al terminar se restauran, también si se interrumpe.
- El informe añade:
  - CPU por fotograma: proceso, física × ticks y envío de render;
  - GPU por fotograma, si el renderer lo informa;
  - **«Límite: CPU / GPU / a la par»**.
- Cada ejecución añade una línea a `user://benchmark.txt` con todos los campos.

## 9. Lo que tienes que medir tú (10 minutos)

1. **F9 en Bajo, Medio y Alto** (F7 cambia de preset). Anota la media, el 1 % bajo y la línea «Límite».
   - Si dice **CPU**, bajar la calidad apenas ayudará: dímelo y miro la CPU con esos números.
   - Si dice **GPU**, compara Bajo con Alto.
2. **Vuelo:** salta, mantén Q y encadena farolas sin soltar. ¿Se engancha solo el siguiente metal y cuándo te parece demasiado?
3. **«Q · ESTE»:** de pie frente a una farola, mírala un instante y pulsa clic izquierdo. Deberías salir hacia atrás. ¿Se activa sin querer en vuelo?
4. **Caídas:** déjate caer desde un tejado alto.
   - ¿Aparece el aviso a tiempo? ¿Frena la moneda de Espacio?
   - Con el Reflejo de Peltre activado, ¿te parece demasiado permisivo?
5. **Cornisas:** con Q mantenido contra una pared alta y con Hierro hacia el borde de un tejado, ¿subes sin salir disparado?

## 10. Validación (Godot 4.7.2, ejecutada)

Pass 22 32/32 · Player Core 46/46 · Traversal Feel 22/22 · Pass 16–17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 sistemas 56/56 · Pass 20 ciudad 14/14 · Pass 21 guardias 22/22 · Pass 21 ciudad 6/6. Ninguna con errores de script.

Player Core pasa de 51 a 46 porque se retiraron 5 pruebas de código eliminado (§7). Pass 22 incluye la prueba del benchmark F9: corre sin límite de FPS, informa de CPU, GPU y límite, y restaura los valores.

Sin medir: FPS en la HD 620, sensación con teclado y ratón y audio.

## 11. Ajustes en el Inspector

| Nodo | Propiedad | Valor |
|---|---|---|
| Player/Steel, Player/Iron | `held_rearm_enabled` · `held_rearm_interval` · `held_rearm_exclude_time` | sí · 0,1 s · 0,6 s |
| Player/Iron | `arrival_mantle_enabled` · `arrival_mantle_distance` | sí · 2,6 m |
| Player/Steel | `aim_on_release_override` · `aim_release_push_seconds` | −1 (sigue la opción) · 0,45 s |
| Player/Targeting | `steel_explicit_enabled` · `steel_explicit_dwell` · `steel_explicit_release_factor` | sí · 0,10 s · ×2 |
| Player | `air_coin_brake_enabled` · `air_coin_brake_min_clearance` · `flight_air_control_acceleration` | sí · 2,6 m · 17 |
| Player/Vitals | `fall_damage_cap` · `fall_uncapped_excess_speed` · `reflex_pewter_per_speed` | 70 · 14 m/s · 2 |
| Player/Mantle | `max_rise_speed` · `arrival_horizontal_reach` | 8 m/s · 1,6 m |
| `allomantic_force_model.gd` | `SHARED_RANGE` · `HOLD_RANGE` | 35 m · 42 m |
