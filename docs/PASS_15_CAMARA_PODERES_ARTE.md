# Pass 15 — Cámara cómoda, física coherente, Sight de los libros, Foco tiempo-bala y dirección de arte

**Base:** Pass 14. **Motor:** Godot 4.7.2.
**Validación:** escrito y revisado leyendo el código. **No se ejecutó Godot** en esta pasada (el entorno no permitió lanzar el motor). Abre el proyecto en el editor y revisa la consola antes de jugar. Las pruebas automáticas que comprueban contratos de Pass 14 (Focus a 1×, tope de caída de 7,5 m/s, panel de Focus, selección por intención WASD) **van a fallar a propósito**: esos contratos cambiaron. Cada cambio tiene un interruptor para volver atrás (abajo).

## 1. Cámara (mareo)

**Causa principal:** el `fov` de `Camera3D` en Godot es **vertical**. 70° verticales ≈ **102° horizontales** en 16:9, y a velocidad llegaba a 89° verticales ≈ **120° horizontales**. Además la cámara se inclinaba (roll) en los giros, el pivote subía/bajaba y se desplazaba hacia los lados.

| Antes | Ahora |
|---|---|
| FOV reposo 70° v (≈102° h) | **60° v (≈91° h)** |
| FOV máximo 86°+3° v (≈120° h) | **67° v (≈99° h)**, entra más tarde (10 m/s) y más despacio |
| Roll en giros ±4,6° | **Apagado** (`enable_camera_roll`) |
| Pivote vertical ±0,55 m | ±0,22 m, más lento |
| Look-ahead lateral 1,15 m | 0,45 m |
| Cámara centrada (el personaje tapa la retícula) | **Sobre el hombro** 0,55 m a la derecha |

En `Player/CameraRig`: `speed_effects_scale` (0 = lente totalmente estática), `shoulder_offset`, `invert_y`, `focus_fov_zoom`. F3 muestra el FOV vertical y su equivalente horizontal.

## 2. Hierro y Acero — "física rara"

Fuentes de rareza encontradas y qué se hizo (`Player` → categoría *Pass 15 Physics*, interruptor general `physics_v2_enabled`):

1. **Gravedad que cambiaba según la tecla.** Antes: 0,24 g con Q/E pulsado y tope de caída de 7,5 m/s, 1 g al soltar, con ventanas de gracia. Ahora una sola regla: salto normal = 1 g; desde el primer empuje/tirón en el aire hasta aterrizar estás en **vuelo alomántico** (`flight_gravity_scale` 0,58), con transición suave. Sin topes que recorten velocidad: un **arrastre de aire** cuadrático da la velocidad terminal.
2. **El control aéreo rotaba el vector de velocidad.** WASD giraba la trayectoria casi al instante a cualquier velocidad (no hay fuerza que haga eso). Ahora WASD es una **fuerza lateral** (`flight_air_control_acceleration` 12 m/s²): a 20 m/s giras ~34°/s, a 10 m/s ~69°/s. Mantener la dirección contraria **frena**; adelante sólo acelera por debajo de la velocidad de andar.
3. **Bloqueo de inercia al soltar Hierro** (0,14 s "sobre raíles"): desactivado (`release_momentum_lock_time = 0`).
4. **Hierro te lanzaba a través de la farola y te devolvía (yo-yo).** La fuerza era máxima hasta tocar el metal. Ahora se desvanece en los últimos ~3 m (`near_field_fade_*` en `Player/Iron`).
5. **Acero en el suelo luchaba contra el control de carrera** (frenada de 23 m/s² contra el empuje). Ahora, con el poder activo en el suelo, sólo hay rozamiento bajo; y al aterrizar rápido **derrapas** (14 m/s²) en vez de pararte en seco.
6. **Q/E elegían objetivo según WASD**, incluso fuera de pantalla o detrás. Ahora (`Targeting.aim_mode = RETICLE`) **Q/E usan el metal que marca la retícula**; lo que ves es lo que empujas. `MOVEMENT_INTENT` recupera el comportamiento anterior.

## 3. Allomantic Sight (V)

- Líneas **finas y translúcidas desde el pecho**, siempre de cara a la cámara (sin giros ni parpadeo), con grosor aparente constante.
- Brillo según **masa** (anclajes más visibles que monedas), distancia y oclusión. Máximo 10 líneas.
- **El objetivo de Q/E** es una línea más gruesa y brillante, con contorno azul en el objeto. El resto de objetos ya no tienen aura ni marcadores.
- El mundo se **apaga y desatura** al activar Sight; el azul alomántico se protege del gradado para que destaque.

## 4. Allomantic Focus (Ctrl) — tiempo bala

- El mundo baja a **0,05×** y **el jugador también** a 0,14× (antes el jugador seguía a 1× y sólo se ralentizaban las monedas). Cámara, ratón y UI siguen en tiempo real: apuntas con calma.
- La animación del personaje y la ceniza que cae se ralentizan con él.
- Efecto: casi monocromo frío, viñeta fuerte, onda radial al entrar, leve zoom (−7°) y las líneas de Sight aparecen solas.
- Se mantiene el contrato: Q/E durante Foco **preparan** el anclaje; al soltar Ctrl se ejecuta.
- Ajustes: `Player.focus_player_time_scale`, `focus_time_transition`, `WorldTimeController.focus_world_time_scale`. `focus_bullet_time_enabled = false` vuelve al Focus de Pass 14.

## 5. Dirección visual — estilizado / pictórico

- **Atmósfera** (`scripts/atmosphere/luthadel_atmosphere.gd`): cielo de ceniza rojizo, sol bajo color brasa como luz principal y relleno azul frío en las sombras (cálido/frío = lectura "pintada"); niebla de distancia del color del cielo + **bruma baja** en las calles; glow suave (ventanas, faroles, líneas); tonemap AgX con un poco más de contraste y saturación; **ceniza cayendo** alrededor de la cámara (se congela en Foco). Sombras del sol desactivadas por defecto (`enable_sun_shadows`) por la Intel HD 620.
- **Paleta** (`luthadel_architecture_library.gd`): ocres y terracotas cálidos contra tejados de pizarra verde-azulada y hierro casi negro, con `stylize_color()` (más saturación, luces cálidas, sombras frías). Ventanas y faroles emiten lo justo para florecer. `stylize_enabled = false` vuelve a la paleta anterior.
- **Hito de orientación:** silueta de **Kredik Shaw** al sur del distrito, pintada contra el cielo e inmune a la niebla, visible desde todo el mapa (`luthadel_skyline.gd`). El plano lejano de la cámara pasa de 300 a 1600 m para verla.
- **Personaje:** si no hay GLB en `assets/characters/`, ya no queda invisible: aparece una figura estilizada con **capa de bruma de tiras** que ondean y se estiran con la velocidad (`mistcloak_figure.gd`). Tu GLB tiene prioridad.
- **Interfaz** (`allomancy_hud.gd`): retícula mínima que se cierra cuando hay metal utilizable; **rombo sobre el metal que usará Q/E** (con "Q · E"), chevrones hacia fuera (Acero) o hacia dentro (Hierro) cuando actúa; estado abajo a la izquierda (Acero · Hierro · Visión · Foco) y velocidad cuando vas rápido. **F1** abre la tarjeta de controles. Coordenadas, FPS y el panel de información del distrito quedan ocultos y aparecen con **F3**.

## Cómo volver a Pass 14 (por partes)

| Parte | Interruptor |
|---|---|
| Cámara | `CameraRig`: `base_fov 70`, `high_speed_fov 86`, `enable_camera_roll true`, `shoulder_offset 0` |
| Física | `Player.physics_v2_enabled = false`; `Iron.release_momentum_lock_time = 0.14`; `Iron.near_field_fade_enabled = false` |
| Apuntado | `Targeting.aim_mode = MOVEMENT_INTENT` |
| Foco | `Player.focus_bullet_time_enabled = false`; `WorldTimeController.focus_world_time_scale = 0.20` |
| HUD | `Main.use_pass15_hud = false` |
| Atmósfera | `Main.use_pass15_atmosphere = false` |
| Paleta | `LuthadelArchitectureLibrary.stylize_enabled = false` (variable estática) |

## Qué probar (15 min)

1. Corre, salta y empuja durante 2 minutos: ¿sigue el mareo? Si sí, baja `speed_effects_scale` a 0,5 y dime.
2. Q sobre una placa bajo tus pies y cadena de 3 anclajes: ¿la caída entre empujes se siente natural o demasiado pesada? (`flight_gravity_scale` 0,58 → 0,45 más ligera.)
3. A 20+ m/s pulsa A/D y luego S: giro amplio y frenada, no giros instantáneos.
4. E a una farola: ¿llegas y te quedas cerca sin atravesarla?
5. Mira un metal: el rombo debe marcar exactamente lo que Q/E usan.
6. V: líneas finas desde el pecho, la del objetivo más gruesa.
7. Ctrl en el aire: todo casi parado, apuntas, Q/E, sueltas Ctrl.
8. F3 para FPS: compara con Pass 14 (la niebla, el glow y la ceniza tienen coste).
