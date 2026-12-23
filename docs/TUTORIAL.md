# Tutorial — «Los tejados de Kelsier»

Escena: `scenes/tutorial.tscn`. Código: `scripts/tutorial/`. Prueba: `tests/tutorial_playtest.tscn`.

## Cómo se entra

- **Primer arranque de Luthadel:** una tarjeta ofrece el tutorial durante 16 s. Se acepta con **T**. Solo se ofrece una vez (`tutorial_offered`).
- **Siempre:** **Esc → Tutorial**.
- **Dentro del tutorial**, el menú Esc añade **Saltar lección** e **Ir a Luthadel**.
- Lo que se guarda en `GameSettings` son datos de progreso: `tutorial_done`, `tutorial_offered` y `tutorial_best_time`. «Restablecer» no los borra.

## Referencias y qué se tomó de cada una

| Referencia | Idea | Cómo se aplica aquí |
|---|---|---|
| *Super Mario Bros.* 1-1 ([análisis](https://medium.com/swlh/the-perfect-game-tutorial-analyzing-super-marios-level-design-92f08c28bdf7), [Game Developer](https://www.gamedeveloper.com/audio/no-more-tutorials-how-to-convey-information-through-design-repost-)) | El nivel enseña, sin texto: el obstáculo obliga a usar la mecánica. | Cada lección es un sitio al que no se llega sin el poder: la placa bajo un balcón alto, el tejado al otro lado del vacío, la torre sin metal. Se completa al **pisar la meta**, no al pulsar la tecla. |
| *Half-Life 2* / *Portal* ([TheGamer](https://www.thegamer.com/half-life-does-tutorials-right/), [Game Informer](https://www.gameinformer.com/opinion/2025/04/22/super-mario-64-and-portal-mastered-the-tutorial-and-modern-games-should-study)) | Una idea por sala, en orden, y cada una se apoya en la anterior. Texto mínimo. | Ocho lecciones con un solo poder nuevo cada una. Una frase y la tecla. El aviso se atenúa en cuanto usas el poder. |
| *Celeste* ([GDC: Designing Celeste](https://gdcvault.com/play/1024307/Level-Design-Workshop-Designing-Celeste)) | Fallar no cuesta nada: reaparición inmediata. | Caer a la bruma devuelve al punto de la lección en 0,18 s, sin daño ni pantalla de muerte. Caer en el patio en la lección de saltar con moneda también te devuelve arriba. |
| *Titanfall 2*, «The Pilot's Gauntlet» ([wiki](https://titanfall.wiki.gg/The_Pilot%27s_Gauntlet), [VICE](https://www.vice.com/en/article/titanfall-2-shows-that-creativity-can-still-triumph/), [Game Developer](https://www.gamedeveloper.com/design/designer-interview-getting-i-titanfall-i-s-controls-just-right)) | Después de aprender, una carrera cronometrada con mejor tiempo, que se repite por gusto. | Prueba final contra el reloj con medallas ORO, PLATA y BRONCE, mejor tiempo guardado y una placa REPETIR. |
| *Mirror's Edge* ([tutorial](https://mirrorsedge.fandom.com/wiki/Tutorial), [World of Level Design](https://worldofleveldesign.com/categories/level_design_tutorials/flow-tips-mirrors-edge.php)) | *Runner vision*: un color marca por dónde se va. | Una baliza ámbar se queda sobre la meta de la lección actual, y solo esa. |
| *Zelda: Breath of the Wild*, Gran Meseta ([Game Rant](https://gamerant.com/zelda-breath-of-the-wild-great-plateau-tutorial-introduction-design-effective/)) | Respeta al que ya sabe: puede ir por delante. | Si pisas la meta de una lección posterior, saltas a ella. También se puede saltar desde el menú o ir directo a Luthadel. |
| Nielsen Norman Group ([onboarding](https://www.nngroup.com/articles/onboarding-tutorials/)), [Game Developer: *Playful teaching*](https://www.gamedeveloper.com/design/playful-teaching-how-to-create-fun-and-immersive-tutorials), [Wayline: sin condescender](https://www.wayline.io/blog/designing-tutorials-without-patronizing) | Ayuda solo cuando hace falta. Mejor guiar que dar órdenes. Siempre se puede saltar. | **Escalera de pistas**: la pista explícita sale solo si pasan N segundos sin completar la lección o si caes 2 veces. Kelsier dice una frase por lección, con su tono, no un manual. |

## Lecciones

| # | Lección | Poder | Qué te obliga a hacer |
|---|---|---|---|
| 1 | MOVERSE | W A S D, ratón, Espacio | Bajar a la terraza. |
| 2 | ACERO | Q / clic izq. | Subir al balcón de 12 m empujando la placa del suelo. |
| 3 | LIGERO Y PESADO | Q a un objeto suelto | Mover el lingote: lo ligero sale volando, lo pesado te mueve a ti. |
| 4 | HIERRO | E / clic dcho. | Subir al tejado alto tirando del poste de hierro del borde. |
| 5 | CAER Y REBOTAR | Q al cerrarse el aro | Saltar al vacío, caer hacia una farola y pulsar Q en el último momento. Mantener Q también cruza, con menos fuerza. |
| 6 | SALTO CON MONEDA | Espacio + Espacio mantenido | Subir 14 m a una torre sin metal. |
| 7 | CAÍDAS | Espacio×2 justo antes de tocar el suelo (círculo blanco); más arriba es un rebote | Bajar 24 m al patio sin hacerte daño. El daño por caída está activo solo aquí. Si llegas con el Reflejo de Peltre en vez de con la moneda, te pide repetir. |
| 8 | VISIÓN | V | Subir a la muralla; su ancla está fuera de la vista, arriba a la derecha. |
| — | PRUEBA FINAL | todo | Farolas, Hierro, salto con moneda y caída al patio, contra el reloj. |

La prueba final repite las mismas distancias y desniveles que las lecciones 4 a 7, así que no enseña nada nuevo: solo añade el reloj. El reloj empieza al saltar de la muralla y para al pisar el patio final.

## Medallas

| Medalla | Tiempo |
|---|---|
| ORO | ≤ 22 s |
| PLATA | ≤ 32 s |
| BRONCE | más de 32 s |

Calibradas con el bot de la prueba automática. Va limpio pero sin atajos y se para antes de cada poder: **21,1 s**. El oro pide eso; la plata, una carrera limpia con alguna duda. Pass 25: con la física nueva, el mismo bot hace 26,8 s (plata). 2026-12-08 (alomancia dinámica, `docs/MOVIMIENTO_DINAMICO_2026-12-08.md`): **17,9 s** (oro). Las medallas no se han tocado. Como en el Gauntlet, el mejor tiempo es «de desarrollador». Están en `tutorial_director.gd` (`GOLD_TIME`, `SILVER_TIME`).

## Medidas que condicionan la geometría

Medidas con el bot. Si cambia la física, hay que volver a medir.

> **2026-12-08, alomancia dinámica** (`docs/MOVIMIENTO_DINAMICO_2026-12-08.md`). Cada empujón empieza con un golpe de velocidad y el resto se apaga en menos de un segundo; la moneda en el aire es un rebote; el Hierro llega sin rebotar.
>
> - **Cadena:** con Q mantenida ya no se planea hacia abajo. Cada farola te lanza hacia arriba y la siguiente solo se engancha cuando empiezas a caer. Con Q mantenida hasta el final se aterriza unos 40 m después de la última farola, a ~25 m/s. Por eso el tejado de aterrizaje de la lección 5 pasó de 25 m de fondo y 20 de ancho (z −125 a −150) a 50 × 24 m (z −125 a −175), y **todo lo que viene detrás se desplazó 25 m** en −z: torre, patio, muralla, prueba final y placas. El bot mira al tejado en vuelo: las farolas alternan de lado y el golpe abre la trayectoria unos 10 m. Si te pasas y caes al patio, un aviso te devuelve arriba (`out_zone`).
> - **Acero hacia arriba** desde una placa a tus pies: toque ~9 m; 0,2 s ~14 m; 0,4 s ~21 m; 0,8 s ~26 m. Mantener más forma un equilibrio (hover) en lo alto.
> - **Salto con moneda:** toque ~7,5 m; 0,5 s ~14 m; 1 s ~17,6 m; tope ~19 m. Soltar mientras subes corta la subida.
> - **Caídas:** Espacio×2 dentro de la ventana de aterrizaje (0,35 s antes de un golpe que duele; ~7,5 m a 22 m/s) frena la caída a 5 m/s. Más arriba es un rebote: desde −23 m/s te deja en ~+7 m/s (el golpe se limita a 30 m/s) y vuelves a caer desde algo más alto. Por eso la lección pide hacerlo con el círculo en blanco.
> - **Mantener Espacio tras un salto** ya no empuja el metal de debajo (`implicit_push_below` apagado). La pista de la lección 2 ya no lo menciona.

> **2026-12-23, caer y rebotar** (`docs/INVESTIGACION/00_DECISIONES.md`, segunda ronda). La lección 5 enseña el golpe justo: un solo rebote dorado en la primera farola llega al tejado, también con 0,1 s de retraso; con Q mantenida son dos rebotes normales. La geometría no ha cambiado.

> Pass 25 (feedback beta) subió la gravedad a 15 m/s², el vuelo a ×0,60 y la fuerza ×1,86 (`docs/PASS_25_FEEDBACK_BETA.md`). Se volvieron a medir el Acero hacia arriba, el salto con moneda de la prueba cronometrada y su tiempo. Las demás medidas son anteriores.

- **Acero hacia arriba:**
  - Solo elige la placa si estás encima y miras arriba (≥ ~35°).
  - Pass 25: 0,35 s te sube ~12 m; 0,4 s, ~14 m; medio segundo, ~27 m (antes ~11,6 m). La subida crece muy deprisa con el tiempo: la pista dice «un instante».
  - Si te pasas, aterrizas detrás del lingote de LIGERO Y PESADO.
  - La placa está a ras de suelo: un escalón de 0,14 m ya frena al jugador al andar.
- **Acero contra metal a tu altura:** solo da fuerza horizontal. Por eso las cabezas de las farolas están 15 a 19 m por debajo del tejado de salida.
- **Hierro a un tejado:**
  - El ancla tiene que estar **en el borde** (poste de 1,25 m). Si está retrasada, la fachada la tapa desde abajo.
  - Se llega encima del poste con la subida de llegada (alcance ~2,2 m sin Peltre).
- **Cámara:**
  - Mira como mucho a 62° hacia arriba.
  - Para la muralla de 18 m de VISIÓN hay que apartarse del muro (el bot tira desde unos 16 m). La pista lo dice.
- **Salto con moneda** (medidas anteriores a 2026-12-08; las actuales, arriba):
  - Es no lineal: 0,6 s ≈ 13 m; 0,8 s basta para 14 m; 1,2 s supera los 60 m.
  - Pass 25, desde los 16 m de la prueba cronometrada: 0,35 s sube 13,7 m (no llega a la torre de 30 m); 0,4 s, 16,6 m; 0,5 s, 24,5 m; 0,8 s, 48 m.
  - En vuelo se sigue subiendo al soltar. Por eso la torre es ancha (16×12) y pegada al patio, y pasarte de largo te devuelve arriba con un consejo.
- **Frenar** (anterior a 2026-12-08; ahora es rebote o aterrizaje, ver arriba):
  - Mantener Espacio al caer frena.
  - Mantenerlo después de frenar vuelve a lanzarte (salto con moneda). La lección pide soltarlo al ir despacio.
- **Cadena de la prueba final:**
  - Va alineada con el poste de VISIÓN: empujarlo te manda a lo largo del recorrido, no de lado.
  - Antes se aterrizaba a ~30 m/s; ahora a ~25 m/s. El tejado de aterrizaje tiene 35 m de fondo (z −287 a −322 desde 2026-12-08).

## Ajustar

- **Geometría y lecciones:** `tutorial_course.gd` → `_build()` y el array `stations`. Cada estación es un diccionario:

  | Clave | Contenido |
  |---|---|
  | `checkpoint` | punto de reaparición |
  | `goal` | AABB de la meta |
  | `prompt` / `hint` / `hint_delay` | aviso, pista y retraso de la pista |
  | `mentor` | frase de Kelsier |
  | `done` | texto al completar |
  | `fall_damage` | opcional |
  | `out_zone` / `out_message` | opcional |

  En los textos, `{TECLA}` se pinta como una tecla.
- **Flujo, pistas, reaparición y medallas:** `tutorial_director.gd`.
- **Presentación:** `tutorial_hud.gd`.
- **Comprobar después de tocar algo:** `godot --headless --path . res://tests/tutorial_playtest.tscn`.
  - Un bot juega el tutorial entero solo con entradas reales: cámara, andar y teclas pulsadas o mantenidas; sin teletransportes entre lecciones.
  - Si una lección no se puede pasar así, falla.
  - Resultado esperado: 14/14.

## Qué no está comprobado

Que las lecciones se pueden completar con los controles reales lo comprueba el bot.

No lo comprueba con una persona:

- cuánto se tarda la primera vez;
- si el texto se lee a tiempo;
- si la baliza se ve bien con la bruma.

Para eso hace falta probarlo a mano.
