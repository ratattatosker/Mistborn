# Acero hoy en el juego (Godot 4.7.2, rama ccr-8d420d96-i8bmmu = «Pass 25 + alomancia dinámica»)

Notas de inventario para el redactor del informe. Solo hechos del código y medidas tomadas el
2026-12-08/09 en Godot 4.7.2 headless. Lo que es deducción va en «Inferencias». Las rutas son relativas
a `/home/user/Mistborn/`. «Fuente» = archivo:línea del código, o la sonda/prueba que dio el número.

Sondas usadas (no están en el repositorio; vivían en el scratchpad de la sesión y se pueden rehacer con la
descripción):
- Pruebas existentes: `tests/feel_metrics_probe.tscn`, `tests/bible_steel_iron_playtest.tscn` (12/12),
  `tests/guard_metal_playtest.tscn` (5/5), ejecutadas con `godot --headless --path . res://tests/<x>.tscn`.
- `probe_city.gd`: carga `scenes/luthadel.tscn`, cuenta los metales y muestrea la ciudad cada 10 m.
- `probe_choice.gd`: escenarios de elección de objetivo (posición, cámara, con y sin W).
- `probe_guard_coin.gd`: economía de monedas, moneda sobre un guardia, Acero/Hierro sobre la armadura a
  varias distancias y tiempos, guardia cerca de una pared.
- `hello.gd`: comprobación del mapa de entradas (Shift + clic).

Todas se ejecutaron con `godot --headless --path /home/user/Mistborn --script <sonda>` sin tocar el
repositorio (`git status` limpio salvo la carpeta `docs/INVESTIGACION/research_notes/`).

## 1. Apuntado y elección del objetivo

### Takeaway
Acero elige por **intención** (hacia dónde te llevaría el empuje), no por lo que hay bajo la retícula; la
retícula solo manda si se deja quieta 0,1 s sobre un metal pesado («Q · ESTE») o si apunta con precisión a un
metal ligero. La ponderación 40/30/20/10 de la biblia (S-AC-02) no existe en el código. Medido en 840
configuraciones sintéticas (60 puntos de la ciudad × 4 rumbos × inclinación × con/sin W): en el 64 % no hay
objetivo; cuando lo hay, el 94 % está **fuera de pantalla** (90 % detrás de la cámara). Solo en el 2 % hay un
metal bajo la retícula (≤0,07); en esos casos la elección coincide en 14/15 (93 %) si la retícula se deja quieta
0,22 s, pero solo en 7/14 (50 %) a los 0,04 s; con un radio de retícula algo más amplio (≤0,12) coincide en
14/44 (32 %).

### Cited Findings
**Modos que existen**
- Política por poder: `steel_aim_policy = INTENT`, `iron_aim_policy = RETICLE` — [targeting_controller.gd:29-30](scripts/allomancy/targeting_controller.gd). El comentario dice que el modo HYBRID antiguo es ahora el único sistema y que RETICLE, MOVEMENT_INTENT y F2 se quitaron en Pass 22 — [targeting_controller.gd:25-28](scripts/allomancy/targeting_controller.gd).
- «Acero al soltar» (opcional, apagado por defecto): Q mantenida solo apunta con la retícula, soltar empuja ese metal 0,45 s — [steel_controller.gd:133-145](scripts/metals/steel_controller.gd), [steel_controller.gd:186-209](scripts/metals/steel_controller.gd); opción `steel_aim_on_release = false` — [game_settings.gd:115](scripts/game_settings.gd); casilla en Opciones — [options_menu.gd:149](scripts/ui/options_menu.gd). Con ella Acero pasa a RETICLE (`steel_reticle_override`) — [targeting_controller.gd:1500-1506](scripts/allomancy/targeting_controller.gd).
- «Q · ESTE» (elección explícita): retícula quieta `steel_explicit_dwell = 0,10 s` sobre un metal **pesado** (que te movería a ti) dentro de `magnet_precise_radius = 0,07` (distancia en pantalla / lado menor; ≈50 px a 720p); se mantiene hasta salir de 2× ese radio; empates (<0,012) los gana el más pesado y luego el más cercano — [targeting_controller.gd:31-40](scripts/allomancy/targeting_controller.gd), [targeting_controller.gd:1409-1484](scripts/allomancy/targeting_controller.gd). Solo vale en una pulsación nueva, no en el rearme con Q mantenida — [targeting_controller.gd:1638-1643](scripts/allomancy/targeting_controller.gd).
- Rueda del ratón: con `bible_controls` y sin Visión, recorre los **3 mejores** por intención y deja la elección como «manual» — [targeting_controller.gd:756-774](scripts/allomancy/targeting_controller.gd). La elección manual caduca a los 3 s sin Q/E/Ctrl — [targeting_controller.gd:152](scripts/allomancy/targeting_controller.gd), [targeting_controller.gd:1381-1400](scripts/allomancy/targeting_controller.gd). Prueba B10 (pasa): la rueda alterna entre los 2 mejores de una escena de prueba — `tests/bible_steel_iron_playtest` (log).
- Botón central: fijación suave mientras se mantiene (`lock_uses_hold = true`), se suelta al soltar — [targeting_controller.gd:86-87](scripts/allomancy/targeting_controller.gd), [targeting_controller.gd:193-201](scripts/allomancy/targeting_controller.gd). X borra la elección — [targeting_controller.gd:187-191](scripts/allomancy/targeting_controller.gd).
- Mientras Q está activa el objetivo queda fijo; la rueda no hace nada — [targeting_controller.gd:220-223](scripts/allomancy/targeting_controller.gd), [targeting_controller.gd:757-758](scripts/allomancy/targeting_controller.gd).
- Q mantenida rearma: busca otro metal cada 0,1 s cuando un empuje termina, salta el metal anterior durante 0,6 s y, en el aire, solo engancha cuando ya caes (`held_rearm_max_rise_speed = −1 m/s`) — [steel_controller.gd:114-127](scripts/metals/steel_controller.gd), [steel_controller.gd:271-291](scripts/metals/steel_controller.gd).
- Foco (Ctrl mantenido con Acero/Hierro elegidos): tiempo bala, el jugador a ×0,14 — [player_controller.gd:168-173](scripts/player/player_controller.gd); prepara el objetivo de la predicción para usarlo al pulsar — [targeting_controller.gd:255-330](scripts/allomancy/targeting_controller.gd).

**Orden real de la elección de Acero** (`_pick_by_intent`) — [targeting_controller.gd:1623-1682](scripts/allomancy/targeting_controller.gd):
1. Metal fijado con el botón central o elegido con la rueda, si está a ≤35 m.
2. Metal **ligero** bajo la retícula (≤0,07): «lanzar ESO» gana a la intención.
3. Metal pesado con «Q · ESTE» (solo pulsación nueva).
4. Ranking de intención: utilidad = smoothstep(alineación)² × `range_factor`(d) × (1 + 0,15 × peso de perfil) — [allomantic_aim_model.gd:192-209](scripts/allomancy/allomantic_aim_model.gd). Se ignoran metales cuya reacción se aparta >60° de la intención (`intent_min_alignment = 0,5`) — [targeting_controller.gd:42-43](scripts/allomancy/targeting_controller.gd). Solo los 6 mejores pagan rayo de visión y masa; solo cuentan los que te moverían a ti — [targeting_controller.gd:1613-1618](scripts/allomancy/targeting_controller.gd).
5. Histéresis: el anterior se mantiene salvo que el nuevo sea un 25 % mejor — [targeting_controller.gd:44-45](scripts/allomancy/targeting_controller.gd), [allomantic_aim_model.gd:212-215](scripts/allomancy/allomantic_aim_model.gd).
6. En el aire y sin nada: metal bajo los pies en un cono de 35° y ≤22 m — [targeting_controller.gd:58-60](scripts/allomancy/targeting_controller.gd), [targeting_controller.gd:1676-1677](scripts/allomancy/targeting_controller.gd).
- Peso de perfil: ANCHOR 1,0, CHARACTER 0,8, SMALL_OBJECT 0,68, PROJECTILE 0,55, DECORATIVE 0,4 — [targeting_controller.gd:901-909](scripts/allomancy/targeting_controller.gd).
- Dirección de intención (biblia): rumbo = WASD relativo a la cámara (sin WASD, hacia donde mira); elevación fija 25° con WASD y 50° sin WASD, más 0,3 × inclinación de cámara limitada a ±15°; C (agacharse) aplana a 0° — [player_controller.gd:56-61](scripts/player/player_controller.gd), [allomantic_aim_model.gd:152-178](scripts/allomancy/allomantic_aim_model.gd), [targeting_controller.gd:1512-1528](scripts/allomancy/targeting_controller.gd). Medido en B1: 25° plano, 40° mirando al cielo, 16° mirando abajo — `tests/bible_steel_iron_playtest` (log).
- La ponderación de la biblia «cámara 40 %, WASD 30 %, distancia 20 %, utilidad 10 %» — [docs/BIBLIA/04_ACERO_HIERRO.md:15-16](docs/BIBLIA/04_ACERO_HIERRO.md) — no aparece en el código: la fórmula es multiplicativa (punto 4). La tabla de estado de la biblia marca S-AC-02 como «Hecho» — [04_ACERO_HIERRO.md:70](docs/BIBLIA/04_ACERO_HIERRO.md).
- Existe otra puntuación (`_score_target`: pantalla ×10, distancia ×0,42, prioridad ×0,58, bonus de pegajosidad 1,8…) — [targeting_controller.gd:67-71](scripts/allomancy/targeting_controller.gd), [targeting_controller.gd:679-698](scripts/allomancy/targeting_controller.gd); hoy solo ordena candidatos de Visión/ciclo, no decide Acero.

**Alcances (35 m frente a 42 m)**
- `SHARED_RANGE = 35 m` para empezar una acción; `HOLD_RANGE = 42 m` para mantenerla (la fuerza se desvanece de 35 a 42 m) — [allomantic_force_model.gd:12-18](scripts/allomancy/allomantic_force_model.gd), [steel_controller.gd:1084-1095](scripts/metals/steel_controller.gd).
- Ojo: la validación del objetivo en la elección mide desde `global_position` (pies) — [targeting_controller.gd:1107-1113](scripts/allomancy/targeting_controller.gd) — y la de la fuerza desde el origen alomántico (pecho, medido a +0,87 m) — [steel_controller.gd:1097-1108](scripts/metals/steel_controller.gd); diferencia pequeña, pero son dos medidas distintas.

**Qué ve el jugador antes de pulsar**
- Rombo azul sobre el metal predicho con la etiqueta «Q», «Q · ESTE», «SUELTA Q» o «Q · E» (si Q y E apuntan al mismo) y debajo «TÚ» (te mueves tú) o «METAL» (se mueve él) — [allomancy_hud.gd:298-337](scripts/ui/allomancy_hud.gd), [allomancy_hud.gd:388-402](scripts/ui/allomancy_hud.gd), [allomancy_hud.gd:443-468](scripts/ui/allomancy_hud.gd).
- Si el metal elegido está fuera de pantalla o detrás: flecha en una elipse del borde con la etiqueta — [allomancy_hud.gd:405-429](scripts/ui/allomancy_hud.gd); y un hilo tenue hacia él si vas rápido o en el aire — [targeting_controller.gd:48-49](scripts/allomancy/targeting_controller.gd), [targeting_controller.gd:1362-1371](scripts/allomancy/targeting_controller.gd).
- Metal bajo la retícula que no se puede usar: rombo gris «LEJOS» o tachado «TAPADO» — [allomancy_hud.gd:352-385](scripts/ui/allomancy_hud.gd), [targeting_controller.gd:1584-1611](scripts/allomancy/targeting_controller.gd).
- La retícula se cierra (9 → 7 px) cuando hay un metal marcado en pantalla — [allomancy_hud.gd:431-441](scripts/ui/allomancy_hud.gd).
- La predicción del HUD se refresca cada 0,06 s — [targeting_controller.gd:1730-1750](scripts/allomancy/targeting_controller.gd).

**Escenarios medidos (elección frente a metal bajo la retícula)**
- Método (`probe_choice.gd`, sonda fuera del repositorio, `godot --headless --script`, escena
  `scenes/luthadel.tscn` completa): 30 puntos de calle, 15 de tejado y 15 «en el aire» (punto de calle + 8 m,
  posición sujeta) elegidos al azar (semilla 20261208) dentro de |x|,|z| ≤ 530 m entre las muestras de calle y tejado del
  estudio de densidad (sección 6). En cada punto: 4 rumbos de cámara (uno al azar + 90°, 180°, 270°) ×
  inclinación −15° y +5° (suelo) o −15° (aire) × sin W / con W mantenida → **840 registros**. Se lee el objetivo
  que Acero usaría al pulsar Q (`get_predicted_action_target(&"steel")`, el mismo que pinta el HUD) a los 0,04 s
  («pulsación rápida») y a los 0,22 s de colocar la cámara. «Metal bajo la retícula» = el objetivo de Acero más
  cercano al centro de pantalla con distancia en pantalla ≤0,07 (radio de «Q · ESTE») o ≤0,12, a ≤35 m y con
  línea de visión. Sin entrada humana; no se pulsa Q (solo predicción).
- Resultados globales (0,22 s):

  | Grupo | n | Sin objetivo | Elegido fuera de pantalla | Retícula ≤0,07 presente | Coincide (≤0,07) | Coincide (≤0,12) |
  |---|---|---|---|---|---|---|
  | Todo | 840 | 534 (64 %) | 289/306 (94 %; 90 % detrás de la cámara) | 15 (2 %) | 14/15 (93 %) | 14/44 (32 %) |
  | Calle | 480 | 339 (71 %; 86 % sin W, 55 % con W) | 131/141 (93 %) | 8 | 8/8 | 8/25 (32 %) |
  | Tejado | 240 | 135 (56 %) | 98/105 (93 %) | 7 | 6/7 (86 %) | 6/11 (55 %) |
  | Aire (+8 m) | 120 | 60 (50 %) | 60/60 (100 %) | 0 | — | 0/8 (0 %) |
  | Suelo, inclinación −15° | 360 | 227 (63 %) | 131/133 (98 %) | 1 | 0/1 | 0/3 |
  | Suelo, inclinación +5° | 360 | 247 (69 %) | 98/113 (87 %) | 14 | 14/14 (todos por «Q · ESTE») | 14/33 (42 %) |

- Las 14 coincidencias son todas metales pesados elegidos por la vía «Q · ESTE» (14/306 elecciones = 5 %);
  ninguna elección fue un metal ligero (0/306). Todas las elecciones que empujan a ≥90° de la cámara son esas 14.
- Pulsación rápida (0,04 s): con metal bajo la retícula, la elección coincide en 7/14 (50 %); la elección a
  0,04 s difiere de la de 0,22 s en 28/840 (3 %) (7 % en tejado con W).
- Único desajuste con retícula ≤0,07: tejado en (240, 510), Ciudad vieja, rumbo 7°, inclinación −15°, W
  mantenida; retícula sobre un «Remate de hierro», elegido otro «Remate de hierro» a 24 m fuera de pantalla.
- Ángulo entre la dirección del empuje y la de la cámara: mediana 19°, p90 52°. En el suelo, la elección te
  empuja hacia arriba (componente vertical >0,2) en 24/246 casos y hacia abajo (<−0,2) en 52/246.
- Tipos elegidos: Farola 126, Armazón del pozo 48, Remate de hierro 48, Sombrerete de hierro 43, Farol de
  pared 11, Polipasto 11, Bolardo de amarre 10, Raíles 5, Pilar de la verja 4.
- Por tanto, la «tasa de objetivo no deseado» por pulsación depende de la definición: si el jugador quería el
  metal bajo la retícula, falla 1/15 (7 %) con 0,22 s de quietud, 7/14 (50 %) en una pulsación rápida y 30/44
  (68 %) con radio 0,12; si quería «algo que vea», el 94 % de las elecciones no están en pantalla.

### Inferences
- (Inferido) Como Acero empuja **lejos** del metal, el objetivo útil para avanzar suele estar detrás o debajo
  del jugador; por eso la intención casi nunca coincide con la retícula, y la retícula solo coincide por la
  vía «Q · ESTE» (que exige 0,1 s quieto) o por un metal ligero (guardia, moneda).
- (Inferido) Un jugador que mueve la cámara y pulsa en menos de 0,1 s sobre una farola no obtiene esa
  farola: obtiene la elección por intención, que puede estar fuera de pantalla.

### Gaps
- No hay grabaciones de partidas reales: la tasa de «objetivo no deseado por minuto» (métrica del director)
  no se puede medir sin saber cuántas pulsaciones hace un jugador por minuto ni qué quería en cada una. Lo
  medido es una tasa por pulsación en escenarios sintéticos.

## 2. Física y sensación del empuje

### Takeaway
Cada empuje que te mueve es un **golpe** instantáneo (15 m/s × alcance) más un empuje mantenido al 70 % que se
agota a los 0,8 s; la gravedad es completa en vuelo. Subir de un metal a tus pies da 8,7 m con un toque y
~26 m manteniendo 0,8 s; el salto con moneda tiene techo de ~19 m.

### Cited Findings
**Números del modelo**
- Fuerza base 1450 N × `HERO_STRENGTH 2,60` × `range_factor`; masa del jugador 75 kg; tope blando de
  velocidad de 26 a 34 m/s — [allomantic_force_model.gd:19-30](scripts/allomancy/allomantic_force_model.gd), [allomantic_force_model.gd:80-91](scripts/allomancy/allomantic_force_model.gd); `gameplay_mass = 75` — [player_controller.gd:36](scripts/player/player_controller.gd).
- `range_factor(d) = clamp(1 − 0,58·(d/35)^0,85, 0,42, 1)`; de 35 a 42 m baja de 0,42 a 0 con smoothstep — [allomantic_force_model.gd:70-78](scripts/allomancy/allomantic_force_model.gd). Valores calculados de esa fórmula: 0 m 1,00 · 5 m 0,89 · 10 m 0,80 · 15 m 0,72 · 20 m 0,64 · 25 m 0,56 · 30 m 0,49 · 35 m 0,42 · 37 m 0,34 · 39 m 0,17 · 41 m 0,02 · 42 m 0.
- Aceleración que da al jugador a fuerza completa: 50,3 m/s² a 0 m, 40,2 a 10 m, 32,1 a 20 m, 21,1 a 35 m (cálculo con la fórmula anterior).
- Golpe de Q `steel_kick_speed = 15 m/s` × alcance (15 a 0 m, 12 a 10 m, 9,6 a 20 m, 6,3 a 35 m); empuje mantenido `steel_player_sustain = 0,7` hasta 0,25 s y se apaga a 0,8 s; agotado, Q mantenida busca el siguiente metal — [steel_controller.gd:55-78](scripts/metals/steel_controller.gd), [steel_controller.gd:560-591](scripts/metals/steel_controller.gd), [steel_controller.gd:355-366](scripts/metals/steel_controller.gd).
- El golpe anula la velocidad en contra, no se suma a otro golpe y añade como mucho `kick_max_delta_v = 30 m/s`; la velocidad total se corta a 34 m/s — [player_controller.gd:678-698](scripts/player/player_controller.gd), [player_controller.gd:143](scripts/player/player_controller.gd).
- Un metal suelto (más ligero que tú) no da golpe: recibe la fuerza, con aceleración máxima 200 m/s² — [steel_controller.gd:562-566](scripts/metals/steel_controller.gd), [allomantic_force_model.gd:37-57](scripts/allomancy/allomantic_force_model.gd).
- Quién se mueve: modelo binario; si la masa efectiva del metal (+ lo que lo bloquea en la dirección del empuje, rayo de 2 m, hasta 16 eslabones) ≥ masa del jugador, te mueves tú; si no, el metal — [allomantic_force_model.gd:32-53](scripts/allomancy/allomantic_force_model.gd), [targetable.gd:422-521](scripts/allomancy/targetable.gd).
- Gravedad 15 m/s²; `flight_gravity_scale = 1,0` (vuelo con gravedad completa); salto 7,25 m/s (~1,8 m) que cae ×2; arrastre del aire 0,003/m — [player_controller.gd:34-35](scripts/player/player_controller.gd), [player_controller.gd:101-125](scripts/player/player_controller.gd), [player_controller.gd:565-597](scripts/player/player_controller.gd).
- Control aéreo con WASD en vuelo 17 m/s², freno 7 m/s² — [player_controller.gd:121-127](scripts/player/player_controller.gd).
- «Asistencia vertical» en el aire: existe pero `vertical_assist_strength = 0` (apagada) — [steel_controller.gd:13-16](scripts/metals/steel_controller.gd), [steel_controller.gd:725-775](scripts/metals/steel_controller.gd).
- Q y E a la vez permitido (`allow_simultaneous_push_pull = true`); cada poder baja al 60 % mientras el otro sujeta metal — [player_controller.gd:164-167](scripts/player/player_controller.gd), [steel_controller.gd:96-98](scripts/metals/steel_controller.gd), [iron_controller.gd:23](scripts/metals/iron_controller.gd), [iron_controller.gd:255](scripts/metals/iron_controller.gd). Sin Q+E, E toma el control al instante — [steel_controller.gd:245-258](scripts/metals/steel_controller.gd).

**Trípode, haz de líneas y flotación**
- Trípode: con Q mantenida ≥0,25 s sobre un metal debajo (cono 60°) y sin subir a >12 m/s, añade hasta 2 metales más (≤24 m, separados ≥70° en acimut); presupuesto de fuerza compartido (1,0) — [steel_controller.gd:82-98](scripts/metals/steel_controller.gd), [steel_controller.gd:468-558](scripts/metals/steel_controller.gd).
- Si el metal está debajo y los de alrededor te rodean, el golpe va recto hacia arriba — [steel_controller.gd:562-584](scripts/metals/steel_controller.gd).
- Haz: en el aire, tras 0,12 s, hasta 2 metales más que empujan en la misma dirección (≤25°) — [steel_controller.gd:90-94](scripts/metals/steel_controller.gd).
- Flotación (hover): nivel 0 = solo con trípode; nivel 1 = un metal o la moneda bastan; F4 lo alterna (pensado para progresión); altura 2–28 m, Espacio/C suben/bajan 4 m/s; se pierde a >40° de inclinación — [steel_controller.gd:27-52](scripts/metals/steel_controller.gd), [steel_controller.gd:617-698](scripts/metals/steel_controller.gd).

**Medidas (`tests/feel_metrics_probe`, Godot 4.7.2, 2026-12-08)**
- Q en el aire sobre un ancla 2 m detrás: velocidad 17,4 m/s a 0,1 s · 21,9 a 0,25 s · 26,9 a 0,5 s · 27,6 a 1,0 s; máximo 28,1 m/s; latencia 1 fotograma; el empuje termina a 21,6 m del ancla.
- Q sobre una placa a los pies (mantenida): 0,05 s → 8,74 m de altura (pico 15,9 m/s) · 0,2 s → 14,2 m · 0,4 s → 20,9 m · 0,8 s → 25,8 m · 2,5 s → 31,8 m (entra la flotación al agotarse el empuje). Llega a 10 m en 0,55–0,67 s.
- Salto con moneda (Espacio×2 desde un salto): sale a 20,0 m/s; altura por tiempo mantenido 0,02 s 7,55 m · 0,2 s 10,3 · 0,3 s 11,7 · 0,5 s 14,0 · 0,7 s 15,7 · 1,0 s 17,6 · 1,5 s 19,2 · 2,0 s 19,2 m (techo). Corriendo: 11,6 m con 7 m/s horizontales fijos.
- Espacio×2 cayendo a 20 m/s a 25 m del suelo: rebote al instante (0,03 s), +8,6 m/s, a 23,4 m.
- Rebotes encadenados andando: 9 rebotes en 10 s sin tocar el suelo, 63,7 m, cimas 6,7–7,3 m.
- Aterrizaje desde 25 m/s: 0,71 m de deslizamiento. Andar 4,6 m/s; correr 7,4 m/s; Peltre 11,1 m/s; salto 1,8 m.
- (Hierro, para comparar) a 31,6 m: llega en 1,42 s, 25,9 m/s máx.
- B3/B4/B5/B6 (`bible_steel_iron_playtest`): una pulsación de Espacio no suelta moneda; Espacio×2 suelta una; salto con moneda 14,0 m frente a 1,8 m de salto normal.

**Espacio×2 (moneda) y aterrizaje con moneda**
- Ventana de doble pulsación 0,42 s, solo en el aire — [player_controller.gd:39](scripts/player/player_controller.gd), [player_controller.gd:795-823](scripts/player/player_controller.gd).
- Desde un salto (sin metal desde que despegaste, subiendo o en la cima): golpe vertical `coin_kick_speed = 21` × alcance y 7 m/s horizontales fijos con WASD; después en el aire: rebote `coin_bounce_kick_speed = 15`; justo antes de un aterrizaje que dolería (≤0,35 s): «aterrizaje con moneda» sin golpe, caída cortada a 5 m/s, sin daño durante 1,5 s — [player_controller.gd:71-81](scripts/player/player_controller.gd), [player_controller.gd:825-865](scripts/player/player_controller.gd), [steel_controller.gd:801-817](scripts/metals/steel_controller.gd).
- Mantener Espacio da un apoyo del 70 % del peso que se apaga en 1 s; soltar subiendo duplica la gravedad hasta la cima — [steel_controller.gd:73-78](scripts/metals/steel_controller.gd), [steel_controller.gd:873-884](scripts/metals/steel_controller.gd), [player_controller.gd:144-146](scripts/player/player_controller.gd).
- «Empujar abajo» implícito (Espacio mantenido sobre un metal anclado debajo) existe pero está apagado: `implicit_push_below = false` — [player_controller.gd:155-158](scripts/player/player_controller.gd). La ficha F1 todavía dice «Espacio mantenido en el aire empuja el metal de debajo» y «Ctrl … o avivar» — [allomancy_hud.gd:151](scripts/ui/allomancy_hud.gd), [allomancy_hud.gd:154](scripts/ui/allomancy_hud.gd).

### Inferences
- (Inferido) Con gravedad 15 m/s² y golpes de 15/21 m/s, cada empuje es un arco corto; la altura útil depende de
  tener metal **debajo** (ver sección 6: en la calle casi nunca lo hay salvo moneda).
- (Inferido) La moneda bajo los pies (Espacio×2) es la única forma fiable de subir en vertical en casi toda la
  ciudad, y es gratis en la práctica (sección 3).

### Gaps
- Nadie ha jugado con estos valores (lo dice el propio documento: [docs/MOVIMIENTO_DINAMICO_2026-12-08.md:160-163](docs/MOVIMIENTO_DINAMICO_2026-12-08.md)). No hay medida de sensación con teclado y ratón.
- No se midió Q + E a la vez con números (solo el código).

## 3. Monedas

### Takeaway
La bolsa empieza en 100 y es finita en el código, pero **en la práctica no se gasta**: la moneda del
Espacio×2 vuelve a la bolsa 0,6 s después de soltar. No hay forma de lanzar una moneda como proyectil a
voluntad; la única moneda es la que sale hacia abajo con Espacio×2. Una moneda que da a un guardia lo
aturde 3 s; no hay daño, ni muerte, ni zona de impacto.

### Cited Findings
- `infinite_test_coins = false`, `starting_coin_count = 100` — [traversal_controller.gd:9-11](scripts/allomancy/traversal_controller.gd). Se resta una al disparar — [traversal_controller.gd:102-109](scripts/allomancy/traversal_controller.gd); si el rayo no encuentra nada en 35 m no se gasta — [traversal_controller.gd:89-98](scripts/allomancy/traversal_controller.gd).
- La moneda del Espacio×2 es un **disparo**: un rayo desde el pecho en la dirección opuesta al empuje (recto abajo; con WASD se inclina ≤25°) hasta 35 m, la moneda aparece en el punto de impacto, se congela y desaparece 0,6 s después de soltar — [traversal_controller.gd:16-19](scripts/allomancy/traversal_controller.gd), [coin.gd:6-11](scripts/allomancy/coin.gd), [coin.gd:264-288](scripts/allomancy/coin.gd), [steel_controller.gd:897-919](scripts/metals/steel_controller.gd).
- Al desaparecer, la moneda **vuelve al inventario** (`_vanish` → `collect_into_inventory`) — [coin.gd:173-182](scripts/allomancy/coin.gd), [coin.gd:201-219](scripts/allomancy/coin.gd). Recoger al tocar: radio 0,82 m — [coin.gd:37-39](scripts/allomancy/coin.gd), [coin.gd:185-199](scripts/allomancy/coin.gd).
- Medido (`probe_guard_coin`): un salto con moneda 100 → 99 al soltar → 100 unos 30–40 fotogramas (~0,6 s) después; 10 saltos con moneda seguidos: mínimo 99, final 100; Espacio×2 a 60 m sobre el suelo: 100 → 100 (no se gasta).
- No hay monedas colocadas en la ciudad: en `scenes/luthadel.tscn` hay 2358 objetivos y los 6 PROJECTILE son monedas del pool, ocultas y no seleccionables (`probe_city`, inventario; [coin_pool.gd:3-17](scripts/allomancy/coin_pool.gd), [coin.gd:480-510](scripts/allomancy/coin.gd)).
- Lanzar a voluntad: no hay acción de entrada para ello — [input_setup.gd:4-44](scripts/input_setup.gd). Lo único parecido es Q con precisión (≤0,07) sobre un metal suelto ligero, que «lanza ESO» — [targeting_controller.gd:1633-1637](scripts/allomancy/targeting_controller.gd); hace falta una moneda suelta en el mundo, y la del Espacio×2 está congelada y vive 0,6 s.
- Ruido de la moneda: al asentarse emite un sonido «coin» de radio `clamp(6 + 0,35·v, 8, 20)` m — [coin.gd:344-348](scripts/allomancy/coin.gd); el disparo usa v = 60 m/s → 20 m (radio × oído del oyente) — [sound_bus.gd:101-107](scripts/perception/sound_bus.gd). Los guardias sí reaccionan a «coin» aunque no venga del jugador — [guard.gd:206-222](scripts/ai/guard.gd); un ruido sube la alerta como mucho a 0,85 (investigan, no combaten) — [guard.gd:214-222](scripts/ai/guard.gd).
- Golpe de moneda en un guardia: `receive_coin_hit` → aturdido `clamp(v·0,08, 1,2, 3,0)` s, empujón horizontal ≤4 m/s, alerta ≥0,85 y grito de 18 m — [guard.gd:224-235](scripts/ai/guard.gd). El disparo llega con v = 60 → 3,0 s. Medido: jugador 6 m sobre un guardia, Espacio×2 → «stunned» 3,0 s, luego «investigate»; monedas 100 → 100.
- Daño, muerte y zona de impacto: no existen. `receive_coin_hit` no recibe el punto de impacto ni toca vida; los guardias no tienen vida — [guard.gd:224-235](scripts/ai/guard.gd), [test_person.gd:53-57](scripts/perception/test_person.gd) (capa 8, sin vida). `grep` de «corpse/cadaver/body_found» en `scripts/`: sin resultados.
- HUD: «MONEDAS n» siempre visible, en color brasa con ≤3 — [allomancy_hud.gd:498-505](scripts/ui/allomancy_hud.gd).

### Inferences
- (Inferido) Para que la bolsa de 100 signifique algo, la devolución al desaparecer anula la decisión del
  director; hoy la cifra es decorativa.
- (Inferido) El disparo va hacia abajo; para dar a un guardia hay que estar casi encima. No sirve como
  proyectil de sigilo o combate.

### Gaps
- No se midió qué guardias oyen la moneda a distintas distancias con la bruma y el enmascarado ambiental de
  la ciudad (solo el radio del código).

## 4. Guardias y personas

### Takeaway
El guardia pesa 70 kg y el jugador 75 kg, así que Acero/Hierro sobre su armadura mueven al guardia (salvo
que tenga una pared a <2 m detrás). Solo hay **una** pieza metálica por guardia; casco y porra son
decorado. Un toque de 0,1 s no hace nada; 0,4 s lo derriba hasta 20 m y lo lanza 0,6–7 m; 1 s lo lanza
13–21 m. Hierro lo arrastra hasta tus pies (0,6 m). No hay daño, muerte, cuerpos ni alarma por cuerpos.

### Cited Findings
- Masas: guardia `GUARD_MASS = 70`, derribo a `KNOCKDOWN_SPEED = 5 m/s`, velocidad máxima de lanzamiento 16 m/s, frenado 20 m/s² — [guard.gd:60-67](scripts/ai/guard.gd); jugador 75 kg — [player_controller.gd:36](scripts/player/player_controller.gd), [allomantic_force_model.gd:22](scripts/allomancy/allomantic_force_model.gd).
- Una sola diana metálica: «Armadura del guardia», METAL_OBJECT, perfil CHARACTER, 70 kg, a 1,25 m — [guard.gd:145-161](scripts/ai/guard.gd). Casco, porra y farol son props visuales sin diana — [guard.gd:127-144](scripts/ai/guard.gd).
- Fuerza sobre la armadura → `receive_allomantic_force`: suma velocidad; al pasar 5 m/s, derribo 2 s, alerta ≥0,9, mira al jugador, grito de 18 m — [guard.gd:237-260](scripts/ai/guard.gd), [targetable.gd:410-412](scripts/allomancy/targetable.gd). Al terminar el aturdimiento va a investigar donde estabas — [guard.gd:359-365](scripts/ai/guard.gd).
- Contra una pared: si la pared está en la dirección del empuje a ≤2 m (rayo de bloqueo), su masa se suma y te mueves tú — [allomantic_force_model.gd:39-40](scripts/allomancy/allomantic_force_model.gd), [targetable.gd:422-521](scripts/allomancy/targetable.gd).
- Medido (`probe_guard_coin`, Q con objetivo fijado, guardia de espaldas, suelo plano):

| Distancia | Q 0,1 s | Q 0,4 s | Q 1,0 s |
|---|---|---|---|
| 4 m | nada | derribo, 7,25 m, 11,3 m/s | derribo, 20,7 m, 15,7 m/s |
| 8 m | nada | derribo, 5,26 m | derribo, 20,1 m |
| 12 m | nada | derribo, 3,59 m | derribo, 19,4 m |
| 20 m | nada | derribo, 0,58 m | derribo, 13,4 m |
| 30 m | nada | nada | derribo, 1,73 m |

  Aturdido 1,2–1,9 s en los 3 s siguientes; el jugador no se mueve (0,0 m). Tras 0,4 s a 4–8 m el guardia
  acabó en «combat» (alerta 1,0).
- Hierro sobre la armadura (E fijado):

| Distancia | E 0,2 s | E 0,4 s | E 1,0 s |
|---|---|---|---|
| 8 m | arrastre 1,7 m | hasta 0,6 m de ti | hasta 0,6 m |
| 12 m | nada | arrastre 6,3 m | hasta 0,6 m |
| 20 m | nada | 2,8 m | hasta 0,6 m |
| 30 m | nada | nada | 4,9 m |

- Pared detrás del guardia (Q 0,35 s, guardia a 6 m): hueco 0,5 m → te mueves tú 14,7 m; 1,5 m → tú 11,3 m;
  2,5 m → derribo, el guardia avanza 2,5 m (hasta la pared), tú 0,17 m; 4 m → derribo, 4,0 m. Pruebas
  existentes: GM2 lanzado 7,24 m; GM3 de 12 a 7,3 m; GM4 pared → tú 10,3 m — `tests/guard_metal_playtest` (5/5).
- Contra una pared el guardia se para (`move_and_slide`); no hay daño por impacto — [guard.gd:366-377](scripts/ai/guard.gd).
- Muerte del jugador: todos los guardias vuelven a su puesto — [guard.gd:684-697](scripts/ai/guard.gd). Alarma: un guardia en combate grita «alarm» de 42 m y los demás acuden — [guard.gd:658-666](scripts/ai/guard.gd), [guard.gd:197-203](scripts/ai/guard.gd).
- No existen cadáveres, ni descubrimiento de cuerpos, ni alarma por cuerpos (`grep` sin resultados; [PROJECT_STATE.md:35](PROJECT_STATE.md): «Ataques del jugador, cargar cuerpos, … desarme … no existe»).
- En `luthadel.tscn` hay 8 guardias (8 dianas CHARACTER, `probe_city`).

### Inferences
- (Inferido) Empujar a un guardia es ruidoso y delata (alerta ≥0,9 y grito); hoy no es una herramienta de
  sigilo, sino de huida o combate.
- (Inferido) La regla del director «empujar a uno más pesado no hace nada» no existe: hoy, si el otro pesa
  más (o está contra una pared), te mueves tú.
- (Inferido) El arrastre de Hierro hasta 0,6 m reproduce la queja del director (memoria del proyecto:
  «tirar de un guardia arrastra todo el cuerpo demasiado»).

### Gaps
- No hay tipos de enemigo distintos (solo un guardia), ni escudos, ni masas variables.

## 5. Lámparas y luces

### Takeaway
Ni Acero ni las monedas afectan hoy a las lámparas. Las farolas son anclas fijas (826) y las luces son un
grupo de 8 luces reales que siguen a las lámparas más cercanas a la cámara. Las lámparas sí cuentan para
el sigilo: cerca de una farola de noche te ven más.

### Cited Findings
- Farola = ancla `StaticBody3D` con diana a ~6,15 m — [luthadel_district.gd:998-1009](scripts/city/luthadel_district.gd), [luthadel_district.gd:368-400](scripts/city/luthadel_district.gd).
- Luz: 8 `OmniLight3D` (alcance 12 m, sin sombras) colocadas cada 0,25 s en las N lámparas más cercanas a la cámara (N = `lamp_lights` del preset: 2/4/6) — [luthadel_district.gd:1454-1511](scripts/city/luthadel_district.gd), [game_settings.gd:39](scripts/game_settings.gd), [game_settings.gd:59](scripts/game_settings.gd), [game_settings.gd:79](scripts/game_settings.gd). 1037 posiciones de luz en la ciudad (`probe_city`).
- Visibilidad del jugador para los guardias: de noche base 0,38; a <10 m de una de las 2 lámparas más cercanas sube hasta 1,0 — [guard.gd:500-527](scripts/ai/guard.gd).
- No hay código para romper o apagar lámparas: `receive_coin_hit` solo existe en guardias; los objetos rompibles son cajas y barriles que solo rompe el Peltre — [breakable_prop.gd:1-12](scripts/metals/breakable_prop.gd), [coin.gd:349-355](scripts/allomancy/coin.gd).

### Inferences
- (Inferido) Romper una lámpara tendría que mover la lámpara fuera de la lista `_lamp_positions` y de
  `get_nearest_lamps`; hoy esa lista no cambia tras construir la ciudad.

### Gaps
- Coste de luces extra o de apagarlas en la HD 620: sin medir.

## 6. Densidad de metal en la ciudad

### Takeaway
2344 anclas fijas en Luthadel, pero de pie en la calle tienes de media 2,5 visibles a <35 m, el 15,7 % de
los puntos de calle no tiene ninguna, y **casi nunca hay metal debajo**: en el 100 % de los puntos de calle
no hay ninguno en el cono de 35° bajo el pecho, y a 8 m de altura sigue sin haberlo en el 96,9 %. Solo hay
102 anclas a ras de suelo y ninguna tapa de alcantarilla.

### Cited Findings
- Inventario en ejecución (`probe_city`, `scenes/luthadel.tscn`): 2358 dianas; 2352 empujables; 2344 anclas
  fijas (masa 10⁶). Por tipo: Farola 826, Remate de hierro 417, Sombrerete de hierro 217, Púa de la muralla
  186, Farol de pared 176, Polipasto 125, Armazón del pozo 118, Bolardo 60, Banda de chimenea 58, Aguja 31,
  Raíles 16, Pie de puente 16, Corona de chimenea 13, Balcón 12, Respiradero 11, Pilar de verja 10, Armazón
  de puesto 10, Arco de puente 8, Placa 5, Carga de barcaza 5, Brasero 4, Esfera de reloj 4, grúa 3+3+3,
  Portón 3, obelisco 1+1, Campana 1, Rastrillo 1; más 8 armaduras de guardia. El constructor imprime
  `anchors=2344 | lamps=1037 | buildings=2393` — [luthadel_district.gd:176-178](scripts/city/luthadel_district.gd).
- Anclas a ras de suelo (y < 1,6 m): Bolardo 60, Pie de puente 16, Raíles 16, Placa 5 (junto al punto de
  salida), Carga de barcaza 5 = 102. No hay tapas de alcantarilla (no existe ningún `_new_anchor` de ese tipo:
  [luthadel_district.gd:697-1415](scripts/city/luthadel_district.gd)).
- Método del muestreo: rejilla de 10 m en [−550, 550]², rayo vertical para la superficie; «calle» = superficie
  <1 m (incluye plazas, patios y muelles), «tejado» ≥3 m. Origen = superficie + origen alomántico medido
  (+0,87 m). Se cuentan anclas a <35 m, con visión desde el pecho (misma función
  `has_line_of_sight_from` del juego, [targeting_controller.gd:1329-1354](scripts/allomancy/targeting_controller.gd)),
  y «debajo» = más bajas que el pecho; «cono 35°» = dentro de 35° de la vertical (cono de Empujar abajo y del
  respaldo bajo los pies); «trípode» = cono 60° y ≤24 m. Se repite a +8 m («en el aire»). Dentro de la
  muralla: 7551 puntos de calle y 4228 de tejado.
- Calle, de pie: anclas a <35 m media 5,1 (mediana 5); con visión media 2,5 (mediana 2; p10 0); sin ninguna
  visible 15,7 %; menos de 3 visibles 58,8 %; ancla visible más cercana: mediana 14,1 m, p90 27,1 m. Debajo
  del pecho: media 0,1 (95,3 % ninguna); cono 35°: 0 en el 100 %.
- Calle, a +8 m: con visión media 3,0; debajo media 2,4; cono 35° ninguna en el 96,9 %; trípode posible
  (≥1 en cono 60°/24 m) solo en el 18,3 %.
- Tejado, de pie: con visión media 2,2; sin ninguna 14,7 %; debajo media 0,8 (51,1 % ninguna); cono 35° 0 en
  el 99,1 %. A +8 m: debajo media 3,9; cono 35° ninguna en el 68,5 %.
- Por barrio (calle, % sin ancla visible a <35 m): Fortaleza Venture 42,5 %, Barrio noble 23,2 %, Suburbio
  skaa 22,4 %, Plaza del Mercado 20,1 %, Ciudad vieja 10,5 %, Muelles 9,9 %, Fundiciones 7,4 %, Bulevar de
  Kenton 5,3 %, Canal 0 %. Media de anclas visibles: Canal 6,5, Bulevar 6,1, Plaza 3,3, Fundiciones 3,2,
  Noble 2,4, Muelles 2,1, Ciudad vieja 1,8, Skaa 1,5, Venture 1,5.
- Mayores huecos (zonas conexas de calle sin ningún ancla visible a <35 m):
  1. 300 celdas (~30 000 m²), x −40…310, z −440…−210, centro (142, −315): Barrio noble y Fortaleza Venture.
  2. 191 celdas (~19 100 m²), x −360…−170, z −550…−360, centro (−266, −473): Barrio noble.
  3. 70 celdas (~7 000 m²), x 110…210, z 390…490, centro (154, 438): Ciudad vieja (junto a la Torre del reloj).
  4. 36 celdas, x −110…−20, z 20…90, centro (−76, 59): Plaza del Mercado (junto al punto de salida).
  5. 34 celdas, x −320…−250, z −80…0, centro (−288, −39): Suburbio skaa (Cantón).
  6. 27 celdas, x 450…540, z 40…80, centro (487, 53): Fundiciones.
  En tejados el mayor hueco es de 24 celdas (x 450…520, z 10…30, Fundiciones).
- Transecto del Bulevar de Kenton (x = 0): de z −60 a −300 hay 5–11 anclas visibles (farolas en doble fila,
  [luthadel_district.gd:1083-1092](scripts/city/luthadel_district.gd)); de z −340 a −540 (Fortaleza Venture y
  final) 0–2. Nunca hay un ancla en el cono de 35° a +8 m salvo en z −180.
- Muelles del canal (filas z 180 y z 220): 6,1 y 6,0 anclas visibles de media, ninguna fila sin ancla;
  cono 35° a +8 m en 18 de 110 puntos (bolardos).
- Punto de salida (0, 50): 7 visibles, 5 debajo (las placas), 4 en el cono a +8 m.

### Inferences
- (Inferido) Las farolas (826, a ~6,15 m) están por encima del pecho: en la calle empujan hacia abajo o en
  horizontal, no hacia arriba. Por eso la subida depende de la moneda o de los pocos metales de suelo.
- (Inferido) Las tapas de alcantarilla del director cubrirían justo el hueco medido (metal en el cono bajo los
  pies), que hoy es del 97–100 % en la calle.

### Gaps
- La clasificación «calle» es por altura de la superficie, no por el trazado de calles; incluye patios y
  jardines de mansiones (posible causa de los dos grandes huecos del Barrio noble; no comprobado a ojo).
- No se tuvo en cuenta la bruma (visibilidad) ni el límite de pantalla de la retícula, solo la visión desde
  el pecho que usa la intención.

## 7. Presentación ligada al Acero

### Takeaway
Hay HUD (rombo, TÚ/METAL, flechas, LEJOS/TAPADO, bolsa), líneas azules, arco de trayectoria con Foco,
clang por masa, zumbido, pausa de impacto, temblor, patada de FOV y pose de brazos. No hay sonido propio
del disparo de moneda ni animación de lanzar.

### Cited Findings
- HUD: ver sección 1 (marcadores), barra de estado «Q ACERO» con número de líneas, estado de flotación y
  bolsa — [allomancy_hud.gd:470-516](scripts/ui/allomancy_hud.gd).
- Líneas: las líneas vivas de Acero/Hierro se dibujan siempre (sin Visión) — [targeting_controller.gd:1356-1379](scripts/allomancy/targeting_controller.gd); Visión (V, conmutador) muestra hasta 10 hilos a 35 m, finos (0,018 m + 0,0016/m), y a través de paredes solo metal pesado a ≤18 m, máx. 3, alfa 0,16 — [targeting_controller.gd:89-110](scripts/allomancy/targeting_controller.gd). Shaders: `scripts/allomancy/allomantic_sight.gdshader`, `allomantic_sight_lines.gdshader`, `allomantic_screen_fx.gdshader`.
- Arco de trayectoria y anillo de aterrizaje (blanco seguro, ámbar duele, rojo extremo); el arco solo con
  Foco o con «Acero al soltar»; supone 0,6 s de empuje — [traversal_preview.gd:1-22](scripts/allomancy/traversal_preview.gd).
- Tacto (solo modo biblia): clang `steel_anchor.wav` a −6 dB con tono por masa (log; medido B8: moneda 1,6,
  farola 1,23, pared 0,65); si el metal te mueve: temblor 0,35 × (0,4 + 0,6 × alcance), capa que se tensa,
  pausa de impacto 0,06 s a ×0,15 con 0,4 s de enfriamiento — [allomantic_feel.gd:1-19](scripts/allomancy/allomantic_feel.gd), [allomantic_feel.gd:146-181](scripts/allomancy/allomantic_feel.gd).
- Aterrizaje con moneda: clang agudo +3 dB y temblor — [allomantic_feel.gd:58-64](scripts/allomancy/allomantic_feel.gd).
- Bucle `power_hum.wav` mientras actúa Acero/Hierro (−14 dB), viento `mist_wind.wav` por velocidad — [speed_feel.gd:1-34](scripts/player/speed_feel.gd).
- Sonido de la moneda al caer: `coin_clink.wav` vía el bus de sonido (tipo «coin») — [sound_bus.gd:30-31](scripts/perception/sound_bus.gd), [coin.gd:344-348](scripts/allomancy/coin.gd). Audio disponible: `assets/audio/` (steel_anchor, iron_anchor, coin_clink, power_hum, impact, metal_off, flare…).
- Cámara: patada de FOV hasta 1,25° según la aceleración (referencia 22 m/s²) — [camera_rig.gd:66-68](scripts/player/camera_rig.gd), [camera_rig.gd:450-451](scripts/player/camera_rig.gd), [player_controller.gd:603-612](scripts/player/player_controller.gd); cámara de la biblia que se orienta sola en vuelo — [camera_rig.gd:271-290](scripts/player/camera_rig.gd).
- Animación: modificador de brazos con clips UAL1 Pistol_Aim_Down/Neutral/Up según la altura del metal
  (la moneda usa «abajo») — [power_pose_modifier.gd:1-27](scripts/player/power_pose_modifier.gd), [player_controller.gd:1202-1219](scripts/player/player_controller.gd); inclinación del cuerpo en caída 24°, frenado 12° — [player_controller.gd:63-68](scripts/player/player_controller.gd).
- La moneda del disparo se ve más grande (×1,3) y brilla mientras se empuja — [coin.gd:238-262](scripts/allomancy/coin.gd).

### Inferences
- (Inferido) El HUD y las líneas están pensados para el movimiento; no hay nada para la moneda como arma
  (sin retícula de lanzamiento ni marca de impacto).

### Gaps
- Nada de esto se ha visto en pantalla en esta investigación (headless): el aspecto, el volumen y las poses
  del GLB están sin comprobar ([PROJECT_STATE.md:14](PROJECT_STATE.md): «poses/capa del GLB sin ver»).

## 8. Controles actuales y conflictos con Shift + clic

### Takeaway
Clic izquierdo ya es Acero y clic derecho ya es Hierro, y Shift ya es correr. Medido en el motor: Shift +
clic izquierdo dispara `steel_push` (y Shift sigue siendo `sprint`), Shift + clic derecho dispara
`iron_pull`. Un lanzamiento de moneda con Shift + clic izquierdo chocaría hoy con el Acero de siempre.

### Cited Findings
- Mapa (de `input_setup.gd` y leído del motor con `hello.gd`):
  - Moverse WASD; saltar Espacio; correr Shift; agacharse C — [input_setup.gd:5-12](scripts/input_setup.gd).
  - Acero: Q, clic izquierdo, botón lateral 1. Hierro: E, clic derecho, botón lateral 2 — [input_setup.gd:23-30](scripts/input_setup.gd).
  - Foco: Ctrl — [input_setup.gd:13](scripts/input_setup.gd). Fijar: botón central; ciclo: rueda arriba/abajo; borrar: X; Visión: V — [input_setup.gd:33-38](scripts/input_setup.gd).
  - Peltre R; rueda de metales Tab; escuchar F; frasco G; ambiente F10 — [input_setup.gd:39-44](scripts/input_setup.gd).
  - Depuración: F1 ficha, F3, F4 nivel de flotación, F5, F6, F7, F8, F9 (medidor) — [input_setup.gd:14-20](scripts/input_setup.gd), [fps_meter.gd:60-64](scripts/ui/fps_meter.gd). T abre el tutorial al ofrecerlo — [tutorial_offer.gd:60](scripts/tutorial/tutorial_offer.gd).
- V y Ctrl son contextuales: con Acero/Hierro elegidos en la rueda, V = Visión y Ctrl = Foco; con otro metal, V = quemar y Ctrl = avivar ese metal — [allomancy_router.gd:9-17](scripts/metals/allomancy_router.gd), [allomancy_router.gd:71-80](scripts/metals/allomancy_router.gd), [allomancy_router.gd:257-269](scripts/metals/allomancy_router.gd).
- Opción «Peltre se aviva al correr» (`pewter_flare_on_sprint`, apagada) usaría Shift — [allomancy_router.gd:265-276](scripts/metals/allomancy_router.gd), [game_settings.gd:110](scripts/game_settings.gd).
- Medido (`hello.gd`, `InputMap.event_is_action`): clic izquierdo con Shift → `steel_push` = sí (coincidencia
  no exacta; exacta = no); clic derecho con Shift → `iron_pull` = sí; Q con Shift → `steel_push` = sí.
  Los eventos se registran sin modificadores (`shift_pressed = false`) — [input_setup.gd:55-93](scripts/input_setup.gd); Godot los acepta con modificadores extra salvo en coincidencia exacta.
- Q y E siempre usan Acero/Hierro sin mirar la rueda — [allomancy_router.gd:16-17](scripts/metals/allomancy_router.gd).
- Espacio está cargado: salto, Espacio×2 = moneda (0,42 s), y con flotación sube la altura — [player_controller.gd:795-823](scripts/player/player_controller.gd), [steel_controller.gd:650-653](scripts/metals/steel_controller.gd); C también baja la flotación y aplana la intención — [steel_controller.gd:652-653](scripts/metals/steel_controller.gd), [targeting_controller.gd:1526](scripts/allomancy/targeting_controller.gd).

### Inferences
- (Inferido) Para Shift + clic izquierdo = moneda y Shift + clic derecho = atraer enemigo habría que registrar
  eventos con Shift y pedir coincidencia exacta en `steel_push`/`iron_pull`, o leer el modificador antes;
  además correr seguiría activo mientras se apunta.

### Gaps
- No se midió con mando: no hay ninguna entrada de mando definida en `input_setup.gd`.
