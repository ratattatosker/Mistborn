# Auditoría completa del juego — 2026-12-08

Mirada desde fuera: se juzga el juego sabiendo solo que está basado en Mistborn (Era 1).
Incluye cambios pequeños y cambios abismales.

## Correcciones tras la respuesta del director (mismo día)

- **Bruma:** se quiere bruma canónica. Que desde el aire no se vea la ciudad *por la bruma* es correcto, así que D1 y la
  propuesta «bruma por altura» quedan retiradas. El pilar P06 de la biblia se actualiza en ese sentido.
  Consecuencia nueva: el Estaño la quita casi entera; ver `docs/AUDITORIA_NUMEROS_2026-12-08.md` §3.
- **Personaje:** la figura provisional es intencionada y es un GLB (`character.glb`, rama `Character`, dentro de
  `character.zip`). Ya está instalado en `assets/characters/`, y la regresión pasa con él (17/17).
- **Plataforma:** solo PC. Las propuestas de mando quedan como opcionales.
- **Pruebas con personas:** el director ha jugado pases anteriores y le gustó la mayoría. Falta saber qué no:
  los números medidos están en `docs/AUDITORIA_NUMEROS_2026-12-08.md`.
- **Rueda (A5):** era un error de esta auditoría. La rueda ya marca como «pendiente» los metales sin poder.

## Hecho después de la auditoría

| Hallazgo | Cambio |
|---|---|
| B1, A2 (S-AC-07) | Acero y Hierro sobre la armadura de los guardias. El guardia (70 kg) es más ligero que tú (75 kg): empujarle lo lanza y lo derriba; tirar de él lo arrastra hasta ti. Si está contra una pared, sales despedido tú. Se apunta con la retícula, como cualquier metal ligero; la intención de vuelo nunca lo elige sola. Prueba: `tests/guard_metal_playtest` (5/5). |
| F5 | La prueba «inestable» era un fallo real: el guardia del muelle a veces acababa en el canal. Ahora los guardias no pisan un borde, y la patrulla del muelle va por una línea libre (z = 180). 6 de 6 ejecuciones verdes. |
| D3 | El aviso IMPACTO solo sale en los últimos 1,5 s (2,5 s si es mortal). La frase larga, solo las tres primeras veces. |
| D4 | HUD inferior más grande y con más contraste. |
| C1, C3 | Ficha F1 en tres bloques (básico, avanzado, sistema) y teclas de desarrollo aparte. |
| D7 | El título de la ventana es «Mistborn» (se pone al arrancar; `config/name` no cambia, para no perder los ajustes guardados). |
| F1 | Integración continua: `.github/workflows/regression.yml`. |
| A4 (vuelo) | Opción «Caída rápida en vuelo», desactivada de serie, para comparar. |
| — | Sonda de números: `tests/feel_metrics_probe`. |

## Cómo se ha hecho

- **Código:** 144 scripts, 22.685 líneas de GDScript (6.830 de pruebas), 7 escenas.
- **Capturas renderizadas de verdad** con Godot 4.7.2 Compatibility (llvmpipe, sin GPU), con las sondas
  `tests/city_screenshot_probe`, `bible_screenshot_probe`, `guard_screenshot_probe` y
  `pewter_tin_screenshot_probe`. Hoja de contacto: `docs/capturas/auditoria_2026-12-08.jpg`.
- **Medida de CPU sin GPU:** `scenes/luthadel.tscn` en modo headless, 600 frames.
- **Comparación con el canon** de Mistborn: metales, enemigos, Luthadel, estructura de golpe de la banda de Kelsier.
- **No hecho:** nadie ha jugado con teclado y ratón; no hay FPS en GPU real (llvmpipe da 5–13 FPS y no vale
  como medida); el audio no se ha oído en altavoces.

## Veredicto en cinco líneas

1. **El corazón de Mistborn está y está bien hecho:** Acero y Hierro con masa, anclas, monedas y líneas azules.
   Es lo más difícil y lo más propio de la saga, y existe.
2. **Todavía no es un juego. Es un laboratorio de movimiento.** No hay objetivo, ni combate del jugador, ni
   historia, ni progresión. Al salir del tutorial no hay nada que hacer salvo moverse.
3. **Lo que ve el jugador no vende la fantasía.** La bruma tapa la ciudad desde el aire, el personaje es una
   figura provisional, el HUD es diminuto y hay un aviso fijo en el centro de la pantalla durante el vuelo.
4. **Hay demasiados controles:** 28 acciones y una ficha de ayuda de unas 30 líneas, con modificadores
   (Q mantenido, Q+E, C mantenida, Espacio×2, Ctrl contextual...).
5. **El proceso no tiene jugadores.** Hay 25 pases y cada sistema dice «sin probar con una persona».
   La documentación son 178 ficheros con 93.000 palabras, para 22.700 líneas de código.

## Lo que funciona (mantener)

- **Física de empuje y tirón por masa**, con anclas, monedas, Coin Jump, flotación y empujar hacia abajo.
  Es fiel al libro: el más ligero es el que se mueve.
- **Peltre:** vida, arrastre de peltre, fatiga, salto cargado, aterrizaje. Son el arrastre y la fatiga canónicos.
- **Estaño:** sentidos, luz y ruido que aturden, bruma despejada. La captura `03_guard_tin` (ciudad vista con
  Estaño) es la imagen más bonita del juego: fachadas iluminadas, faroles, torres.
- **Ciudad con identidad del libro:** fortaleza Venture, suburbio skaa, canal, fundiciones, muralla, refugios,
  faroles y agujas de hierro que sirven de anclas.
- **Guardias legibles:** vista, oído, alarma, persecución y búsqueda, con indicadores «?» y «!» que se leen bien.
  Una moneda rápida los derriba.
- **Pruebas:** 17 suites y unos 300 casos, regresión reproducible con `tools/run_regression.sh`.
  Pocos proyectos de una persona tienen esto.
- **CPU:** 5,5 ms de proceso y 2,7 ms de física por frame con 30.001 nodos (máquina de 4 núcleos en la nube,
  headless). Hay margen de CPU para gameplay.
- **Opciones, calidad, benchmark (F9) y panel de rendimiento (F3)** completos.

## Hallazgos por área

Prioridad: **P0** impide que sea un juego, **P1** daña mucho la experiencia, **P2** mejora.

### A. Diseño de juego

| # | Prio | Hallazgo | Evidencia |
|---|---|---|---|
| A1 | P0 | No hay bucle de juego. No hay misión, objetivo, puntuación, victoria ni progresión. Los guardias solo castigan: no hay motivo para acercarse a ellos. | No hay misiones ni objetivos en `scripts/`. Lo único con meta es el tutorial y su prueba cronometrada. |
| A2 | P0 | El jugador no tiene ataques. Solo puede derribar a un guardia con una moneda rápida. | `PROJECT_STATE.md`: «Ataques del jugador … no existe»; `guard.gd: receive_coin_hit`. |
| A3 | P1 | La ciudad es grande y está vacía: 8 guardias, 6 refugios y frascos repartidos en unos 800 m. | `luthadel_district.gd` (puestos de guardia y `refuge_data`). |
| A4 | P1 | Acero y Hierro son infinitos (`infinite: true`). No hay tensión de quedarse sin metal, y en el libro se queman y se acaban. | `metal_reserves.gd:21-22`. |
| A5 | — | ~~La rueda muestra 4 metales sin poder como interfaz muerta.~~ Error de esta auditoría: la rueda ya los marca como «pendiente». | `metal_wheel_ui.gd`. |
| A6 | P2 | No hay guardado de partida: solo opciones y progreso del tutorial. Ahora mismo no hace falta, porque no hay progresión. | `game_settings.gd`, `traversal_trial_recorder.gd`. |

### B. Fidelidad a Mistborn

**Bien:**
- Masa y anclas.
- Líneas azules.
- Monedas como munición.
- Estaño con dolor por luz y ruido.
- Arrastre de peltre.
- Bruma de noche.
- Capa de bruma.
- Frascos.
- Kelsier como mentor del tutorial.

**Falta, o choca con el libro:**

| # | Prio | Hallazgo |
|---|---|---|
| B1 | P0 | **El metal del enemigo no se usa.** Es el combate de Mistborn: empujar el casco de un soldado, arrancarle la lanza con Hierro, lanzarlo contra una pared. Los guardias llevan metal y no es un objetivo. |
| B2 | P1 | **No hay enemigos alománticos.** No hay lanzamonedas que te devuelvan las monedas, ni Inquisidores de Acero, ni hazekillers (soldados con armas y escudos de madera para anular el Acero). Sin ellos no hay duelo de Acero, que es el momento clave de la saga. |
| B3 | P1 | **No hay golpe ni banda.** El primer libro es una historia de golpe: la banda de Kelsier, infiltrarse en las fortalezas nobles, robar atium. La estructura de misiones casi viene dada. |
| B4 | P1 | **No hay dagas de cristal u obsidiana.** En el libro son el arma cuerpo a cuerpo del alomántico, precisamente porque el metal se puede empujar. |
| B5 | P2 | **La ceniza se quitó de la noche** (DEC-020). La ceniza que cae es la seña del Imperio Final: conviene recuperarla aunque sea en tejados, montones y al atardecer. |
| B6 | P2 | **Kredik Shaw no actúa como norte visual.** Hay agujas de hierro, pero no hay un monumento que ordene la ciudad desde el aire. |
| B7 | P2 | **No hay Atium ni Duralumin.** Son el clímax del poder; están bien como meta tardía. |

### C. Controles

| # | Prio | Hallazgo | Evidencia |
|---|---|---|---|
| C1 | P0 | Hay 28 acciones de entrada. La ficha de ayuda (F1) tiene unas 30 líneas con combinaciones y modos («Q · ESTE», Q+E, Q mantenida sobre metal = trípode, C mantenida + Espacio = salto cargado, Ctrl contextual distinto según el metal). Es demasiado para aprender y para recordar. | `input_setup.gd`; captura `07_help_card`. |
| C2 | P1 | Visión (V) y Foco (Ctrl) son modos aparte. En el libro, al quemar Hierro o Acero las líneas azules aparecen solas. | Ficha de ayuda. |
| C3 | P1 | La ficha del jugador mezcla teclas de desarrollo: F4 flotación, F8 renderer, F9 benchmark, F7 calidad. | Captura `07_help_card`. |
| C4 | P2 | Los controles han cambiado de un pase a otro (moneda, aterrizaje, Q/E, C). Sin pruebas con personas, cada cambio es una apuesta. | `CHANGELOG.md`, Pass 22–25. |
| C5 | — | Solo PC (decisión del director). El mando es opcional. | — |

### D. Lectura visual y arte

| # | Prio | Hallazgo | Evidencia |
|---|---|---|---|
| D1 | — | ~~**Desde el aire no se ve la ciudad.**~~ Retirado: el director quiere bruma canónica. La bruma lo vuelve todo gris. Volar sobre Luthadel es la fantasía principal, y no se ve dónde se va. | Capturas `03_air_boulevard`, `11_boulevard_keep`, `12_skaa_roofs`, `16_overview` (casi vacía). |
| D2 | P1 | **La primera imagen es casi negra.** En la aparición se ven un suelo azul oscuro y una silueta borrosa. | Captura `01_spawn`. |
| D3 | P1 | **Aviso permanente en el centro de la pantalla durante el vuelo:** «IMPACTO −28» y una frase larga («Espacio×2: moneda que frena · justo al tocar…»). Tapa justo donde se mira. | Todas las capturas en el aire. |
| D4 | P1 | **El HUD inferior es diminuto,** con texto gris de pocos píxeles sobre fondo oscuro. Los metales, la vida y los frascos apenas se leen. | Todas las capturas. |
| D5 | — | ~~**El personaje es provisional.**~~ Es intencionado por ahora, y el GLB ya está instalado (estaba en la rama `Character`). | `assets/characters/character.glb`. |
| D6 | P2 | **Los edificios son cajas con ventanas.** Funcionan con Estaño y bruma; de cerca se ven pobres. | Capturas `14_canal`, `15_wall_gate`. |
| D7 | P2 | **El título de la ventana dice «Luthadel Traversal Test District».** | `project.godot` `config/name`. |

### E. Audio

| # | Prio | Hallazgo |
|---|---|---|
| E1 | P1 | No hay música. |
| E2 | P1 | Hay 31 efectos, todos sintetizados con scripts de Python (`tools/gen_sfx*.py`). Sirven de marcador; no tienen la calidad de un juego. |
| E3 | P2 | La Alomancia no tiene firma sonora. En el libro el Bronce oye los pulsos de los metales: el sonido del poder es parte del canon. |

### F. Técnica y código

| # | Prio | Hallazgo |
|---|---|---|
| F1 | P1 | **No hay integración continua.** La regresión solo se ejecuta a mano. Godot 4.7.2 se descarga de GitHub, así que una acción de GitHub headless con `tools/run_regression.sh` es directa. |
| F2 | P1 | **Clases enormes:** `targeting_controller` 1.817 líneas, `luthadel_district` 1.775, `external_character` 1.175, `player_controller` 1.173, `steel_controller` 1.056. Cada cambio de sensación toca varias. |
| F3 | P2 | **Llamadas por nombre entre sistemas, a funciones privadas:** `call("_get_world_move_direction")` y `get("steel_intent_*")`. Un renombre rompe el juego sin error al cargar. |
| F4 | P2 | **13 señales sin ninguna conexión.** |
| F5 | P2 | **Prueba inestable:** `tests/pass21_city_guards` ya fallaba antes del refactor. |
| F6 | P2 | **La escena de Luthadel crea 30.001 nodos.** La CPU va bien, pero en la HD 620 objetivo no se ha medido. |
| F7 | P2 | **Las pruebas comprueban números, no la sensación.** 300 casos verdes no dicen si volar es divertido. |

### G. Proceso y documentación

| # | Prio | Hallazgo |
|---|---|---|
| G1 | P0 | **Nadie ha jugado.** Cada fila de `PROJECT_STATE.md` dice «sin probar con una persona». 25 pases sin ver a alguien jugar es el mayor riesgo del proyecto. |
| G2 | P1 | **Se documenta más que se construye:** 178 documentos y unas 93.000 palabras para 22.700 líneas de código. Cuesta saber qué manda. |
| G3 | P1 | **El proyecto se organiza por pases, no por la experiencia del jugador.** Lo muestran los nombres de build («PASS_025»), de pruebas («pass21_…») y de documentos. |
| G4 | P2 | **Historial grueso:** 26 commits para 25 pases. Con commits tan grandes, `git bisect` no sirve. |

### H. Riesgo legal

| # | Prio | Hallazgo |
|---|---|---|
| H1 | P1 | **Mistborn es propiedad intelectual de Brandon Sanderson (Dragonsteel).** Un juego de fans no se puede vender, y antes de publicar nada, aunque sea gratis, hay que leer su política de obras de fans. Si hay ambición comercial, conviene asesoría legal. El sistema de empujar y tirar por masa no es de nadie; los nombres, los lugares y el mundo sí. |

## Propuestas

### Nivel 1 — rápidas (días, sin cambiar el diseño)

1. ~~**Bruma por altura.**~~ Retirada: el director quiere bruma canónica.
2. **Aparición con vista:** primera cámara mirando a la ciudad iluminada, con Kredik Shaw o la fortaleza al fondo. Arregla D2.
3. **Aviso de impacto solo cuando el golpe es inminente** (por ejemplo, a menos de 1,5 s del suelo). La frase larga, solo las primeras tres veces. Arregla D3.
4. **HUD inferior:** el doble de tamaño de letra y más contraste. Arregla D4.
5. ~~**Rueda de metales.**~~ Ya existía («pendiente»).
6. **Ficha F1:** separar «Controles» de «Desarrollo», y que la del jugador tenga 10 líneas o menos. Arregla C3.
7. **Título de ventana en tiempo de ejecución** (`get_window().title = "Mistborn"`). Así no se cambia `config/name` y no se pierde la carpeta `user://`. Arregla D7.
8. **Integración continua** con GitHub Actions: descargar Godot 4.7.2, `--import` y `tools/run_regression.sh`. Arregla F1.

### Nivel 2 — medianas (semanas)

1. **Acero y Hierro sobre el metal de los guardias** (casco, lanza, hebilla):
   - empujar a un guardia lo lanza, o te lanza a ti si pesa más;
   - tirar de su arma se la quita.

   Es el combate más Mistborn que hay, y reutiliza todo el sistema de masa. Arregla B1 y A2.
2. **Daga de cristal y golpe con peltre** como cuerpo a cuerpo mínimo. Arregla B4.
3. **Consumo real de Acero y Hierro, y monedas como dinero y munición** a la vez (en el libro, el alomántico gasta su propio dinero). Arregla A4.
4. **Primer enemigo alomántico:** un lanzamonedas que empuja tus monedas de vuelta. Arregla B2.
5. **Personaje real:**
   - modelo con capa de bruma con borlas;
   - ya existe la integración de animaciones UAL1, solo falta el GLB.

   Arregla D5.
6. **Música adaptativa** que sube con la altura, la velocidad y la alarma. Cada metal con su sonido al quemarse. Arregla E1–E3.
7. **Partir las clases grandes** por responsabilidad (apuntado, intención de Acero, previsualización), con contratos explícitos en lugar de `call("_privado")`. Arregla F2 y F3.

### Nivel 3 — cambios abismales

1. **Convertir el laboratorio en un juego: «Una noche en Luthadel».**
   - La unidad de juego es una noche: la bruma sube, sales del refugio de la banda, cumples un encargo de golpe
     (robar, espiar en una fiesta noble, sabotear una fundición, rescatar a un skaa) y vuelves antes del alba.
   - El alba es el reloj: la bruma se retira y te quedas sin cobertura.
   - La progresión viene de la historia: metales nuevos, dinero (monedas) y alerta de la ciudad.

   Usa todo lo que ya existe: ciudad, guardias, refugios, frascos, bruma. Es la forma del primer libro.
2. **Combate diseñado por la relación de cada enemigo con el metal:**

   | Enemigo | Relación con el metal |
   |---|---|
   | Soldado con armadura | Vulnerable: se le empuja y se le desarma. |
   | Hazekiller | Madera: inmune al Acero; hay que usar el entorno o el cuerpo a cuerpo. |
   | Obligador | Sin metal; da la alarma. |
   | Lanzamonedas rival | Duelo de Acero. |
   | Inquisidor | Jefe. |

   Cada enemigo obliga a usar un poder distinto. Sin esta tabla, el combate será genérico.
3. **Controles desde cero, para teclado y ratón** (solo PC):
   - Seis verbos: empujar (clic izquierdo), tirar (clic derecho), saltar, peltre, moneda y rueda.
   - La fuerza se dosifica con el tiempo de pulsación y la rueda del ratón.
   - Las líneas azules aparecen siempre al quemar.
   - El tiempo lento solo como poder (atium), no como modo de apuntar.
   - Todo lo demás, contextual.
   - La ficha de ayuda cabe en una pantalla sin desplazarse.
4. **Dirección de arte estilizada y alcanzable,** en lugar de buscar realismo con cajas:
   - paleta del libro: gris ceniza, blanco de bruma, naranja de farol, azul de línea y rojo de Inquisidor;
   - siluetas fuertes;
   - monumentos para orientarse (Kredik Shaw como norte).

   Ya hay un shader pintado (`city_painted.gdshader`); comprometerse con ese camino.
5. **Menos ciudad, más densidad.** Un barrio de unos 200 m con 30 cosas que hacer vale más que 800 m vacíos.
   Recortar la ciudad hasta que esté llena.
6. **Proceso nuevo:**
   - congelar sistemas nuevos;
   - 5 personas juegan 20 minutos, grabadas, sin ayuda;
   - medir dónde se atascan, qué teclas no usan y cuándo dejan de jugar;
   - decidir solo con eso.

   La documentación se reduce a la biblia viva, el estado y el changelog. Los documentos por pase pasan al histórico.
7. **Separar la «capa Mistborn» del motor.** Nombres, lugares, metales y textos van en datos; la física de masa
   y el movimiento, en código genérico. Si el juego algún día se publica, se puede cambiar de mundo sin rehacerlo.
   Solo es necesario si hay ambición fuera del ámbito de los fans (H1).

## Orden recomendado

1. **Nivel 1 completo** (una semana): que lo que ya hay se vea y se entienda.
2. **Prueba con 5 personas** sobre el tutorial y 10 minutos de ciudad. Sin esto, no seguir.
3. **Rebanada vertical de «Una noche en Luthadel»:**
   - un encargo;
   - Acero y Hierro sobre el metal de los guardias;
   - daga;
   - un lanzamonedas;
   - el alba como reloj.

   Todo en un solo barrio.
4. **Otra prueba con personas.** Si la noche divierte, ampliar: más encargos, Zinc y Latón con los guardias
   (la IA ya oye y ve), y el Inquisidor.

## Lo que no se ha comprobado

- La sensación con teclado y ratón: nadie ha jugado en esta auditoría.
- Los FPS en GPU real y en la HD 620. Las cifras de llvmpipe de las capturas no valen como medida.
- El audio en altavoces.
- La política de obras de fans de Dragonsteel: hay que leerla antes de publicar nada.
- El tamaño de la ciudad (unos 800 m) se ha estimado por las coordenadas de guardias y refugios; no se ha medido el contorno.
