# Investigación: salto de un solo Space y rehacer el movimiento "feel antes que realismo"

Fecha: 2026-12-08. Solo investigación: este documento no cambia código del juego.
Pregunta del director:

1. "A lo que me refería con la altura del salto era al salto simple de un solo Space."
2. "¿Qué crees de rehacer todo el sistema de movimiento sacrificando realismo en pos de sentirse bien?"

## 1. El salto de un solo Space, medido en el juego real

Medición en `scenes/luthadel.tscn` (la escena con la que arranca el juego), con las acciones de
entrada reales (`Input.action_press("jump")`), sin peltre, a 1280×720. Para repetirla:
`godot --headless --path . -s res://tests/single_jump_camera_probe.gd`.

| Pulsación de Space | Sube | Hasta el ápice | En el aire | La cámara sube | El personaje se mueve en pantalla |
|---|---|---|---|---|---|
| Toque de 0,10 s, parado | 1,80 m | 0,50 s | 0,87 s | 1,80 m | 0,0 % de la altura de pantalla |
| Mantenido 0,15 s | 1,80 m | 0,50 s | 0,87 s | 1,88 m | 0,2 % |
| Mantenido 0,20 s | 1,80 m | 0,50 s | 0,87 s | 1,87 m | 0,2 % |
| Mantenido 0,25 s | 7,06 m | 1,13 s | 2,13 s | 7,38 m | 1,0 % |
| Mantenido 0,30 s | 8,25 m | 1,22 s | 2,30 s | 8,43 m | 0,5 % |
| Toque de 0,10 s, corriendo | 1,80 m | 0,50 s | 0,87 s | 1,80 m | -0,6 % |

La figura ocupa alrededor del 33 % de la altura de la pantalla.

Lo que muestran los números:

- **El salto de un solo Space es el que se cambió.** Medía 2,06 m antes del cambio "menos flotación"
  y ahora mide 1,80 m. Es `MistbornPlayerController._perform_normal_jump()`, y tanto el modo
  biblia como el clásico lo usan. No hay corte de salto al soltar la tecla y ninguna escena
  cambia `jump_velocity`.
- **En pantalla, el salto no se ve.** `CameraRig` es hijo de `Player` y su altura relativa es fija
  (`camera_rig.gd`, `position.y = _follow_y`). Al subir, el encuadre vertical incluso añade unos
  centímetros. La cámara sube exactamente lo mismo que el cuerpo, así que la figura queda quieta
  en pantalla (0 %) y solo baja el suelo. Un salto de 1,80 m con una figura de 1,86 m debería
  mover la figura casi un tercio de la pantalla, y se ve como nada. Es la causa más probable de
  que el salto se sienta bajo: el problema es de percepción, no de metros.
- **"Un solo Space" tiene dos resultados.** Si el Space se mantiene 0,25 s o más con metal
  anclado debajo, el salto pasa a ser "Empujar abajo" (`push_below_hold_delay` = 0,20 s, contado
  desde que el cuerpo deja el suelo) y sube de 7 a 12 m. Es el diseño de la biblia (S-AC-04),
  pero quien venga de juegos donde mantener el botón da un salto algo más alto recibe un salto
  siete veces más alto, y la cámara tampoco lo muestra.

### Qué haría con el salto (barato, sin tocar la física)

- **Zona muerta vertical de la cámara en saltos normales.** Mientras dura un salto de Space sin
  metal, la cámara no sigue la Y del cuerpo dentro de una banda de unos 2 m sobre el punto de
  despegue. Solo vuelve a seguirla al aterrizar a otra altura o al entrar en vuelo alomántico,
  donde sí hace falta seguir de cerca. Así la figura subiría alrededor de un tercio de la
  pantalla. Es la técnica de "platform snapping" que se usa en las cámaras de plataformas: una
  ventana vertical de la altura de un salto normal evita que la cámara se mueva en cada salto
  ([Itay Keren, "Scroll Back"](https://www.gamedeveloper.com/design/scroll-back-the-theory-and-practice-of-cameras-in-side-scrollers)).
  Afecta a `camera_rig.gd`, más un aviso de "salto normal activo" desde `player_controller.gd`.
- **Subir `push_below_hold_delay`** a unos 0,30–0,35 s, o exigir que el cuerpo haya pasado el
  ápice, para que un toque largo no se convierta en Empujar abajo. Hay que decidirlo con la
  biblia en la mano.
- **Definir el salto por altura y tiempo al ápice**, no por velocidad y gravedad. Hoy ya cumple
  1,80 m y 0,50 s; se trata de exponer esos dos valores como parámetros. Es el enfoque de
  "Building a Better Jump" (Kyle Pittman, GDC 2016) ([listado en GDC Vault](https://gdcvault.com/play/1023148/contactUs)).

## 2. ¿Rehacer todo el movimiento priorizando el feel?

**Opinión: sí a la dirección, no a reescribir desde cero.** Conviene reconstruir el *núcleo de
movimiento por metal* (cómo Acero y Hierro mueven el cuerpo) sobre curvas de velocidad diseñadas
a mano, y conservar todo lo demás.

### Dónde está hoy el "realismo"

El movimiento a pie ya es de juego: hay coyote time (0,16 s), buffer de salto (0,16 s), freno al
aterrizar y gravedad de caída aparte. El realismo que queda está concentrado en el modelo de
fuerzas de Acero y Hierro:

| Pieza | Archivo | Qué hace de "realista" |
|---|---|---|
| Fuerza → aceleración | `allomantic_force_model.gd` (`player_acceleration` = 1450 N × alcance × 2,6 / 75 kg) | Empujar es una fuerza que se integra: la velocidad crece mientras mantienes, y depende de la distancia |
| Caída con la distancia | `range_factor` | De 50 m/s² junto al metal a 21 m/s² a 35 m |
| Arrastre del aire | `air_drag_coefficient` 0,003, cuadrático | Velocidad terminal "natural" |
| Gravedad de vuelo | `flight_gravity_scale`, `gravity_blend_rate` | La gravedad cambia de forma gradual al entrar y salir del vuelo |
| Momentum en el aire | gracias de cadena de Acero (0,55 s) y de suelta de Hierro (0,5 s) | Conservar el vector que traes |

Con la fórmula de arriba (sin arrastre), un empujón vertical tarda en llegar a 15 m/s de subida:

| Distancia al metal | Aceleración bruta | Neta contra la gravedad | Tiempo hasta 15 m/s |
|---|---|---|---|
| 0 m | 50,3 m/s² | 35,3 m/s² | 0,42 s |
| 10 m | 40,2 m/s² | 25,2 m/s² | 0,60 s |
| 20 m | 32,2 m/s² | 17,2 m/s² | 0,87 s |
| 35 m | 21,1 m/s² | 6,1 m/s² | 2,46 s |

Esa espera es la "lentitud al ascender" de la que habló el director. El salto con moneda desde el
suelo ya se la salta con el impulso instantáneo de 12 m/s; Q, E y Empujar abajo todavía no.

### La señal más clara: los parches

Para que el modelo de fuerzas se sintiera bien se fueron añadiendo compensaciones: gracias de
cadena, gracia de suelta de Hierro, asistencia al soltar el foco, mezcla de gravedad, tope suave
de velocidad entre 26 y 34 m/s, banda de histéresis de 35 a 42 m, arrastre, límite de velocidad al
aterrizar, impulso instantáneo del salto con moneda y "vuelo sin flotar". Hoy hay 188 valores
exportados solo entre `player_controller.gd` (69), `steel_controller.gd` (42),
`iron_controller.gd` (14) y `camera_rig.gd` (63). Cada parche corrige un síntoma del modelo de
fuerzas, y entre ellos se pisan: el arco del vuelo depende de cinco de ellos a la vez.

### Por qué no desde cero

- **La mayor parte del código no es física**: entrada, escalada de cornisas, agarre a pared,
  apuntado, Visión, previsualización, tutorial, guardias, HUD y 19 suites de regresión. Eso
  acumula 25 pases de ajuste; reescribirlo tiraría trabajo que ya funciona sin arreglar el feel.
- **El problema del salto es de cámara**, y una reescritura de la física no lo arreglaría.
- **La fantasía de Mistborn necesita reglas, no simulación**: empujar aleja del metal, tirar
  acerca, y el más ligero de los dos se mueve. Esa regla ya es binaria (sin reparto
  proporcional de masas) y se puede conservar tal cual.

Los juegos de referencia hicieron lo mismo. Insomniac empezó con un balanceo físico en
*Spider-Man* (2018), lo abandonó porque el jugador chocaba constantemente con los edificios, y
dijo que una simulación perfecta de una persona colgada de una cuerda no se siente como un
superhéroe ([Game Informer](https://www.gameinformer.com/b/features/archive/2018/04/06/how-web-swinging-works-in-spider-man.aspx),
[PlayStation Blog](https://blog.playstation.com/2018/09/06/insomniac-interview-the-tech-behind-marvels-spider-man)).
Jamie Fristrom contó lo mismo de *Spider-Man 2* (2004): partieron del realismo y lo dejaron,
porque la gente quería ser Spider-Man, no realismo
([GDC 2019, Classic Game Postmortem](https://gdcvault.com/play/1025725/Classic-Game-Design-Postmortem-Swinging)).
*Celeste* no simula nada y ayuda en silencio con coyote time, buffer y corrección de esquinas
([Maddy Thorson, "Celeste & Forgiveness"](https://maddymakesgames.com/articles/celeste_and_forgiveness/)).

### Cómo lo haría

Hay que ir por fases y comparar en cada una. El modelo nuevo convive con el actual detrás de un
ajuste (`movement_model = clásico | arcade`), para que el director juegue ambos antes de borrar
nada.

1. **Fase 0, cámara**: la zona muerta vertical del salto. Es barata, no toca la física y es donde
   más se nota.
2. **Fase 1, Acero y Hierro por velocidad objetivo.** Al empujar o tirar, la velocidad en el eje
   del metal se acerca a una velocidad objetivo en un tiempo fijo, diseñado a mano (por ejemplo,
   unos 0,15 s). La distancia cambia la velocidad objetivo, no el tiempo de respuesta. El jugador
   siempre siente la misma respuesta inmediata y la distancia decide cuánto llega. Con esto
   sobrarían el arrastre, las gracias, la mezcla de gravedad, el tope suave y la histéresis.
3. **Fase 2, aire.** Control aéreo diseñado a mano (cuánto puedes girar en el aire) y una gravedad
   por fase (subida, ápice, caída) definida por alturas y tiempos, no por escalas.
4. **Fase 3, un solo modelo compartido.** `trajectory_model.gd` y la previsualización usan
   exactamente las mismas curvas. Los tests se reescriben sobre objetivos de feel (altura, tiempo
   al ápice, tiempo hasta la velocidad, distancia de frenado) en lugar de los números del modelo
   de fuerzas.

Para cada fase, antes de programar, hay que fijar sus números objetivo. Por ejemplo: "Q a 10 m te
pone a 18 m/s en 0,15 s" o "el arco de E llega a 12 m en 0,8 s". Después hay que medirlos, y el
director los juega en una partida real.

**Lo que toca**: alrededor de 3600 líneas en seis archivos (`player_controller.gd`,
`steel_controller.gd`, `iron_controller.gd`, `allomantic_force_model.gd`, `trajectory_model.gd`
con la previsualización, y `camera_rig.gd`), más las suites de regresión con expectativas
numéricas: casi todas las de Acero, Hierro y vuelo.

**Riesgos**:

- La previsualización deja de coincidir si no se migra a la vez que el modelo.
- Las cadenas de Acero y Hierro, que hoy dependen de las gracias, hay que rediseñarlas a
  propósito y no esperar que salgan solas.
- La sensación de "peso" que da la inercia se pierde si las curvas son demasiado rígidas.
- El tutorial cronometrado y sus medallas hay que recalibrarlos.

## Fuentes

- Itay Keren, "Scroll Back: The Theory and Practice of Cameras in Side-Scrollers": https://www.gamedeveloper.com/design/scroll-back-the-theory-and-practice-of-cameras-in-side-scrollers
- Kyle Pittman, "Math for Game Programmers: Building a Better Jump", GDC 2016 (listado del Vault): https://gdcvault.com/play/1023148/contactUs
- Game Informer, "How Web Swinging Works In Spider-Man": https://www.gameinformer.com/b/features/archive/2018/04/06/how-web-swinging-works-in-spider-man.aspx
- PlayStation Blog, entrevista a Insomniac: https://blog.playstation.com/2018/09/06/insomniac-interview-the-tech-behind-marvels-spider-man
- Jamie Fristrom, "Classic Game Design Postmortem: Swinging", GDC 2019: https://gdcvault.com/play/1025725/Classic-Game-Design-Postmortem-Swinging
- Maddy Thorson, "Celeste & Forgiveness": https://maddymakesgames.com/articles/celeste_and_forgiveness/
