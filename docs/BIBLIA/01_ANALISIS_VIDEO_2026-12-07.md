# Análisis del vídeo de juego (VID-20261207-WA0072, 95,6 s)

Build grabada: el tutorial de la rama `claude/pass22-movimiento-rendimiento`
(lecciones MOVERSE → ACERO → HIERRO → ENCADENAR → SALTO CON MONEDA → CAER SIN
ROMPERTE → VISIÓN → PRUEBA FINAL). El jugador lleva la figura de reserva con capa
de borlas, no el GLB. Resolución del vídeo 640×360 a 60 fps.
Método: fotogramas a 1 fps de todo el vídeo, y a 2–3 fps en 0:09–0:16 y 0:25–0:35.

## Cronología

| Tiempo | Qué pasa | Observación |
|---|---|---|
| 0:00–0:08 | Lección MOVERSE. Bloques grises, bruma uniforme, columna naranja como objetivo | Mundo sin referencias de escala; el objetivo es un rayo naranja de 20 m |
| 0:09–0:10 | Sobre un lingote, Q (ACERO) | El tutorial dice «empuja el metal. Te lleva adonde miras» |
| 0:10–0:14 | Sube empujando el lingote | La cámara apunta al cielo; la capa ocupa ~1/3 de la pantalla; **~4 s** de imagen casi fija sin decisiones |
| 0:15–0:20 | Aterriza en un tejado, HIERRO a una placa | Vista cenital; el destino no se ve hasta llegar |
| 0:21–0:23 | Lección «ligero y pesado»: empujar lingote | Texto central + texto superior + subtítulo de Kelsier a la vez |
| 0:24–0:46 | ENCADENAR farolas manteniendo Q | Rayos blancos gruesos cruzan la pantalla; el texto pide «mira un poco hacia arriba y mantén Q»; **pantalla negra** en 0:28, 0:34–0:35 y 0:40–0:41 |
| 0:47–0:53 | SALTO CON MONEDA (Espacio, Espacio mantenido) | Cono naranja que llena el cuadro al empujar la moneda |
| 0:54–1:01 | CAER SIN ROMPERTE: frenar con moneda | 1:00: el cono naranja tapa todo el cuadro |
| 1:02–1:12 | VISIÓN (V) para encontrar metal en la muralla | Líneas azules finas, poco contraste con la bruma |
| 1:13–1:22 | PRUEBA FINAL con cronómetro | Cadena de Acero hacia lo alto de la muralla; negro en 1:16 |
| **1:23–1:32** | Caída desde la muralla | **~9–10 s cayendo**, cámara cenital, solo bruma gris y el personaje en el centro. Ninguna acción |
| 1:33 | Aterriza: «REFLEJO DE PELTRE −28 peltre», tiempo 0:15,5 ORO | Coste sorpresa al tocar suelo |
| 1:34–1:35 | Menú de opciones | — |

Tiempo con el personaje en el aire sin decisión posible (estimado a ojo): ≈ 15 s
de 80 s de juego (**~19 %**). Pantalla negra o ilegible: ≈ 4 s (**~5 %**).

## Problemas detectados (V-xx)

### Control y Alomancia
- **V01 — Hay que mirar arriba para subir.** El texto lo dice literalmente («te lleva adonde miras», «mira un poco hacia arriba y mantén Q»). Contradice el canon: el empuje va en la línea metal→alomántico; para subir se empuja algo que está **debajo**. La cámara se convierte en volante y deja de servir para ver. → P01, S-AC-01.
- **V02 — Aire muerto.** 0:10–0:14 y 1:23–1:32: subir o caer es un estado pasivo. No hay verbo aéreo (picado, freno, cambio de ancla, golpe). → P02, S-AC-06.
- **V03 — No se distingue empujar ligero vs pesado** hasta que ocurre. Falta la previsualización de «quién se mueve». → S-AC-03.
- **V04 — Mantener Q para encadenar** sin saber cuál será la siguiente farola: la elección la hace el sistema y el jugador no la ve venir. → P04, S-AC-02.
- **V05 — Moneda con doble toque de Espacio:** entrada oculta, choca con el salto y suelta monedas de más en el aire. → S-AC-05.

### Cámara
- **V06 — Cámara mirando al cielo mientras se sube:** no se ve ni el punto de partida ni el destino. → S-CAM-03.
- **V07 — Personaje tapando la pantalla** (capa a 1/3 del cuadro en 0:11–0:13). Cámara demasiado cerca y baja. → S-CAM-02.
- **V08 — Pantallas negras** (0:28, 0:34–0:35, 0:40–0:41, 1:16): la cámara entra en geometría o en bruma densa. Inaceptable. → S-CAM-05, Q-A03.
- **V09 — Sin sensación de velocidad:** sin cambio de FOV ni de distancia apreciables; la bruma uniforme no tiene parallax. → S-CAM-04.
- **V10 — Caída cenital ilegible:** no se sabe dónde se va a aterrizar. → S-CAM-06 (marcador de aterrizaje).

### Lectura y presentación
- **V11 — Exceso de texto simultáneo:** banda superior de 2–3 líneas, mensaje central, subtítulo de Kelsier y HUD diminuto en las esquinas. → S-UI-01.
- **V12 — Marcadores desproporcionados:** columnas naranjas de decenas de metros y conos que llenan el cuadro (1:00). → S-UI-03.
- **V13 — Rayos de Acero/Hierro como focos blancos gruesos** que cruzan la pantalla. En el canon son líneas azules finas. → S-UI-02.
- **V14 — Mundo sin lectura de altura:** bloques grises lisos, bruma de densidad homogénea, sin horizonte ni hitos; no se sabe a qué altura se está. → P06.
- **V15 — Cuerpo rígido:** brazos abiertos en T al volar; no hay pose de empujar o tirar, ni de caída o frenado. → P07.
- **V16 — Coste sorpresa al aterrizar** («−28 peltre»): castiga sin haber ofrecido una decisión. → P08, S-PE-03.

## Lo que sí funciona (conservar como idea)
- Lecciones cortas con un objetivo claro y cronómetro con medalla en la prueba final.
- Frases de Kelsier como voz del tutorial (diegético).
- Las líneas azules de la VISIÓN, finas, son lo más cercano al canon del vídeo.
- El agarre automático a bordes («te agarras a cualquier borde») elimina frustración.
