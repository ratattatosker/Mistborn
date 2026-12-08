# Menos flotación y moneda como disparo (2026-12-08)

> **Actualización (mismo día, director):** `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` sustituye la gravedad del vuelo
> (ahora completa siempre; la opción «Vuelo sin flotar» ya no sale), el lanzamiento de 12 m/s del salto con moneda
> (ahora un golpe de 21 m/s con apoyo que se apaga) y el freno con moneda (ahora rebote, o aterrizaje justo antes del
> suelo). Salto normal, aterrizaje, moneda-disparo y velocidad horizontal fija siguen como aquí.

Petición del director: sacrificar realismo físico por una experiencia de juego más agradable. Hay que bajar la
sensación de flotar en todo el juego y convertir las monedas en disparos que actúan sobre el jugador, en vez de
objetos reales.

Manda sobre `docs/INVESTIGACION_GRAVEDAD_2026-12-08.md` en la altura del salto, la caída del salto y la gravedad
del vuelo. Lo demás de ese documento sigue vigente (tope de 15 m/s al pulsar Espacio, Estaño).

## Qué se pidió y qué se ha hecho

| N.º | Petición | Hecho |
|---|---|---|
| 1.1 | Se acelera muy despacio al subir y muy deprisa al bajar | El salto con moneda (y «Empujar abajo») que sale de un salto normal lanza al instante a 12 m/s. Con Espacio mantenido sigue subiendo a 15 m/s |
| 1.1 | Al andar o correr, el salto con moneda debe llevar una velocidad horizontal preprogramada, no el impulso real | 7 m/s en la dirección de WASD, igual andando que corriendo. Sin WASD, sube recto. Este salto ya no se inclina con WASD |
| 1.1 | Menos flotación en general | En vuelo, sin metal actuando, la gravedad es la completa también al subir (antes solo al caer). Siguen con gravedad de vuelo (×0,60) los empujes activos y las gracias cortas de cadena de Acero (0,55 s) y de soltar Hierro (0,5 s) |
| 1.2 | El salto normal, del tamaño del personaje o un poco menos, y que caiga más rápido | 1,80 m (el cuerpo mide 1,86). Cae ×2 desde la cima hasta la altura de despegue |
| 1.3 | Al aterrizar no debe deslizarse | Al tocar el suelo se conservan como mucho 5,5 m/s, o tu velocidad de carrera si mantienes una dirección. Te paras en un paso o dos |
| 2 | Moneda = disparo instantáneo | Espacio×2 lanza un rayo de hasta 35 m en la dirección del empuje. La moneda aparece en el punto de impacto ese mismo fotograma y la fuerza actúa desde el siguiente. Si no hay nada a 35 m, no sale moneda ni hay empuje. La moneda desaparece 0,6 s después de soltar |

**Nota sobre el salto (1.2):** el salto ya medía 2,06 m desde Pass 25, más que el cuerpo. La sensación de «salta
demasiado bajo» encaja con la build de Pass 20 (1,19 m). Se ha bajado a 1,80 m, que es lo que pide la cifra
(«del tamaño del personaje o un poco menos»).

**Canon:** las monedas que empuja un alomántico van casi a velocidad de bala, así que el disparo instantáneo
encaja también con los libros.

## Medidas antes y después

Sonda: `godot --headless --path . res://tests/feel_metrics_probe.tscn`. El «antes» de salto y aterrizaje se mide
con `-- --legacy`. El «antes» de la moneda sale de las medidas de esta mañana (la moneda física ya no existe).

| Medida | Antes | Ahora |
|---|---|---|
| Salto normal | 2,06 m · sube 0,52 s · baja 0,45 s · 0,97 s en el aire | 1,80 m · sube 0,48 s · baja 0,37 s · 0,85 s |
| Salto con Peltre | 4,25 m | 3,73 m |
| Aterrizar a 25 m/s sin pulsar nada | patina 18,1 m | 0,71 m |
| Moneda desde 25 m de altura | 0,38 s hasta tocar el suelo; luego empieza a frenar | en el suelo al instante; empieza a frenar a los 6 fotogramas (0,1 s) |
| Salto con moneda, toque | 2,75 m | 6,1 m |
| Salto con moneda, 0,3 s | 11,6 m | 12,5 m |
| Salto con moneda, 0,7 s | 20,6 m · 4,1 s en el aire | 18,2 m · 3,4 s |
| Salto con moneda, 1,0 s | 25,1 m | 22,6 m |
| Salto con moneda, 2,0 s | 40,2 m | 37,7 m |
| Salto con moneda corriendo | tu impulso real (7,4 m/s corriendo; 4,6 andando) | 7,0 m/s fijos andando o corriendo |
| Prueba cronometrada del tutorial (bot) | 24,3 s (plata) | 25,1 s (plata) |

## Cómo volver atrás cada cosa

| Qué | Dónde | Valor anterior |
|---|---|---|
| Altura del salto | `jump_velocity` (`player_controller.gd`) | 7.75 (2,06 m) |
| Caída del salto | `jump_fall_gravity_scale` | 1.5 |
| Lanzamiento instantáneo | `coin_jump_launch_speed` | 0 (sin lanzamiento) |
| Velocidad horizontal fija | `coin_jump_horizontal_speed` | no había: se usaba el impulso real |
| Aterrizaje sin patinar | `landing_carry_speed` | 999 (patina) |
| Gravedad completa al subir sin metal | Opciones → «Vuelo sin flotar» (desactivarla vuelve a ×0,60 todo el vuelo) | solo al caer |
| Moneda física | no hay interruptor: `coin.gd` conserva `begin_steel_special_drop`, pero Espacio×2 usa `begin_steel_special_shot` | 18 m/s de lanzamiento |

## Pruebas

- **`tests/gravity_numbers_playtest.tscn`:** 11 casos (antes 6).
  - GN7: la moneda es un disparo; el salto con moneda lanza al instante.
  - GN8: la velocidad horizontal es fija andando o corriendo.
  - GN9: aterrizar a 25 m/s te para en menos de 1,5 m.
  - GN10: la frenada con moneda actúa al instante.
  - GN11: las monedas desaparecen y necesitan suelo a su alcance.
- **Ajustadas:**
  - `pass25_feedback_playtest`: P25_01 (salto de 1,6–1,95 m); P25_15 (moneda en el suelo bajo ti al instante, en vez de «lanzada rápida»).
  - GN1: salto del tamaño del cuerpo.
- **Vista previa del arco:** `trajectory_model.gd` pasa a gravedad completa tras el empuje y su gracia, igual que el jugador.
- **Tutorial:** los textos dicen «dispara una moneda al suelo» en vez de «suelta una moneda».

## Lo que no se ha comprobado

- **Nadie lo ha jugado.** Los valores (12 m/s, 7 m/s, 5,5 m/s, 1,80 m, ×2) son un primer ajuste.
- **Saltos con moneda desde muy alto:** a más de 35 m del suelo no sale moneda. Antes la moneda caía y el empuje
  llegaba cuando entrabas en alcance; ahora hay que volver a pulsar Espacio×2 más abajo.
- **Inclinar con WASD en el aire:** se conserva para las monedas en pleno vuelo (frenar, corregir). El salto con
  moneda desde el suelo ya no se inclina: su dirección la da la velocidad horizontal fija.
