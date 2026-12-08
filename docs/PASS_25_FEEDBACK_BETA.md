# Pass 25 — Opinión del beta tester (build Pass 20)

Ejecutado en Godot 4.7.2 con pruebas automáticas. Sin probar con una persona.
Amplía `docs/PASS_25_CONTROLES_NPC_TEJADOS.md`; los controles de ese documento no cambian.

## Qué pidió y qué hay ahora
| # | Pidió | En Pass 25 antes de este cambio | Ahora |
|---|---|---|---|
| 1 | Contornos azules solo con Estaño | A medias: sin Estaño no había contornos; con Estaño solo se marcaba la parte del cuerpo tapada por una pared | Con Estaño, la gente a la vista también lleva contorno azul y un tinte suave. Sin Estaño, nada |
| 2 | Agarrarse a paredes | Solo había subida a cornisas | Agarre a pared en el aire (abajo) |
| 3 | Gastar Peltre solo al caer fuerte en vez de morir | Hecho en Pass 22: el Reflejo de Peltre gasta de la reserva aunque no lo quemes. Pass 25 añadió el aterrizaje con moneda | Sigue igual. Además las caídas hacen menos daño (abajo) |
| 4 | Saltar más alto | 1,19 m | 2,06 m |
| 5 | Quemar Estaño debe despejar la bruma y mostrar los contornos | Quemar: bruma ×0,28 y siluetas a 45 m. Lo demás pedía avivar | Quemar: bruma ×0,07 y contornos a 75 m. Avivar solo llega más lejos |
| 6 | La moneda solo va vertical y cae lenta | WASD ya inclinaba el salto con moneda (Pass 23), pero la moneda caía recta a 8 m/s | La moneda sale a 18 m/s en contra del empuje: abajo, y atrás si inclinas con WASD |
| 7 | Más fuerza, menos flotación, más gravedad, menos daño por caída | — | Gravedad 15 m/s², vuelo 9,0 m/s², fuerza ×1,86, 4 de daño por m/s de más |

## Física
| Ajuste | Antes | Ahora | Dónde |
|---|---|---|---|
| Gravedad | 9,81 m/s² | 15 m/s² | `player_controller.gd` `gravity` |
| Gravedad en vuelo alomántico | 0,58 × 9,81 = 5,7 m/s² | 0,60 × 15 = 9,0 m/s² | `flight_gravity_scale` |
| Velocidad de salto | 4,9 m/s | 7,75 m/s | `jump_velocity` |
| Fuerza alomántica | 1,40 | 2,60 | `allomantic_force_model.gd` `HERO_STRENGTH` |
| Respuesta máxima de un objetivo | 80 m/s² | 200 m/s² | `MAX_TARGET_RESPONSE_ACCELERATION` |
| Aterrizaje sin daño (sin Peltre / quemando / avivando) | 13 / 27 / 45 m/s | 19 / 40 / 60 m/s | `pewter_controller.gd` |
| Daño por m/s de más | 9 | 4 | `player_vitals.gd` `damage_per_speed` |
| Umbral de tropiezo (¹) | 9 m/s | 13 m/s | `player_vitals.gd` `stumble_impact_speed` |
| Tropiezo con arrastre (leve / fuerte) | 7 / 4,5 m/s | 11 / 7 m/s | `drag_stumble_speed_*` |
| Velocidad de la moneda al salir | 8 m/s, recta abajo | 18 m/s, contra el empuje | `traversal_controller.gd`, `coin.gd` |
| Sostenerse en vuelo se engancha subiendo hasta | 6 m/s | 12 m/s | `steel_controller.gd` `hover_engage_max_rise_speed` |

(¹) Sin arrastre, solo se tropieza en un aterrizaje que duele, como en Pass 25. Los umbrales suben con el salto nuevo: un salto normal aterriza a ~7,75 m/s, y el arrastre fuerte aún lo hace tropezar.

Alturas, con el rozamiento del aire:
- Sin daño y sin Peltre: hasta unos 12,5 m (antes 8,8 m).
- Sin Peltre en la reserva, una caída mata desde unos 82 m (antes 42 m).
- El límite de 70 de daño ya no se alcanza: el daño con límite llega como mucho a 14 × 4 = 56. Por encima de 14 m/s de más (unos 41 m) la caída no tiene límite, como antes.

## Agarre a pared (nuevo)
- En el aire, si te mueves contra una pared casi vertical, te quedas agarrado. No hace falta ninguna tecla.
- Resbalas a 1 m/s. Con Peltre ardiendo, a 0,15 m/s.
- **Espacio** = salto de pared: hacia arriba con la fuerza de un salto (×Peltre) y 6 m/s hacia fuera. WASD añade 3 m/s hacia ese lado.
- Ese Espacio cuenta como la primera pulsación de Espacio×2: si vuelves a pulsar, es un salto con moneda.
- **C** te suelta. Mientras la mantienes no te vuelves a agarrar.
- **Q/E** te sueltan y usan el poder como siempre.
- No te agarras:
  - mientras subes a más de 1 m/s (un salto termina su subida y puede llegar a una cornisa);
  - con los pies a menos de 0,8 m del suelo;
  - si caes a más de 16 m/s (32 con Peltre);
  - con Q/E pulsadas o con una fuerza de Acero/Hierro activa (salto con moneda, Empujar abajo).
- Con una cornisa a tu alcance, manda la subida a la cornisa.
- Las dos primeras veces sale el aviso «EN LA PARED · Espacio salta · C suelta». La tarjeta F1 tiene una línea nueva.
- Código: `scripts/metals/wall_grab.gd` (nodo `Player/WallGrab`, `get_wall_grab()`). Los ajustes están en el inspector.

## Estaño
- **Quemar** despeja la bruma (×0,07, antes ×0,28) y marca a la gente hasta 75 m (antes 45 m):
  - tras una pared, cuerpo relleno en #008CFF, como antes;
  - a la vista, contorno azul y tinte suave (`tin_silhouette.gdshader`: `outline_alpha`, `visible_tint_alpha`).
- Quemar ya da la visión nocturna, el alcance de dibujo en la bruma y el brillo de metales que antes solo daba avivar.
- **Avivar** se queda como extensión de la biblia (S-ES-04): contornos a 110 m, oído ×2,4, sin dolor. Sigue con el riesgo de Pass 24 (farol de frente y ruido fuerte aturden).
- Sin Estaño no hay ningún contorno.

## Moneda y salto con moneda
- La moneda sale disparada contra el empuje que recibes. Sin WASD, recta hacia abajo. Con WASD, hacia abajo y hacia atrás (inclinación de Pass 23, hasta 25°).
- Así la línea de empuje apunta adonde quieres ir, y el salto con moneda sirve para corregir la trayectoria.

## Medidas (misma prueba antes y después)
| Medida | Antes | Ahora |
|---|---|---|
| Salto normal | 1,19 m | 2,06 m |
| Caída de 10 m | 13,8 m/s, hace daño | 17,1 m/s, sin daño |
| Caída de 20 m | 55,5 de daño | 19,1 de daño |
| Caída de 90 m sin Peltre | muere | muere (45,6 m/s) |
| Caída de 90 m con 100 de Peltre en la reserva | el Reflejo gasta 47,8 | el Reflejo gasta 53,1; acaba con 100 PV |
| Salto con moneda recto: subida (P25_13) | 6,2 m | 12,3 m |
| Salto con moneda con W: velocidad hacia delante (P25_14) | 9,6 m/s | 14,1 m/s (sube 11,2 m) |
| Velocidad de la moneda, recta / con W | (0; −9,8; 0) / (0; −9,7; 0,56) | (0; −21,7; 0) / (0; −19,8; 9,0) |
| Moneda de 25 m al suelo | 0,62 s | 0,38 s |
| Estaño quemando: bruma / alcance | ×0,28 / 45 m | ×0,07 / 75 m |
| Estaño avivando: alcance | 75 m | 110 m |
| Agarre: lo que resbalas en 1 s | — | 1,0 m |
| Salto de pared | — | (−6; 7,75; 0) m/s contra una pared en +X |

Capturas sin Estaño y con Estaño: `docs/capturas/pass25_estano_contornos.jpg` (sale de `tests/tin_outline_probe.tscn`).

## Tutorial
- Las cadenas de faroles están ajustadas al metro.
  - Con vuelo ×0,62, la cadena de la prueba cronometrada no llega a su tejado; con ×0,70, tampoco la de la lección ENCADENAR.
  - Por eso el vuelo se queda en ×0,60. Para que flote menos, primero hay que acortar esos huecos.
- Lección ACERO:
  - Con la fuerza nueva, medio segundo de Q te sube unos 27 m y aterrizas detrás del lingote de la lección siguiente.
  - La pista dice ahora «mantén {Q} un instante».
  - El bot mantiene 0,4 s: sube unos 14 m y aterriza en z ≈ −32, como antes.
- Salto con moneda de la prueba cronometrada, desde 16 m hasta la torre de 30 m (cima medida):
  - 0,35 s → 29,7 m, no llega; 0,4 s → 32,6 m; 0,5 s → 40,5 m; 0,8 s → 64,3 m;
  - antes, 0,8 s bastaban justo para la torre.
- Prueba cronometrada del bot (mismas entradas): 26,8 s, plata (antes 21,3 s, oro).
  - Con 0,4 s de salto con moneda baja a 24,2 s. El resto se va sobre todo en frenar la caída final: 4,7 s para 29 m.
  - El bot se dejó como estaba: pasa la prueba y no hace falta oro.

## Pruebas
- Nueva: `tests/pass25_feedback_playtest.tscn`, P25_01–P25_20, 20/20.
- Captura: `tests/tin_outline_probe.tscn` (necesita pantalla: `xvfb-run`; deja los PNG en `$SHOT_DIR`).
- Cambiadas a propósito porque cambió el contrato:
  - `pass19_pewter_playtest`: salto 1,8–2,3 m; caídas de 18 → 30 m y de 45 → 90 m;
  - `pass20_systems_playtest`: TIN03 (quemar = ×0,07, avivar ≤ quemar), TIN04 (persona lejana a −90 m), PEW13 (caída de 12 → 16 m);
  - `pass20_city_playtest`: `tin_burning_clears_mist`;
  - `pass22_movement_playtest`: D1 (30 m: daño entre 0 y 70, sobrevive), D2 (55 → 90 m), P3, S1 (12 → 16 m);
  - `bible_pewter_tin_playtest`: T2 (48 → 80 m);
  - `city_small_jumps_playtest`: el bot salta si se atasca (con 2 m de salto pasa el caballete y cae en un faldón demasiado inclinado para subirlo andando);
  - `tutorial_playtest`: Acero de 0,55 a 0,4 s.
- Regresión: 15 suites, 299 casos, 0 fallos, sin errores de script.

## Riesgos y qué probar a mano
- Sin probar con una persona. El agarre no tiene animación.
- El agarre lee la pared con un rayo a la altura del pecho. En fachadas con una colisión rara puede fallar.
- Todo lo ajustado a mano con la física anterior puede haber cambiado. Solo se volvió a medir lo que fallaba: lecciones y cadenas del tutorial, medidas de `docs/TUTORIAL.md`, alturas de los tejados.
- FPS sin medir. El agarre añade dos rayos por fotograma en el aire.
- El salto con moneda es muy sensible al tiempo que mantienes la segunda pulsación (ver Tutorial). Antes hacía falta mantener casi el doble para la misma altura.
- `pass21_city_guards` falló dos veces durante este trabajo (un guardia bajo el muelle; una patrulla sin avanzar) y pasó al repetirla. Los guardias tienen su propia gravedad (9,8) y no usan nada de este cambio. En la base pasó la única vez que la corrí: no sé si allí también falla a veces.

## Decisiones del usuario
1. El tester pide quitar avivar el Estaño. Se mantuvo porque la biblia (S-ES-04) lo usa: alcance, oído y aturdimiento. ¿Se quita?
2. Vuelo ×0,60 (9,0 m/s²). ¿Se acortan los huecos del tutorial para subirlo?
3. Con 4 de daño por m/s, el límite de 70 ya no se alcanza. ¿Se deja, o se retocan el límite y el umbral de 14 m/s?
4. El oro de la prueba cronometrada (22 s) estaba calibrado con el bot, que ahora hace 26,8 s. ¿Se recalibra?
