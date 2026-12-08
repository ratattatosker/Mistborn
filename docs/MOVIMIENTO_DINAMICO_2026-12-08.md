# Alomancia dinámica: golpes, arcos y rebotes (2026-12-08)

Petición del director, literal:

1. «Quita avivar estaño, solo quemalo tendra los mismos resultados que quemarlo (por lo menos por ahora)»
2. «siento que los poderes (Steel y Iron) no están bien hechos para mantenerse en el aire (o ir cayendo y subiendo, como me imagino a un mistborn)»
3. «ahora el coin jump se siente extraño porque se siente como un jetpack continuo, no se siente dinámico (NO ESTOY DICIENDO QUE QUITES MANTENER, ESTOY DICIENDO QUE CÓMO ESTÁ HECHO ESTÁ MAL)»
4. «NO ME IMPORTA LO QUE DIGA LA BIBLIA NI NINGUNA DOCUMENTACIÓN, TU HAZ LO QUE CREES QUE ESTÁ BIEN SEGÚN LAS REFERENCIAS EXITOSAS»

Por el punto 4, este documento **manda sobre la biblia y sobre los documentos anteriores** en Acero, Hierro, salto con
moneda, freno con moneda, gravedad del vuelo y Estaño. En salto normal y aterrizaje sigue mandando
`docs/MENOS_FLOTACION_MONEDA_DISPARO_2026-12-08.md`.

## La idea

Antes, Acero, Hierro y Espacio mantenido eran **fuerzas continuas**: mientras mantenías la tecla, empujaban igual. Por
eso el salto con moneda era un jetpack (la altura crecía en línea recta con el tiempo pulsado) y una cadena de farolas
era un planeo largo hacia abajo a 30 m/s, sin subir nunca.

Ahora cada acción que te mueve es un **golpe** de velocidad al empezar, más un empuje corto que se apaga solo:

- **El golpe** pone tu velocidad, en la línea del metal, en un valor fijo según la distancia. Lo que llevabas en contra
  se anula (si caías, dejas de caer). El cambio está limitado a 30 m/s y dos golpes no se suman.
- **Mantener** alarga el gesto (más altura o más velocidad), pero se apaga en menos de un segundo. Nunca te acelera
  hacia arriba de forma indefinida.
- **Entre golpe y golpe manda la gravedad**, completa. Por eso hay arcos: subes, haces cima, caes y el siguiente metal
  te relanza.

### Referencias y qué se tomó

| Referencia | Qué hace | Cómo se aplica aquí |
|---|---|---|
| *Celeste* y «Building a Better Jump» (Kyle Pittman, GDC 2016) | La altura variable se consigue con la gravedad: soltar el botón la sube, no hay empuje continuo. El dash es una velocidad instantánea | Salto con moneda: golpe + apoyo que se apaga; soltar mientras subes duplica la gravedad hasta la cima. El golpe de Acero es el «dash» del Mistborn |
| *Spider-Man* (Insomniac, 2018) y *Spider-Man 2* (Treyarch, 2004) | Abandonaron la simulación física del balanceo porque no se sentía como un superhéroe. El ritmo es de arcos: cada telaraña te lanza y luego caes | Cadena con Q mantenida: un golpe por metal y la siguiente solo se engancha cuando empiezas a caer. El Hierro es un *zip* que llega en un tiempo fijo |
| *Celeste* («Celeste & Forgiveness») | El juego ayuda en silencio en el momento crítico | El aterrizaje con moneda (parry) perdona 0,35 s antes del golpe |

Fuentes:

- [Game Informer: How Web Swinging Works In Spider-Man](https://www.gameinformer.com/b/features/archive/2018/04/06/how-web-swinging-works-in-spider-man.aspx)
- [PlayStation Blog: entrevista a Insomniac](https://blog.playstation.com/2018/09/06/insomniac-interview-the-tech-behind-marvels-spider-man)
- [GDC 2019, Jamie Fristrom: Classic Game Design Postmortem: Swinging](https://gdcvault.com/play/1025725/Classic-Game-Design-Postmortem-Swinging)
- [Maddy Thorson: Celeste & Forgiveness](https://maddymakesgames.com/articles/celeste_and_forgiveness/)
- Kyle Pittman, «Math for Game Programmers: Building a Better Jump», GDC 2016 ([listado del Vault](https://gdcvault.com/play/1023148/contactUs))

Son las mismas fuentes de `docs/INVESTIGACION_MOVIMIENTO_FEEL_2026-12-08.md`, que proponía este cambio (Acero y Hierro
por velocidad objetivo en vez de fuerzas).

## Qué se ha hecho

| N.º | Petición | Hecho |
|---|---|---|
| 1 | Quitar avivar Estaño | Ctrl ya no aviva el Estaño. Quemarlo da lo que daba avivarlo: bruma ×0,07 (de ~45 a ~640 m de visibilidad), siluetas a 110 m y oído ×2,4. No tiene el coste extra, el deslumbramiento ni el alivio del dolor de avivar. La pista del HUD y de la rueda dice solo «V quemar» |
| 2 | Acero en el aire | Q empieza con un golpe de 15 m/s × alcance en la dirección del empuje, y sigue empujando al 70 % durante 0,25 s, que se apaga hasta 0,8 s. Ahí el empuje se agota. Si Q sigue pulsada y estás en el aire, engancha el siguiente metal **cuando empiezas a caer**. Una pulsación nueva empuja cuando tú quieras |
| 2 | Acero sobre un trípode | En el aire, si el metal está debajo y con otros metales te rodea (un trípode podría formarse), el golpe va recto hacia arriba: es la suma de los tres empujes. Subes de golpe y te quedas en equilibrio arriba: desde 12 m, a ~27 m. Con un solo metal, el golpe va en línea recta lejos de él, como siempre |
| 2 | Hierro en el aire | E empieza con un golpe de 12 m/s × alcance hacia el ancla. Luego vas hacia ella a 26 m/s (45 m/s²), frenando lo justo para llegar sin rebotar, y la deriva lateral se apaga (25 m/s²) |
| 2 | Mantenerse en el aire | Gravedad completa en vuelo (antes ×0,60 mientras actuaba un metal). La altura la dan los golpes, no flotar |
| 3 | Salto con moneda dinámico, manteniendo | Desde un salto: golpe de 21 m/s × alcance hacia arriba. Mantener Espacio da un apoyo del 70 % de la gravedad que se apaga en 1 s: la velocidad de subida solo baja, nunca sube. Soltar mientras subes duplica la gravedad hasta la cima (altura variable, como *Celeste*) |
| 3 | Espacio×2 en el aire | Rebote: golpe de 15 m/s × alcance hacia arriba; conservas la velocidad horizontal. Cerca de un golpe que duele (ventana de 0,35 s) es el aterrizaje con moneda: la caída se corta a 5 m/s, sin golpe |
| 4 | Lo que funcione | Mantener Espacio tras un salto, o pulsarlo una vez alto en el aire, ya no empuja el metal de debajo («Empujar abajo» implícito, de la biblia). Queda tras `implicit_push_below` |

**Alcance** es el factor de distancia de siempre (`range_factor`): 1,0 de cerca, 0,42 a 35 m.

### Interpretación de la petición 1

La frase dice «solo quemarlo tendrá los mismos resultados que quemarlo», que se lee como «que avivarlo». Se ha hecho
así: quemar da los sentidos de avivar.

La otra lectura posible es quitar avivar y dejar quemar como estaba. Para eso basta con volver a poner los valores de
quemar en `tin_controller.gd`:

- `mist_density_burning` = 0.35
- `silhouette_range_burning` = 75
- `hearing_burning` = 1.6

## Medidas antes y después

Sonda: `godot --headless --path . res://tests/feel_metrics_probe.tscn`. El «antes» es la medida de esta mañana con el
modelo anterior, salvo las dos filas de Q sobre una placa: esas son `-- --legacy` (sin golpes, empuje que no se agota,
gravedad de vuelo ×0,60) con la placa en el mismo sitio que ahora, a ras de suelo bajo el origen alomántico.

| Medida | Antes | Ahora |
|---|---|---|
| Salto con moneda, toque | 6,0 m | 7,5 m (sale a 20 m/s) |
| Salto con moneda, 0,5 s | 15,5 m | 14,0 m |
| Salto con moneda, 1 s | 22,6 m | 17,6 m |
| Salto con moneda, 2 s | 37,7 m (sigue subiendo mientras pulsas) | 19,2 m (tope ~19 m) |
| Velocidad de subida tras el golpe | se mantiene a 15 m/s mientras pulsas | solo baja |
| Espacio×2 cayendo a 20 m/s, a 25 m del suelo | empieza a frenar a 0,13 s; parado a 0,87 s, a 14,3 m | rebote al instante: +8,6 m/s, a 23,4 m |
| Andar + rebotes encadenados (Espacio×2 al bajar de 4,5 m) | — | 9 rebotes en 10 s sin tocar el suelo, 64 m, cimas de 6,7–7,3 m |
| Q en el aire, ancla 2 m detrás: velocidad a 0,1 / 0,25 / 0,5 / 1 s | 4,7 / 11,7 / 22,6 / 31,9 m/s | 17,4 / 21,9 / 26,9 / 27,6 m/s (el empuje se agota a 0,8 s) |
| Q sobre una placa a tus pies: toque / 0,2 s / 0,4 s / 0,8 s | 0,2 / 4,1 / 15,5 / 47,0 m | 8,7 / 14,2 / 20,9 / 25,8 m |
| Q sobre una placa, mantenida 2,5 s | 75,4 m (empuja todo el rato) | 31,8 m: al agotarse el empuje entra el equilibrio (hover) y te sostiene arriba |
| Hierro a un ancla a 31,6 m | 3,6 s, con un vaivén de ida y vuelta | 1,42 s, sin vaivén |
| Hierro a una farola a 25 m (6 m de alto) | se acerca en 1,65 s | 1,15 s |
| Hierro a una pared a 25 m (8 m de alto) | 1,85 s, llega a 7,9 m/s | 1,18 s, a 12,5 m/s |
| Cadena de farolas del tutorial con Q mantenida | planeo hacia abajo a 30 m/s, sin subir | arcos: sube de 22 a 33 m, cima y caída |
| Prueba cronometrada del tutorial (bot) | 25,1 s (plata) | 17,9 s (oro) |

## Tutorial

Las cadenas ya no planean hacia abajo, así que la geometría se volvió a medir:

- **Lección 5 (cadena):**
  - El tejado de aterrizaje pasa de 25 × 20 m a 50 × 24 m (z −125 a −175).
  - Recoge tanto a quien suelta Q tras la primera farola como a quien la mantiene hasta el final (aterriza unos 40 m
    después de la última farola).
  - Si te pasas y caes al patio, un aviso te devuelve arriba.
- **Todo lo que va detrás** (torre, patio, muralla, prueba final y placas) se desplazó 25 m en −z.
- **Textos:**
  - Cadena: subes, caes y la siguiente farola te relanza.
  - Moneda: mantener sube más.
  - Caídas: Espacio×2 justo antes del suelo frena; más arriba, rebota.
  - Lección 2: ya no menciona «mantén Espacio para empujar lo de debajo».

Detalle en `docs/TUTORIAL.md`.

## Dónde está y cómo volver atrás

| Qué | Dónde | Ahora | Antes / para desactivar |
|---|---|---|---|
| Golpe de Q | `steel_kick_speed` (`steel_controller.gd`) | 15 | 0 = sin golpe |
| Empuje de Q sobre ti | `steel_player_sustain`, `steel_sustain_full_seconds`, `steel_sustain_end_seconds` | 0,7 · 0,25 s · 0,8 s | 1,0 · — · 99 (no se agota) |
| Q mantenida espera a caer | `held_rearm_max_rise_speed` | −1 m/s | 30 = engancha enseguida |
| Golpe recto sobre un trípode | `_kick_player` y `_tripod_surrounds` (`steel_controller.gd`) | si te rodean | quitar la condición: golpe por la línea |
| Golpe del salto con moneda | `coin_kick_speed` | 21 | sin equivalente: el modelo anterior (tope de subida de 15 m/s) se ha borrado |
| Rebote en el aire | `coin_bounce_kick_speed` | 15 | 0 = sin rebote |
| Apoyo de Espacio mantenido | `space_push_support`, `space_push_support_seconds` | 0,7 g · 1 s | — |
| Soltar corta la subida | `space_release_rise_gravity_scale` (`player_controller.gd`) | ×2 | 1 = sin corte |
| Golpe de E | `iron_kick_speed` (`iron_controller.gd`) | 12 | 0 |
| Llegada de E | `iron_zip_speed`, `iron_zip_acceleration`, `iron_zip_side_damping`, `iron_zip_stop_distance` (`player_controller.gd`) | 26 m/s · 45 m/s² · 25 m/s² · 0,9 m | `iron_zip_speed` 0 = fuerza como antes |
| Tope de un golpe | `kick_max_delta_v` | 30 m/s | — |
| Gravedad del vuelo | `flight_gravity_scale` | 1,0 | 0,60 |
| «Empujar abajo» implícito | `implicit_push_below` | apagado | encendido |
| Estaño sin avivar | `set_flare` en `metal_reserves.gd` (`metal != &"tin"`) y valores de quemar en `tin_controller.gd` | quemar = 0,07 · 110 m · ×2,4 | quitar la condición; quemar 0,35 · 75 m · ×1,6 |

El esquema clásico de teclas (`bible_controls` = false; el juego no lo usa, solo pruebas antiguas) usa el mismo
empuje de moneda: golpe y apoyo que se apaga.

La opción «Vuelo sin flotar» ya no sale en Opciones: con la gravedad completa siempre no hace nada. La clave sigue en
`game_settings.gd` para no romper partidas guardadas.

Volver a todo lo anterior de golpe: revertir el commit de este cambio.

## Pruebas

- `gravity_numbers_playtest`: 11/11, ajustadas al modelo nuevo.
  - GN4: el salto con moneda es un golpe, no un jetpack. Toque > 6 m, ganancias decrecientes, tope < 24 m y la
    subida no acelera tras el golpe.
  - GN6: quemar Estaño despeja la bruma y Ctrl no añade nada.
  - GN7: el golpe del salto con moneda.
  - GN10: Espacio×2 cayendo rebota al instante.
- `feel_metrics_probe`: ahora mide Q por tiempo de pulsación y el ritmo de rebotes. La placa del Acero hacia arriba
  queda bajo el origen alomántico, a ras de suelo: antes quedaba casi a la altura del cuerpo e inclinaba el empuje 45°.
- Tutorial: 14/14 con el trazado nuevo.
- Ajustadas al modelo nuevo: F2 de `pass22_movement_playtest` (distancia máxima con el empuje activo, desde 33 m), la
  moneda de `player_core_playtest` (el apoyo frena la pérdida de velocidad frente a una caída libre; ya no se exige que
  la velocidad suba) y la bruma de `pass20_city_playtest` (quemar despeja, Ctrl no añade nada).
- Regresión (`tools/run_regression.sh`): 19 suites, 0 fallos. `check_all`: 151 scripts, 0 fallos. Python: 17/17.

## Qué no está comprobado

- **Nadie lo ha jugado.** Todo lo de arriba son medidas y un bot. Los valores (golpes de 15, 21, 15 y 12 m/s, 0,8 s de
  empuje, 1 s de apoyo) son un primer ajuste, para revisar al jugar.
- **La zona muerta vertical de la cámara** (la fase 0 de la investigación) no se ha hecho.
- **Q mantenida sobre metales muy por debajo** sube en cada arco. El alcance la limita: a más altura, golpes más
  débiles.
- **Q mantenida en lo alto del alcance:** tras agotarse un empuje a ~36 m de un solo metal, en una prueba la Q mantenida
  no volvió a engancharlo hasta caer a ~21 m (lo decide la selección de objetivo, no la fuerza). No se ha tocado.
- **Capturas** del tutorial en `docs/capturas`: anteriores al nuevo trazado.
