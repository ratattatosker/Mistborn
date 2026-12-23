# Pilares (P01–P12)

Cada pilar tiene: regla, por qué, cómo se mide, y referencias (R-xx) de donde sale.

## P01 — El metal decide la dirección; el jugador decide el metal
**Regla.** La fuerza de Acero/Hierro va siempre en la línea entre el centro del
alomántico y el metal (canon). La cámara **elige el objetivo**, nunca la dirección.
Para subir, se empuja algo que está debajo; para avanzar, algo que queda detrás.
**Por qué.** V01: mirar arriba para subir rompe el canon y quita la cámara al jugador.
**Medida.** Ninguna acción vertical exige inclinar la cámara más de 15° sobre el horizonte.
**Ref.** R13 (fan game 2D: tercera ley de Newton), R04 (gravedad elegida con cámara: lo que *no* queremos para Acero).
**Ampliación (Acero, 2026-12-09).** En la travesía (Q, botón lateral 1) el objetivo de Acero lo elige la
intención (rumbo WASD relativo a la cámara, elevación fija), porque el metal que te lleva adelante suele
estar detrás o debajo; la cámara solo corrige cuando la retícula está sobre un metal (Q · ESTE) o con el
Foco. En la acción (clic izq.) manda la retícula. La dirección de la fuerza es siempre la línea centro–metal.

## P02 — Siempre hay algo que hacer en el aire
**Regla.** Nunca más de **1,5 s** de aire sin al menos una decisión útil disponible
(cambiar ancla, soltar moneda, picado, freno, golpe, agarre).
**Por qué.** V02: 19 % del vídeo es aire pasivo.
**Medida.** En la grabación de la build, ningún tramo aéreo > 1,5 s sin opción visible en pantalla.
**Ref.** R03 (Batman: picado convierte altura en velocidad), R02 (Just Cause: encadenar para no tocar suelo), R07 (Control: levitar limitado + dash aéreo).

## P03 — El impulso no se pierde por culpa del sistema
**Regla.** Encadenar acciones conserva la velocidad. Solo la pierdes por chocar, por
decidir frenar o por quedarte sin metal.
**A pie (director, 2026-12-23): fluido.** Con Mayús se pasa por encima de todo lo que mida 2,2 m o menos y se salta
de los bordes, sin bajar de la velocidad de carrera; andando, un peto te para y te cubre. La media vuelta corriendo dura
menos de medio segundo. Al aterrizar con una dirección pulsada ruedas, conservas la velocidad y el golpe duele un
quinto menos; sin dirección te paras donde caes.
**Ref.** R01 (Spider-Man: «no queríamos parar el impulso del jugador»), R05 (Far Reach conserva el impulso), R08 (Titanfall 2).

## P04 — Asistencia invisible, intención visible
**Regla.** El sistema puntúa objetivos (dirección de cámara + dirección de movimiento +
distancia + masa) y **muestra el elegido antes de usarlo**. Asistencia que el jugador
no nota = éxito; elección que le sorprende = fallo.
**Ref.** R01, R10 (Sekiro: estados gris/verde/tachado del punto de enganche), R06 (AoT: fijar objetivo y recoger cable solo).
**Ampliación (2026-12-09).** (1) Mejor ningún objetivo que uno malo: si ningún metal pasa el umbral, Acero no
hace nada y el HUD dice «SIN METAL» (R01). (2) Se enseña el resultado, no solo el metal: anillo de destino
del empuje previsto antes de pulsar. (3) Cada entrada tiene su lista de objetivos y nunca la cruza
(S-AC-09). La fórmula vigente está en S-AC-02.

## P05 — La cámara vende velocidad y enseña el destino
**Regla.** La cámara encuadra hacia donde vas (trayectoria), no hacia donde apuntas el
empuje. Distancia y FOV crecen con la velocidad. Nunca negro, nunca dentro de muros.
**Desde el 2026-12-23:** 60° en reposo y 76° a 34 m/s. Cada rebote abre 8° más un instante y deja la cámara hasta 0,9 m
atrás. Tras 1 s sin tocar el ratón gira hacia tu rumbo, a 40° por segundo como mucho. Todo se escala con «Efectos de velocidad».
**Ref.** R01 (cámara diseñada para aumentar velocidad y poder), R18 (ingredientes de cámara dinámica), R04 (crítica: cámara que no sigue).

## P06 — El mundo se lee en medio segundo
**Regla.** Desde cualquier punto alto se distinguen: suelo, altura relativa, metales
útiles y destino. La bruma tiene capas (densa abajo, rala arriba) y deja ver siluetas
de hitos (Kredik Shaw, murallas, torres de nobles).
**Decisión del director (2026-12-08): bruma canónica.** Que la bruma tape la ciudad desde el aire es
correcto: lo anterior de las capas queda subordinado a eso. La lectura del mundo la dan el Estaño, las
líneas azules y la luz de los faroles, no una bruma rala en altura.
**Sustituida (director, 2026-12-22): mar de bruma.** Densa en las calles y clara por encima de los
tejados bajos: los tejados asoman como islas y la Fortaleza se ve desde lejos.
**Ref.** dirección de arte de Luthadel del proyecto; R03 (ciudad vertical construida para el movimiento).

## P07 — El cuerpo cuenta la física
**Regla.** Cada estado de fuerza tiene pose: empujar hacia abajo (brazos/ piernas hacia
la moneda), tirar (brazo extendido al ancla), caída libre, frenado, aterrizaje con
Peltre (rodilla al suelo, polvo). En vuelo (2026-12-23): salida estirada, zancada en lo alto, picado de cabeza, pies por
delante al llegar y voltereta en el golpe justo; el cuerpo entero se inclina con la trayectoria y se echa a las curvas. La capa de bruma volvió el 2026-12-22 (S-ART-06): ondea con la velocidad.
**Ref.** R01 (la animación es parte del tacto), R22 (Prototype/Hulk: el cuerpo comunica poder).

## P08 — Los recursos piden decisiones, no cobran impuestos
**Regla.** Gastar metal es una elección anunciada (verás la reserva bajar mientras
mantienes). Nada descuenta recursos «por sorpresa» después de una acción.
**Por qué.** V16.
**Ref.** R06 (AoT: gas y hojas como recurso visible), R20 (Death Stranding: el desgaste se ve y se gestiona).
**Monedas (2026-12-09).** Se empieza con 100. Cada moneda lanzada o soltada con Espacio×2 se descuenta en el
momento, con el contador visible («−1»). Ninguna vuelve sola a la bolsa: se recupera al pisarla, al tocarla
o al tirar de ella con Hierro. Recuperarla no es una mecánica de sigilo.

## P09 — Cada metal: un verbo, un riesgo, un contrapoder
**Regla.** Todo metal tiene uso, coste/riesgo canónico y una forma de contrarrestarlo.
Estaño: sentidos ↔ deslumbrado por luz/ruido. Peltre: fuerza ↔ arrastre de peltre (anulado por
`docs/INVESTIGACION/00_DECISIONES.md`: no hay arrastre; lo corrige el informe de Peltre).
Zinc/Latón: emociones ↔ lo detecta un buscador (bronce), lo tapa el cobre.
**Ref.** R24 (Splinter Cell: visión nocturna cegada por la luz), R17 (Batman: el modo detective sin coste se usa todo el rato).
Acero: moverse y herir con monedas ↔ las monedas hacen ruido y se quedan en el mundo (canon, HoA); contrapoder:
corazas que pesan más que tú, cascos y escudos, Matanieblas sin metal, Inquisidores que paran monedas.

## P10 — Enseñar haciendo, una cosa cada vez
**Regla.** Máximo una instrucción en pantalla, ≤ 8 palabras, con la tecla dibujada.
La voz (Kelsier) da contexto, no instrucciones de teclas.
**Ref.** V11; R07 (Control: obstáculos que el jugador recuerda y vuelve a superar con el poder nuevo).

## P11 — Moverse y pelear son el mismo idioma
**Regla.** Los verbos de traversal sirven en combate (moneda bajo los pies = salto; moneda lanzada = disparo; empujar el casco o el arma de un guardia desprevenido
= casco fuera o desarme; empujar a un guardia más ligero que tú = derribo; a uno más pesado, nada) y viceversa.
**Ref.** R03 (picado = ataque de onda), R05 (Far Reach atrae enemigos), R06.

## P12 — Mistborn por encima de las referencias
**Regla.** Una referencia aporta una regla de diseño, nunca una estética, un nombre ni
un sistema copiado. Si la regla rompe el canon (p. ej. control mental total), se descarta.
**Canon de control:** Acero/Hierro empujan/tiran **en línea recta** de metal. Se mueve el más ligero; si el
objeto choca con algo más pesado (suelo, muro), te mueves tú; con pesos parecidos, los dos (TFE). Lo que una
persona lleva o sujeta pesa lo que ella, salvo que esté desprevenida (HoA). El metal clavado en un cuerpo no
se puede empujar ni tirar (TFE; según el autor, solo seres como el Lord Legislador lo logran). La caída de
la fuerza con la distancia es decisión de diseño, no canon. Las farolas como anclas son canon de la Era 2
llevado a Luthadel (canon doblegado); las tapas de alcantarilla son invención de diseño. Zinc/Latón avivan o
aplacan emociones; **no dan órdenes**.
