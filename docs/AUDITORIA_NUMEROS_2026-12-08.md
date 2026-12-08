# Números de Acero, Hierro, Peltre y Estaño — 2026-12-08

> **Actualización:** las propuestas de este documento (caída del salto ×1,5, salto con moneda lineal, Estaño quemando
> ×0,35, caída rápida en vuelo de serie) están hechas y medidas en `docs/INVESTIGACION_GRAVEDAD_2026-12-08.md`.
> Las cifras de abajo son las de antes.

Responde a tres preguntas: ¿están bien hechos?, ¿son divertidos?, ¿tienen buenos números comparados con
juegos de éxito? Complementa `docs/AUDITORIA_2026-12-08.md`.

## Cómo se ha medido

- **Herramienta:** sonda `tests/feel_metrics_probe.tscn` (Godot 4.7.2, headless, física a 60 Hz). Usa
  entradas reales (`Input.action_press`) sobre el jugador real de `scenes/main.tscn`, en el suelo plano de pruebas.
- **Reproducir:** `godot --headless --path . res://tests/feel_metrics_probe.tscn`. Imprime líneas `FEEL | …`.
- **Peltre y Estaño:** sus cifras salen de las constantes del código (`pewter_controller.gd`,
  `tin_controller.gd`, `metal_reserves.gd`, `flask_controller.gd`), comprobadas con las pruebas que ya existen.

## Lo que no se puede afirmar

- **«Divertido» no se mide con una sonda.** Lo que sí se mide son las señales que la literatura de *game feel* asocia a
  un control que se siente bien: latencia, asimetría del salto, resolución del control, tiempo en el aire.
- **No hay cifras públicas fiables de los juegos de éxito para compararlas 1:1.** Por ejemplo, la velocidad de
  balanceo de Marvel's Spider-Man (PS4) aparece en la red como 15–20 mph en una fuente y como ~64 mph en otra,
  sin método en ninguna ([Expert Beacon](https://expertbeacon.com/how-fast-is-spiderman-ps4/),
  [The Escapist](https://www.escapistmagazine.com/?p=165275)). Por eso la comparación se hace con referencias
  verificables:
  - plantillas de motor publicadas;
  - artículos de los propios estudios;
  - el libro *Game Feel* (Swink);
  - medidas humanas.

## Referencias usadas

| Referencia | Dato | Fuente |
|---|---|---|
| Unity Starter Assets, tercera persona | andar 2,0 m/s, correr 5,335 m/s, salto 1,2 m | copia del script en [GitHub Gist](https://gist.github.com/bzgeb/715653b15b143a243a7992c5f4d6c5b1) |
| Psychonauts 2 (Double Fine), salto de Raz | gravedad ×1,5 al caer | [Double Fine](https://www.doublefine.com/news/devin-article-raz-jump) |
| Super Mario Bros. | la gravedad se triplica en la cima del salto | Swink, *Game Feel*, citado en [este resumen](https://traversingvirtual.blogspot.com/2024/07/designing-platformer-player-controls.html) |
| *Game Feel* (Swink) | por debajo de unos 100 ms la respuesta se percibe instantánea | Swink, *Game Feel* (2008) |
| Persona | andar 1,4 m/s; correr 7–8 m/s; récord de Bolt, pico 12,4 m/s; salto vertical ~0,5 m | medidas humanas comunes |

## 1. Acero y Hierro

### Medido

| Medida | Valor |
|---|---|
| Latencia de Acero (pulsar → moverse) | 1 fotograma de física (17 ms) |
| Latencia de Hierro | 2 fotogramas (33 ms) |
| Empuje en el aire contra un ancla a 2 m detrás | 4,7 m/s a 0,1 s · 11,7 a 0,25 s · 22,6 a 0,5 s · 31,9 a 1 s · máximo 32 (tope 34) |
| Aceleración del empuje en el primer medio segundo | ≈ 45 m/s² (4,6 g) |
| Empujar abajo sobre un ancla en los pies | 10 m de subida en 0,78 s; 54 m si se mantiene 2,5 s |
| Salto con moneda, toque | 2,7 m (el salto normal da 2,06 m) |
| Salto con moneda, mantenido 0,3 s | 11,6 m · cima a 1,8 s · 3,4 s en el aire |
| Salto con moneda, mantenido 0,7 s | 41 m · cima a 3,4 s · 6,5 s en el aire |
| Hierro a una farola a 25 m (cabeza a 6 m de alto) | 1,65 s; sube encima (llegada de Pass 22) |
| Hierro a un metal de pared a 25 m (8 m de alto) | 1,85 s; llega a 7,9 m/s |
| Hierro a un ancla suelta en el aire a 31,6 m | pasa a 7,7 m a 32 m/s, se aleja a 17,6 m y vuelve: péndulo; 3,6 s |

### ¿Está bien hecho?

Sí. Es lo más sólido del juego:

- **Latencia:** 17–33 ms, muy por debajo de los ~100 ms de Swink.
- **Física:** la regla de masas (se mueve el más ligero) se cumple.
- **Hierro llega en casos reales:** a la farola en 1,65 s y a la pared en 1,85 s.
- **El «yoyó»** solo aparece con un ancla flotando en el vacío, y es el péndulo que pide la biblia (S-HI-01).

### ¿Tiene buenos números?

**Bien:**
- La latencia.
- La aceleración: 0 a 22 m/s en medio segundo se siente como un disparo, que es lo que describe el libro.
- La coherencia: la misma fuerza da el mismo resultado en todos los casos.

**A vigilar:**
1. **Resolución del salto con moneda.** Entre mantener 0,3 s y 0,7 s hay 30 m de diferencia (de 11,6 a 41 m).
   Unas décimas de segundo más de pulsación te llevan de un tejado a 14 pisos de altura. Es difícil de dosificar a mano.
2. **Tiempo en el aire.** Un salto con moneda de 0,7 s da 6,5 s de vuelo, 3,1 de ellos cayendo a 9 m/s² (×0,60).
   El beta tester pidió «menos flotación», y es la decisión pendiente n.º 8 de `PROJECT_STATE.md`.
3. **Velocidad frente a la escala de la ciudad.** A 32 m/s una calle de 15 m se cruza en medio segundo. Para volar
   en línea recta es emocionante; para elegir el siguiente metal deja poco margen.

**Hecho ahora:**
- **Opción «Caída rápida en vuelo»** (Opciones → Juego, desactivada de serie): al caer sin metal actuando, la gravedad
  vuelve a ser la completa. Así se puede comparar jugando sin perder el vuelo actual. Medido con el salto con moneda
  de 0,7 s: 5,85 s en el aire en vez de 6,48 (la bajada pasa de 3,1 a 2,45 s); la altura no cambia (42 m).
- **Más gravedad al caer en el salto normal** (×1,5, como Psychonauts 2): propuesto, no hecho. Cambiaría las alturas
  que el tutorial y las pruebas tienen calibradas.

**Propuesto, no hecho:**
- Curva más lineal para el salto con moneda: limitar la velocidad de subida por pulsación.

## 2. Peltre

### Cifras (código)

| Medida | Valor |
|---|---|
| Correr | 7,4 m/s → 11,1 m/s quemando (medido) → 14,1 m/s avivando (×1,9) |
| Salto | 2,06 m → 4,25 m quemando (medido) → ~6,3 m avivando (×1,75) |
| Daño recibido | ×0,70 quemando · ×0,50 avivando |
| Aterrizaje sin daño | 19 m/s sin Peltre · 40 quemando · 60 avivando. Una caída de 10 m (17 m/s) no hace daño ni sin Peltre |
| Curación | 12 PV/s (22 avivando), a 0,35 de peltre por PV: curarse entero cuesta 35 |
| Reserva | 100: 100 s quemando, 16,7 s avivando. Un frasco da 45; caben 3 frascos (máx. 6) |
| Arrastre de peltre | más de 4 s avivando seguidos → arrastre (1,6 s por segundo de esfuerzo, máx. 45 s); a 25 de esfuerzo, colapso de 35 PV |

### ¿Está bien hecho?

**Lo que existe, sí:**
- El arrastre de peltre y la fatiga visible son canon y están bien resueltos.
- 14,1 m/s avivando supera al mejor velocista humano (12,4 m/s), que es justo la idea del libro.

**El problema es lo que falta:** la mitad del Peltre es fuerza para pelear (`strength_multiplier` ×2,2 / ×3,4) y no
tiene contra qué usarse. El jugador no tiene ataques. Hoy el Peltre es correr, saltar y aguantar caídas.

### ¿Tiene buenos números?

- **Velocidad y salto:** sí. Escalan de forma legible: ×1,3–1,5 quemando y ×1,75–1,9 avivando.
- **El tiempo del arrastre está muy comprimido** (4 s de avivar ya fatigan; en el libro son horas). Es razonable
  en un juego, pero conviene que se vea venir; la barra de fatiga ya lo cubre.
- **El Peltre se nota poco en las caídas normales:** sin él ya se aguanta una caída de 10 m.

## 3. Estaño

### Cifras (código)

| Medida | Valor |
|---|---|
| Reserva | 100: 250 s quemando (0,4/s), 42 s avivando (2,4/s). Un frasco da 45 = 112 s quemando |
| Bruma | ×0,07 quemando y avivando (desaparece el 93 %) |
| Contornos de personas | 75 m quemando · 110 m avivando |
| Oído | ×1,6 · ×2,4 |
| Aturdimiento | luz 1,6 s; ruido 1,0 s (quemando) o 1,8 s (avivando); 3 s de inmunidad después |

### ¿Está bien hecho?

**Técnicamente, sí:**
- la bruma se aclara;
- los contornos se ven;
- la luz y el ruido aturden (S-ES-03, canon).

### ¿Tiene buenos números?

**Aquí hay una tensión con lo que has pedido.** Quieres bruma canónica, que desde el aire no se vea la ciudad.

- **El Estaño la quita casi entera** (×0,07) **y es barato:** 250 s por reserva, y con 3 frascos más de 10 minutos.
- **El jugador lo llevará siempre encendido.** Es el problema que la propia biblia cita del modo detective de
  Batman (R17): si un sentido sin coste real es mejor siempre, se usa siempre, y la bruma deja de existir.
- **Avivar no aclara más que quemar** (×0,07 los dos). Solo da alcance y más riesgo.

**Propuesto, no hecho** (lo pidió el beta tester en Pass 25, así que lo decides tú):
- Quemar = bruma ×0,35 (se ve más lejos, pero sigue habiendo bruma).
- Avivar = ×0,07 (despejada) con gasto y riesgo de aturdimiento altos.

Así la bruma canónica sigue presente casi siempre, y despejarla es una decisión con coste.

## Resumen

| Poder | ¿Bien hecho? | ¿Buenos números? | Problema principal |
|---|---|---|---|
| Acero / Hierro | Sí | Sí en latencia y fuerza | Salto con moneda difícil de dosificar; mucho tiempo en el aire |
| Peltre | Sí, lo que existe | Sí | Sin ataques, la mitad del poder no tiene uso |
| Estaño | Sí | No frente a la bruma canónica | Barato y casi total: anula la bruma |
