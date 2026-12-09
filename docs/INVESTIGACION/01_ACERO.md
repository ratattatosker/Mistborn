# Convertir el Acero en herramienta de sigilo

El Acero de hoy es un buen motor de vuelo que no sirve para esconderse. Elige el metal por intención y el **94 % de sus elecciones queda fuera de pantalla**. La moneda vuelve sola a la bolsa a los 0,6 s, así que las 100 monedas no se gastan nunca. No existe lanzar una moneda, ni el daño, ni romper una lámpara. Y como el guardia pesa 70 kg y el jugador 75 kg, cualquier empujón lo lanza hasta 21 m y lo pone en alerta; con una pared detrás, el que sale despedido 10–15 m es el jugador. La propuesta parte el Acero **por entradas**, como sugiere el último candidato del director (esquema E-2). **Q y el botón lateral mueven al jugador** sobre anclas, con un apuntado asistido que enseña el destino antes de pulsar. **El clic izquierdo actúa sobre el mundo** (enemigos, objetos sueltos, lámparas) con precisión de retícula y una sola regla: **el metal se empuja; la carne recibe moneda**. Si no hay nada válido bajo la retícula, lanza una moneda a ese punto. Las dos listas de objetivos no se cruzan nunca, ningún verbo pide dos teclas a la vez y Shift sigue siendo correr. El esquema anterior, Shift + clic, queda como alternativa (E-1): sobre el papel es peor en la métrica fija y en accesibilidad, aunque nada de eso se ha medido. La protagonista pasa a pesar **60 kg**: así la coraza hace al soldado «más pesado», y la regla del director (no pasa nada) se lee a simple vista. Contra guardias, el Acero se juega por piezas (casco, arma) cuando están desprevenidos, como en el canon. Las monedas pasan a ser finitas de verdad y matan según la zona. Rompen lámparas que un guardia vuelve a encender con menos radio, y su ruido se dibuja con su radio real. Unas **350 tapas de alcantarilla** dan subidas silenciosas fuera de la luz. **Q + E a la vez se retira.** El coste estimado de todo el paquete de prioridad A en la HD 620 es inferior a 0,5 ms por fotograma, pero ninguna cifra de este informe la ha jugado una persona ni se ha medido en el equipo objetivo.

> **Precedencia.** Manda `docs/INVESTIGACION/00_DECISIONES.md`; después, `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` para la física del Acero; después, la biblia. Los datos del juego se midieron en la rama `ccr-8d420d96-i8bmmu` («Pass 25 + alomancia dinámica»), en Godot 4.7.2 sin pantalla (headless). `00_DECISIONES.md` nombra como base la rama `ccr-ad371ab5-exuw6g`: conviene comprobar que el Acero no cambia entre las dos. Las rutas de código son relativas a la raíz del repositorio. Los números propuestos son **iniciales**: se ajustan al jugar.

## El Acero actual mueve bien y no deja jugar en silencio

El inventario del código y las sondas muestran un sistema pensado para cruzar la ciudad, no para cazar. El modo de elección es `steel_aim_policy = INTENT` (`scripts/allomancy/targeting_controller.gd:29-30`). Ordena los metales con una fórmula multiplicativa: smoothstep(alineación)² × alcance × (1 + 0,15 × peso de perfil) (`scripts/allomancy/allomantic_aim_model.gd:192-209`). **La ponderación 40/30/20/10 que la biblia da por «Hecha» en S-AC-02 no existe en el código.** El empuje es el modelo de golpes de `MOVIMIENTO_DINAMICO`: golpe de 15 m/s × alcance, empuje del 70 % que se agota a los 0,8 s y gravedad completa. Las medidas del bot dicen que funciona: el empuje mantenido sube de 8,7 m (un toque) a 25,8 m (0,8 s) sobre una placa a los pies, y el bot hace el recorrido del tutorial en 17,9 s.

Lo que falta es todo lo que pide el director para sigilo y combate. No hay acción de lanzar moneda (`scripts/input_setup.gd:4-44`). Un impacto de moneda solo aturde 1,2–3 s; no recibe el punto de impacto ni toca la vida, porque los guardias no la tienen (`scripts/ai/guard.gd:225-235`). No existen los cadáveres ni la alarma por cadáver. Nada rompe una lámpara: `_lamp_positions` no cambia después de construir la ciudad (`scripts/city/luthadel_district.gd:77`). Cada guardia tiene **una sola** diana metálica; el casco y la porra son decorado (`scripts/ai/guard.gd:145-161`). Y Shift + clic izquierdo ya dispara `steel_push`, porque los eventos se registran sin modificadores (`scripts/input_setup.gd:55-93`, medido con `InputMap.event_is_action`).

| Tema | Hoy (medido) | Brecha principal | Propuesta | Prioridad | Coste HD 620 (estimado) |
|---|---|---|---|---|---|
| Apuntado | 94 % de elecciones fuera de pantalla; 50 % de acierto con la retícula en una pulsación rápida | Se enseña el metal, no el resultado; no hay umbral; no hay categorías | Modo híbrido M-B + perfiles | A | < 0,15 ms |
| Física | Golpes de 15/21/15 m/s; jugador 75 kg; guardia 70 kg | Con una pared detrás, el empujón a un guardia te lanza 10–15 m | Jugador 60 kg; golpe sobre el guardia; nunca te mueve | A | 0 |
| Monedas | 100 en el código, pero vuelven a los 0,6 s; sin lanzamiento ni daño | Economía falsa; sin arma | Clic izq.: moneda con daño por zona; las monedas se quedan en el mundo | A | ≤ 0,1 ms |
| Guardias por pieza | 1 pieza; 0,1 s no hace nada; Hierro arrastra el cuerpo hasta 0,6 m | Falta la regla «más pesado = nada»; no hay sorpresa | Tabla de masas y piezas; sorpresa | A/B | ≤ 0,05 ms |
| Lámparas | 8 luces que siguen a las lámparas cercanas; no se rompen | Sin oscuridad provocada | Romper, investigar, reencender con 6 m | A/B | ≈ 0 (mismas 8 luces) |
| Sigilo | Empujar delata (alerta ≥ 0,9); cada moneda suena a 20 m | Ningún verbo de sigilo | Distracción con anillo visible, lanzamiento visto, recoger la moneda | A/B | ≤ 0,1 ms |
| Densidad y tapas | 0 % de calles con metal en el cono bajo los pies; 0 tapas | No hay subida silenciosa | ≈350 tapas fuera de la luz | A/B | < 0,05 ms |
| Presentación | Sin sonido ni animación de lanzar; ficha F1 desfasada | Nada para la moneda como arma | Retícula de moneda, etiqueta de resultado, sonidos por superficie | A/B | ≈ 0 |
| Controles | Q y clic izq. son la misma acción; Shift + clic = Acero de siempre | La misma entrada quiere moverte y atacar | E-2: Q/E = travesía, clics = acción; listas que no se cruzan; Shift solo corre | A | 0 (CPU ≤ hoy) |

## Nueve frentes del Acero, del apuntado a los controles

Cada apartado sigue el mismo orden: **Hoy** (medido, con archivo:línea) · **Referentes y canon** (con su estado de verificación) · **Brecha** · **Propuesta** (con números iniciales) · **Prioridad y coste**. Prioridad A = antes de cualquier contenido nuevo; B = siguiente pase; C = con la progresión. El coste es siempre una **estimación sin medir** para el i3-7100U + HD 620 a ~720p y 60 FPS (presupuesto de 16,7 ms). Se mide con el medidor F9 (`scripts/ui/fps_meter.gd`) en el equipo real.

### 1. Apuntado: el jugador debe ver adónde irá, no solo qué metal se usa

**Hoy.** La elección de Acero sigue este orden (`targeting_controller.gd:1623-1682`):
1. Metal fijado con el botón central o elegido con la rueda, a ≤ 35 m.
2. Metal **ligero** bajo la retícula (radio ≤ 0,07 del lado menor de pantalla, unos 50 px a 720p).
3. Metal pesado con «Q · ESTE»: la retícula quieta 0,10 s sobre él; solo vale en una pulsación nueva (`targeting_controller.gd:31-40`, `:1409-1484`).
4. Ranking por intención; se descartan los metales a más de 60° de la intención (`intent_min_alignment = 0,5`).
5. Histéresis: el nuevo tiene que ser un 25 % mejor que el anterior.
6. En el aire, un metal en un cono de 35° bajo los pies a ≤ 22 m.

La intención es el rumbo WASD relativo a la cámara, con una elevación fija de 25° (50° sin WASD) más 0,3 × la inclinación de la cámara, limitada a ±15° (`allomantic_aim_model.gd:152-178`).

La sonda de elección recorrió 60 puntos de la ciudad con 4 rumbos, dos inclinaciones y con y sin W: 840 configuraciones. En el 64 % no hay objetivo. Cuando lo hay, **el 94 % está fuera de pantalla, y el 90 % detrás de la cámara**. Solo en el 2 % hay un metal bajo la retícula. En esos casos la elección coincide con él en 14/15 (93 %) si la retícula lleva 0,22 s quieta, en **7/14 (50 %) en una pulsación rápida de 0,04 s**, y en 14/44 (32 %) con un radio de 0,12. El ángulo entre el empuje y la cámara tiene una mediana de 19° y un p90 de 52°. El HUD pinta un rombo con «Q», «Q · ESTE», «SUELTA Q» o «Q · E», más «TÚ»/«METAL»; si el metal está fuera de pantalla, una flecha en el borde (`scripts/ui/allomancy_hud.gd:298-337`, `:405-429`). El arco de trayectoria solo sale con el Foco.

**Referentes y canon.** El mejor modelo está documentado en las diapositivas de Insomniac. En Spider-Man, la dirección del stick es solo «un punto de partida». El sistema la convierte en un ancla ideal y puntúa los candidatos con una **suma ponderada de cuatro términos**. Además descarta los puntos que desviarían demasiado: «no tener cuerda era mejor que tener una mala». Sus trampas a favor del jugador tenían que ser invisibles, o los jugadores reaccionaban mal ([GDC 2019, PDF](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf), verificado). En Spider-Man 2 esa asistencia es un deslizador de 10 niveles que **empieza al máximo** y se baja como reto ([GamesRadar](https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces), verificado). Assassin's Creed Unity demuestra que la intención también funciona en sigilo: el jugador no apunta; dice «arriba» (RT + A) o «abajo» (RT + B) y el sistema elige ([Inquisitr](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/), verificado). Los juegos de sigilo **enseñan el destino antes de usarlo**. En Sekiro, el marcador es gris lejos y verde al alcance ([Activision](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice), verificado; el estado «tachado» solo lo da Twinfinite, sin verificar: 403). En Dishonored se mantiene el clic derecho para ver el icono de Blink y se suelta para ejecutar ([manual de Steam](https://store.steampowered.com/manual/205100), verificado).

El contraejemplo es Gravity Rush 2. Allí es «absurdamente fácil perder la fijación y salir disparado al vacío», y el apuntado «poco fiable» convierte cada encuentro en un desastre ([AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque), verificado). Hay un sistema publicado de autoapuntado con histéresis explícita: elige en una franja estrecha de pantalla y solo suelta el objetivo al entrar en una franja ancha ([Game Developer](https://gamedeveloper.com/design/how-to-create-a-fair-auto-aiming-system-in-a-robot-shooter-), verificado). Attack on Titan 3 añade un modo de precisión que **casi para el tiempo** para apuntar a una parte ([RPG Site](https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode), verificado). Es el papel que ya hace el Foco. Entre los juegos fan, *Worldhopper* solo deja ciclar entre metales visibles en cámara, y su autor reconoce que la cámara de apuntado y el teclado «no tienen sentido» ([itch.io](https://jsevilla.itch.io/worldhopper-a-mistborn-gameplay-prototype), verificado).

**Brecha.** La intención es correcta en principio, porque el metal que sirve para avanzar suele estar detrás o debajo; ningún gancho de referencia tiene ese problema. Pero falla la mitad «intención visible» de P04. El jugador ve un rombo, casi siempre fuera de pantalla, y **no ve adónde le llevará el empuje**. En una pulsación rápida, la retícula pierde la mitad de las veces. No hay umbral de «mejor nada». Y no hay categorías: un guardia ligero bajo la retícula gana a la intención (regla 2) y recibe el empujón aunque el jugador quisiera moverse.

**Cuatro modos candidatos para que elija el director.**

| Modo | Cómo funciona | A favor | En contra | Referente |
|---|---|---|---|---|
| **M-A Intención pura (hoy)** | El sistema elige por WASD y cámara; la retícula solo gana con Q · ESTE | Fluido; elige metales detrás y debajo; sin apuntar | 94 % fuera de pantalla; 50 % de fallo con la retícula en pulsación rápida; el jugador no ve el resultado | Spider-Man (balanceo), AC Unity |
| **M-B Híbrido «elige, enseña y deja corregir» (recomendado)** | M-A + anillo de destino antes de pulsar + umbral de «mejor nada» + Q · ESTE más rápido + rueda + Foco = retícula pura | Asistido por defecto; el jugador ve el resultado; se corrige sin cambiar de modo | Más que ajustar; hay que enseñar el anillo | Spider-Man (puntos marcados + descarte), Sekiro, Dishonored, AoT |
| **M-C Retícula pura** | Se empuja lo que hay bajo la mira | Previsible; control total | El metal que te lleva adelante está detrás: hay que mirar atrás o abajo, y eso rompe P01. En la sonda, el 64 % de las configuraciones ya no tiene objetivo | Titanfall 2, Ghostrunner, Just Cause |
| **M-D Apuntar al mantener, empujar al soltar** | Q mantenida apunta con la retícula y soltar empuja (ya existe como «Acero al soltar», `steel_controller.gd:133-145`) | Ver antes de comprometerse; bueno para accesibilidad (XAG 107 acepta activar al soltar) | 0,15–0,3 s más de latencia; rompe el encadenado en el aire con Q mantenida | Dishonored (Blink) |

**Recomendación: M-B por defecto**, con M-D y M-C en Opciones («Apuntado del Acero: Asistido / Al soltar / Retícula»). Es la síntesis que ningún juego tiene entera: el sistema elige como Spider-Man y Unity, y enseña su elección antes de usarla como Sekiro y Dishonored. Parámetros iniciales de M-B:
1. **Una lista de objetivos por entrada (S-AC-09, esquema E-2).** Q y el botón lateral (travesía) solo ven los metales que te moverían a ti: anclas, y monedas o tapas bajo los pies; **los enemigos y los cristales de lámpara quedan fuera de su lista**. El clic izquierdo (acción) solo ve enemigos, objetos sueltos que se moverían y lámparas, y en él manda la retícula. Así M-B rige solo la travesía y la acción usa M-C. En la alternativa E-1, las mismas dos listas dependen de Shift.
2. **Se enseña el resultado.** Anillo de destino del empuje previsto (los colores de S-CAM-06), con alfa 0,35. Se ve siempre que hay candidato, se recalcula cada 0,06 s (igual que la predicción actual) y supone 0,6 s de empuje, como `traversal_preview.gd`. El arco completo sigue reservado al Foco.
3. **Umbral de «mejor nada».** `intent_min_alignment` pasa de 0,5 (60°) a 0,707 (45°). Nuevo `steel_min_utility = 0,25` (la utilidad máxima es 1,15). Sin candidato, el HUD pinta «SIN METAL» en gris junto a la retícula y Q no hace nada.
4. **Q · ESTE más rápido.** `steel_explicit_dwell` pasa de 0,10 s a 0,05 s, con el radio de 0,07.
5. **Se conservan** la histéresis del 25 %, el objetivo fijo mientras se mantiene Q, la rueda entre los 3 mejores con caducidad de 3 s y el botón central.
6. **Con el Foco, la retícula gana siempre** (modo precisión, como AoT3), con la cámara al hombro que ya existe (S-CAM-01).
7. **Registro por pulsación** para la métrica fija: hora, perfil, los 6 mejores candidatos con su puntuación, el elegido, el marcado en el HUD, la cámara, WASD y el resultado. Es la práctica de Insomniac con su historial de balanceos.

Con E-2, la retícula ya no compite con la intención en el mismo botón. Q · ESTE solo sirve para escoger un ancla concreta, y el selector de Opciones afecta solo a la travesía.

**Prioridad y coste.** Puntos 1–5 y 7: A; el selector de Opciones: B. Coste: la simulación del anillo (unos 30 pasos cada 0,06 s) cuesta menos de 0,05 ms de CPU. Un anillo plano sin sombreado cuesta unos 0,05–0,1 ms de GPU a 720p. Nada está medido.

### 2. Física y tacto: el modelo de golpes se queda, la masa del jugador cambia

**Hoy.** Fuerza base de 1450 N × `HERO_STRENGTH 2,60` × `range_factor`. Jugador de 75 kg. Tope blando de velocidad de 26 a 34 m/s (`scripts/allomancy/allomantic_force_model.gd:19-30`, `:80-91`; `scripts/player/player_controller.gd:36`). `range_factor(d) = clamp(1 − 0,58·(d/35)^0,85, 0,42, 1)`, que vale 0,80 a 10 m y 0,42 a 35 m, y de 35 a 42 m baja a 0 con smoothstep (`allomantic_force_model.gd:70-78`). Los golpes son de 15 m/s × alcance (Q), 21 (salto con moneda) y 15 (rebote). El cambio de un golpe tiene un tope de 30 m/s. La gravedad es de 15 m/s² y la del vuelo, ×1,0 (`steel_controller.gd:55-78`, `player_controller.gd:678-698`).

Quién se mueve se decide con un modelo binario. Si la masa del metal, más lo que lo bloquea en un rayo de 2 m, es ≥ que la del jugador, te mueves tú; si no, el metal (`allomantic_force_model.gd:32-53`, `scripts/allomancy/targetable.gd:422-521`). Medidas del bot: Q en el aire con un ancla 2 m detrás da 17,4 / 21,9 / 26,9 / 27,6 m/s a los 0,1 / 0,25 / 0,5 / 1 s. El salto con moneda sube 7,55 m con un toque y tiene un techo de 19,2 m. Andando con rebotes encadenados, 9 rebotes en 10 s y 63,7 m sin tocar el suelo. Q + E a la vez está permitido, cada uno al 60 % (`player_controller.gd:164-167`). La flotación (nivel 0, solo con trípode), el trípode y el haz existen (`steel_controller.gd:27-98`). Hay una discrepancia menor: la elección mide la distancia desde los pies (`targeting_controller.gd:1107-1113`) y la fuerza, desde el pecho (+0,87 m) (`steel_controller.gd:1097-1108`).

**Referentes y canon.** El canon respalda el modelo de golpes. Para Sanderson, los empujes son «jolting, blunt things that had far more power than subtlety» ([HoA, cap. 3](https://www.brandonsanderson.com/blogs/blog/mistborn-3-chapter-three), verificado). La lección de Kelsier es literalmente el rebote: «fall a bit, then Push to slow yourself. Let go and fall some more, then Push again» ([TFE, subrayados de Goodreads, p. 2](https://www.goodreads.com/notes/123224254-mistborn/120010527-joshua-gamez?page=2), verificado). La regla de quién se mueve también es canon literal: «If you're a lot heavier than your anchor, it will fly away from you… if the object is heavier than you are—or if it runs into something that is—you'll be Pushed away… If your weights are similar, then you'll both move» (misma fuente, verificado).

En cambio, **ningún texto de la Era 1 dice que la fuerza caiga poco a poco con la distancia**. La frase «en los libros cae gradualmente» de R13 es el comentario de un jugador del juego fan de MightyJor, que se queja de un vuelo «jittery» cuando el empuje se corta en seco ([itch.io](https://mightyjor.itch.io/mistborn-fan-game/comments), verificado). Lo único canónico es que un empuje «llega a su límite» (Era 2: [*The Alloy of Law*](https://reactormag.com/the-alloy-of-law-excerpt/), verificado). La versión jugable oficial más limpia es la del Cosmere RPG: «Either you or the object, whichever is smaller… If you propel an object into another sufficiently large object or surface… you're propelled the remainder of the distance» ([Demiplane](https://app.demiplane.com/nexus/cosmererpg/powers/steel-allomancy), verificado).

**Brecha.** Para moverse (prioridad 3), la física sirve y es canónica. Los problemas son de sigilo y combate:
- Con un guardia de 70 kg y una pared a ≤ 2 m, el bloqueo suma la masa de la pared y **el jugador sale lanzado 14,7 m** (hueco de 0,5 m) u 11,3 m (hueco de 1,5 m). Es el peor «objetivo no deseado» posible en una misión de sigilo.
- Los guardias reciben fuerza sostenida: un toque de 0,1 s no les hace nada a ninguna distancia, y el efecto llega con 0,4 s de retraso.
- El texto de la biblia sigue hablando de fuerzas continuas y de «Empujar abajo» con Espacio mantenido, que hoy está apagado (`implicit_push_below = false`, `player_controller.gd:158`).

**Propuesta.** Se conservan sin tocar los números del modelo de golpes de `MOVIMIENTO_DINAMICO` hasta que alguien juegue. Cambios:
1. **Masa de la protagonista: 60 kg** (`gameplay_mass = 60`). `HERO_STRENGTH` pasa a **2,08** (2,60 × 60/75) para que la aceleración del jugador no cambie: 50,3 m/s² a 0 m. Los golpes son velocidades y no dependen de la masa.
2. **Golpe sobre el guardia** en vez de fuerza sostenida. Al pulsar, un guardia más ligero que tú recibe `guard_kick_speed = 10 m/s × range_factor`. Se mantiene el derribo a ≥ 5 m/s (hasta unos 29 m) y la velocidad máxima de 16 m/s. Mantener no añade nada: así se evita el arrastre del cuerpo que critica el director.
3. **Un empujón a un guardia nunca mueve al jugador** (S-AC-12, regla R3).
4. **Q + E a la vez se apaga** (`allow_simultaneous_push_pull = false`; ver la sección de decisiones delegadas).
5. La validación de la elección mide desde el **pecho**, como la fuerza.
6. Se conserva la caída suave de 35 a 42 m, justificada por la sensación de juego y no por el canon.
7. La flotación se queda en el nivel 0 y se anota como desbloqueable.

**Prioridad y coste.** Puntos 1–4: A; punto 5: B; punto 7: C. Coste: 0, porque son cambios de parámetros. Cambian estas pruebas: GM2–GM4 de `tests/guard_metal_playtest` (hoy esperan 7,24 m y «pared → tú 10,3 m») y las de `bible_steel_iron_playtest` que usan la masa.

### 3. Monedas: un arma que mata por zona y un recurso que se gasta de verdad

**Hoy.** `infinite_test_coins = false` y `starting_coin_count = 100` (`scripts/allomancy/traversal_controller.gd:9-11`). Pero la moneda del Espacio×2 desaparece y **vuelve a la bolsa** (`scripts/allomancy/coin.gd:173-219`). Medido: 100 → 99 → 100 en unos 0,6 s; tras 10 saltos con moneda, la bolsa sigue en 100. No hay acción para lanzar. Un impacto en un guardia lo aturde `clamp(v·0,08, 1,2, 3,0)` s, le sube la alerta a ≥ 0,85 y le hace gritar (18 m) (`guard.gd:225-235`). Al asentarse, la moneda suena con un radio de `clamp(6 + 0,35·v, 8, 20)` m. El disparo usa v = 60 m/s, así que **cada moneda se oye a 20 m** (`coin.gd:344-348`). El pool tiene 6 monedas.

**Referentes y canon.** En canon las monedas son el arma y el ancla estándar, y matan. Vin lanza un puñado que va «tearing through the guard's flesh and dropping him» y luego tira de las monedas para recuperarlas ([TFE, Goodreads p. 2](https://www.goodreads.com/notes/123224254-mistborn/120010527-joshua-gamez?page=2), verificado). Elend hace el gesto que debe copiar la animación: «threw a handful of coins into the air in front of him. He Pushed on the coins», y también «flipped a coin into the air». Contra los koloss, las monedas solo hieren ([HoA, cap. 3](https://www.brandonsanderson.com/blogs/blog/mistborn-3-chapter-three), verificado). El autor reconoce el problema de sigilo: las monedas son «cheap, abundant, and effective… However, they're also noisy», y envolverlas en tela «makes a ton of sense» ([anotación de HoA, cap. 27](https://www.brandonsanderson.com/blogs/blog/annotation-mistborn-3-chapter-twenty-seven), verificado). Las monedas que se sueltan para saltar se quedan en la calle: un mendigo recoge la de Kelsier ([TFE, Goodreads p. 3](https://www.goodreads.com/notes/123224254-mistborn/120010527-joshua-gamez?page=3), verificado).

Los juegos de sigilo coinciden en «cabeza = eliminación instantánea». En AC1 «un solo impacto certero bastaba para matar» ([Access the Animus](https://assassinscreedwiki.accesstheanimus.com/wiki/Throwing_Knife), verificado). En Mirage, el cuchillo a la cabeza mata al instante a corta distancia, con un alcance de 18 m ([GameRiv](https://gameriv.com/assassins-creed-mirage-throwing-knife-guide/), verificado). En Shadows, un tiro al cuerpo no mata, y el soporte de Ubisoft lo llama intencionado ([Steam](https://steamcommunity.com/app/3159330/discussions/1/800059664762977372), verificado). Los cascos cambian el resultado. En MGSV el dardo rebota en el casco y solo la cara lo admite ([Steam](https://steamcommunity.com/app/287700/discussions/0/2595630410174549993), verificado). Si abusas de los tiros a la cabeza, el ejército se pone casco, en tres niveles visibles ([Gamer Guides](https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty), verificado). Lo de los Veteranos con casco de Dishonored 2 sigue sin verificar (Prima: 403). Como referencia numérica, CS:GO usa cabeza ×4, estómago ×1,25, pecho ×1 y piernas ×0,75 ([GamersDecide](https://www.gamersdecide.com/articles/csgo-weapons-damage-chart), verificado). En inFAMOUS Second Son, disparar a las piernas da Karma Bueno ([GamerGuides](https://www.gamerguides.com/infamous-second-son/guide/extras/trophies/trophy-guide-part-2), verificado). En TLOU2, el ladrillo lanzado a un enemigo lo aturde unos segundos y lo deja a un golpe ([Kotaku](https://kotaku.com/tlou-last-of-us-2-no-return-roguelike-build-unlock-1851173824/9), verificado).

**Brecha.** No existen ni el arma ni el recurso. Además, el radio de ruido depende de la velocidad, así que cualquier moneda suena igual de fuerte: no se puede planear una distracción ni subir en silencio.

**Propuesta (S-AC-10).**
- **Lanzamiento.** El **clic izquierdo** (acción, S-AC-09) sobre carne, cristal o una superficie lanza **una moneda** en línea recta, sin gravedad mientras dura el empuje, a 60 m/s y con un alcance de 35 m. Más allá, el HUD dice «LEJOS» y no se lanza. La moneda sale a los ≤ 0,08 s de pulsar (animación del gesto de Elend).
- **Impacto.** Un rayo por fotograma de física a lo largo de la trayectoria contra las zonas de impacto del guardia: cabeza, torso, brazo armado, brazo libre y piernas, más las piezas metálicas.
- **Daño.**
  - Vida del guardia humano: 100. Daño base: 40 a ≤ 15 m, que baja en línea recta a 30 a 35 m.
  - **Cabeza descubierta ×4: muerte.** Sin grito; solo el ruido del cuerpo al caer (6 m).
  - **Casco: no hay daño.** El casco sale volando y el guardia queda aturdido 2,0 s. Una segunda moneda en la cabeza ya descubierta mata.
  - Torso sin coraza ×1: trastabilla 0,6 s y grita.
  - Torso con coraza o escudo ×0: la moneda rebota con un clang. La coraza lo hace trastabillar 0,3 s; el escudo, nada.
  - Brazo ×0,5. En la mano armada, además, suelta el arma.
  - Pierna ×0,75, y cae al suelo 1,5 s.
- **Cadáver.** El muerto se queda en el sitio. Un guardia que lo ve (cono de visión, ≤ 20 m con luz y ≤ 8 m a oscuras, con línea de visión) **da la alarma**: el grito real de 42 m que ya existe (`guard.gd:658-666`).
- **Economía.**
  - Cada moneda lanzada o soltada con Espacio×2 **descuenta 1 en el momento**, con «−1» en el contador (P08).
  - Ninguna moneda vuelve sola. Se recupera al pisarla (radio de 0,82 m, ya existe), al tocarla o al tirar de ella con Hierro.
  - La moneda del Espacio×2 deja de estar congelada a los 0,6 s y queda suelta donde cayó.
  - Tope de **64 monedas sueltas en el mundo**. Por encima, la más antigua se pierde. Es un atajo para el pool en la HD 620; se revisa si los jugadores lo notan.
  - Cada guardia lleva 5 monedas, que suelta al caer muerto o inconsciente (B).
- **Ruido por superficie.** Sustituye la fórmula por velocidad para las monedas del jugador: piedra o teja 12 m, metal 18 m, madera, tela o carne 6 m, cristal 15 m, moneda del Espacio×2 10 m. El gesto de lanzar se oye a 3 m. **Monedas envueltas en tela** (desbloqueable, C, canon de HoA): ×0,4.
- **Puñado** (desbloqueable, C). Se elige en la rueda de metales (Tab) como forma de lanzar. Mientras está elegido, el clic lanza 5 monedas en un abanico de 8°, con ruido ×1,5. No usa «mantener», para que el clic de acción siga siendo inmediato.

**Prioridad y coste.** Lanzamiento, zonas, cadáver, alarma y economía: A. Monedas en los guardias y tabla de ruido: B. Puñado, tela y cascos adaptativos: C. Coste estimado: un rayo por fotograma por moneda en vuelo (< 0,01 ms); 5 formas de impacto por guardia unidas a los huesos, para 8 guardias (≤ 0,05 ms); 64 monedas sueltas dormidas, dibujadas con MultiMesh en una llamada (< 0,05 ms). **Sin ragdolls**: la muerte es una animación.

### 4. Guardias: la coraza pesa; las piezas pequeñas solo salen por sorpresa

**Hoy.** `GUARD_MASS = 70`, frente a un jugador de 75 kg (`guard.gd:64`). Una sola diana: «Armadura del guardia», a 1,25 m de altura (`guard.gd:145-161`). Al pasar de 5 m/s, el guardia cae derribado 2 s, su alerta sube a ≥ 0,9 y grita (18 m) (`guard.gd:239-260`). Con Q fijada, 0,1 s no hace nada a ninguna distancia. Con 0,4 s a 4 m lo lanza 7,25 m; con 1 s, 20,7 m. Hierro arrastra al guardia **hasta 0,6 m de tus pies**. La memoria del proyecto recoge la queja del director: «tirar de un guardia arrastra todo el cuerpo demasiado». Solo hay un tipo de guardia, sin escudos ni masas variables; hay 8 en `luthadel.tscn`.

**Referentes y canon.** El canon decide casi toda la tabla:
- Quien sujeta el metal suma su peso: «the sword—or, more accurately, the koloss holding it—weighed so much that Elend wouldn't be able to [use] Allomancy to Push it out of the creature's hands».
- La excepción es la **sorpresa**: «Her Pull wrenched a sword from the hands of a surprised koloss».
- Tirar de un enemigo pesado lo desequilibra y le hace soltar el arma (las tres cosas, [HoA, cap. 3](https://www.brandonsanderson.com/blogs/blog/mistborn-3-chapter-three), verificado).
- La adaptación oficial lo convierte en regla: lo que se lleva o se sujeta usa el **tamaño combinado** ([Cosmere RPG](https://app.demiplane.com/nexus/cosmererpg/powers/steel-allomancy), verificado).
- Kelsier derriba a un guardia con armadura pasando por encima: «crumpled to the ground… smashed down by Kelsier's Allomantic weight» ([TFE, Goodreads p. 3](https://www.goodreads.com/notes/123224254-mistborn/120010527-joshua-gamez?page=3), verificado).
- El metal clavado en el cuerpo no se empuja: «Metal in your body—even if only a bit of it is in your body—can't be Pushed or Pulled» ([Goodreads p. 2](https://www.goodreads.com/notes/123224254-mistborn/120010527-joshua-gamez?page=2), verificado). El autor matiza que en realidad es «mucho más difícil» y solo lo logran seres como el Lord Legislador ([anotación de TFE, cap. 38](https://www.brandonsanderson.com/blogs/blog/annotation-mistborn-chapter-thirty-eight-part-three), verificado).
- Los guardias de las puertas llevan armadura (verificado). Que los Matanieblas no lleven nada de metal lo dice la Coppermind, que no se pudo leer. El autor confirma que existen, que llevan escudos y que los creó «harder… than regular soldiers, but weaker than Allomancers» ([anotación de HoA, cap. 60](https://www.brandonsanderson.com/blogs/blog/annotation-mistborn-3-chapter-sixty), verificado).

En los juegos, el resultado depende de una **clase de resistencia visible** y no de una masa continua. En Fallen Order, el Purge Trooper de martillo «por su complexión robusta» resiste la Fuerza ([Android Central](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order), verificado). Cerca de un borde, un empujón basta para sacar a cualquiera del combate ([TechRadar](https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master), verificado). Una mejora, Unrelenting Pull, vence la resistencia ([mp1st](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed), verificado). Control solo deja lanzar enemigos pesados si están debilitados ([Gamepressure](https://www.gamepressure.com/control/character-development/z0c607), verificado). Half-Life 2 fija un tope duro en el código, `physcannon_maxmass = 250`, y el jugador a mano solo coge hasta 35 ([código de Valve](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp), verificado): un umbral claro se aprende antes que una curva. El riesgo opuesto, una Fuerza «tímida», sale de una reseña sin verificar (G2A: 403). Aun así avisa de que el enemigo pesado necesita otra respuesta útil: sus piezas y el entorno.

**Brecha.** No existe la regla «más pesado = nada». No existe la sorpresa. El jugador sale lanzado contra las paredes. Solo hay una pieza. Y el empujón tarda en notarse.

**Propuesta (S-AC-12).** Reglas, con la protagonista a 60 kg:
- **R1. Masa efectiva de una pieza.** Si el guardia la lleva puesta o la sujeta, la pieza pesa lo que el guardia (canon). Excepción por **sorpresa**: el guardia tiene una alerta < 0,5 y no te ha visto en los últimos 3 s. Entonces el **casco, el arma de mano y el farol** cuentan solos (2–4 kg). La coraza y el escudo cuentan siempre con el guardia.
- **R2. Comparación.**
  - Si la masa efectiva es menor que 60 kg, golpe de 10 m/s × alcance (derribo a ≥ 5 m/s).
  - Si es igual o mayor, **no pasa nada** (decisión del director). El HUD lo avisa antes de pulsar con «PESADO» tachado. Si se pulsa, solo el jugador oye un golpe sordo, y el guardia no reacciona. La frase «no puedo con él» llegará más adelante.
- **R3.** Un empujón a un guardia **nunca mueve al jugador**. Si un guardia más ligero tiene una pared a ≤ 2 m, choca contra ella y cae derribado 2,5 s.
- **R4. Bordes.** Un guardia más ligero empujado a ≤ 1,5 m de un borde con más de 4 m de caída se cae. Si la caída pasa de 8 m, muere y deja cadáver.
- **R5. Aplastar** (opcional, C; lo decide el director porque matiza su regla). En el aire, clic izquierdo (acción) sobre la coraza o el casco de un guardia que está debajo (≤ 10 m, ≤ 45° de la vertical). Él cae derribado 2,5 s y grita. Con E-2, tú no recibes golpe, porque los clics nunca mueven al jugador (S-AC-09). Es el único caso en que la coraza de un guardia podría servir de ancla: en el canon saldrías despedido hacia arriba (golpe de 12 m/s). Si el director lo quiere, será la única excepción a esa regla, con su propia etiqueta, «APLASTAR». Es la escena de Kelsier en la puerta norte. No es silencioso, así que no pisa los derribos silenciosos del Peltre.
- **R6.** El Hierro de acción (clic derecho) usa la misma tabla de masas y **nunca arrastra un cuerpo entero**. Lo detalla el informe de Hierro.

| Tipo (masa de juego) | Metal | Cuerpo (coraza o hebilla) | Casco | Arma de mano | Escudo | Moneda | Fuente del tipo |
|---|---|---|---|---|---|---|---|
| **Vigía** (55 kg; tejados y puertas, sin coraza) | Hebilla y brazales, ballesta o porra de hierro, farol | Más ligero: golpe y derribo; en un borde, cae | — | Sorprendido: sale volando; alerta: cuenta el cuerpo (55 < 60), golpe | — | Tabla de zonas, sin coraza | Diseño (canon: los skaa pasan hambre; Vin era «scrawny») |
| **Soldado de la Guarnición** (90 kg) | Coraza, casco, porra o lanza, farol | **Nada** («PESADO») | Sorprendido: sale y lo aturde 1,0 s; alerta: nada | Sorprendido: desarme (el arma cae a 6–10 m); alerta: nada | — | Casco: sale; torso: rebota | Canon: guardias de puerta con armadura (verificado) |
| **Guardia pesado** (120 kg; casas nobles y puertas) | Coraza, casco, escudo de hierro, espada | Nada | Como el soldado | Como el soldado | Siempre nada; abrirlo es cosa del Hierro | El escudo bloquea (clang, 18 m) | Diseño |
| **Matón de Peltre** (95 kg) | Coraza ligera, maza | Nada | — | Nunca la suelta (agarre de Peltre) | — | Recibe ×0,5 de daño | Canon: el Peltre da aguante, no peso (HoA, verificado) |
| **Matanieblas** (70 kg) | Ninguno | Sin objetivo; no tiene líneas azules | — | Madera u obsidiana: sin objetivo | Madera: bloquea las monedas | Tabla de zonas | Sin metal: Coppermind, **sin verificar** |
| **Obligador** (65 kg) | Ninguno (túnica gris) | Sin objetivo | — | — | — | Tabla de zonas; si ve un cadáver o a ti, da la alarma | Túnica: TFE cap. 1, verificado |
| **Inquisidor** (jefe) | Clavos | Los clavos no son objetivo | — | Hachas | — | Detiene las monedas en el aire | Canon de TFE y HoA, verificado |

Desbloqueable, para cuando haya progresión: **«Empujón firme»**, el equivalente de Unrelenting Pull. Las piezas cuentan solas aunque el guardia esté alerta.

**Prioridad y coste.** R1–R3 con Vigía y Soldado, y las piezas casco y arma: A. R4, Guardia pesado, Matanieblas y Obligador: B. R5, Matón y desbloqueables: C. Coste estimado: 2–3 dianas más por guardia (unas 24 en la ciudad); el casco o el arma que salen volando son un cuerpo rígido que se duerme enseguida. Sin ragdolls: Respawn usó animación física con motores ([GDC 2020](https://www.gdcvault.com/play/1026848/Physical-Animation-in-Star-Wars), verificado), pero en la HD 620 conviene reutilizar las animaciones de derribo. Menos de 0,05 ms.

### 5. Lámparas: oscuridad provocada que alguien viene a mirar y a reencender

**Hoy.** La farola es un ancla fija con la diana a ~6,15 m (`luthadel_district.gd:998-1009`). La luz son 8 `OmniLight3D` de 12 m, sin sombras, que cada 0,25 s se colocan en las 2/4/6 lámparas más cercanas a la cámara, según el preset (`luthadel_district.gd:1454-1511`). Hay 1037 posiciones de luz. De noche, la visibilidad base del jugador es 0,38 y sube hasta 1,0 a menos de 10 m de una de las 2 lámparas más cercanas (`guard.gd:500-527`). No hay código para romperlas.

**Referentes y canon.** Para Luthadel no hay fuente de la Era 1 sobre farolas de metal. Las farolas como anclas son canon de la **Era 2**: «a good anchor—lots of metal, firmly attached to the ground» ([*The Alloy of Law*](https://reactormag.com/the-alloy-of-law-excerpt/), verificado). Llevarlas a Luthadel es **canon doblegado** y la biblia debe decirlo.

En los juegos, romper la luz es un evento que los guardias notan. En Mark of the Ninja, un dardo rompe la bombilla y el guardia «viene a investigar» ([PC Gamer, reseña](https://www.pcgamer.com/review/mark-of-the-ninja-review/), verificado). Además, el juego enseña el anillo de ruido de romper la luz **antes** de romperla ([Game Developer](https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules), verificado). En Chaos Theory, los guardias detectan «luces disparadas o apagadas» y encienden bengalas para registrar la oscuridad ([Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory), verificado). En Thief 2014, «los enemigos pueden reaccionar» a las luces apagadas ([GamePressure](https://www.gamepressure.com/thief/the-basics-of-operating-in-shadows/zb5daa), verificado); que las vuelvan a encender solo lo dice Prima, **sin verificar** (403). El postmortem de Klei insiste en que la colocación de cada luz decide el encuentro ([Game Developer Magazine, febrero de 2013](https://media.gdcvault.com/GD_Mag_Archives/GDM_February_2013.pdf), verificado). El director de Chaos Theory avisa de que la iluminación moderna «cuesta mucho» de leer ([PC Gamer](https://www.pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read/), verificado).

**Brecha.** Total: la decisión del director («una moneda lanzada rompe las lámparas») no tiene ni código ni reacción.

**Propuesta (S-AC-11).**
- **Objetivo.** Diana nueva «cristal» en las 826 farolas y los 176 faroles de pared. Solo es objetivo de la acción (clic izquierdo). El farol metálico, donde hoy está la diana de cada farola (`scripts/city/luthadel_architecture_library.gd:343`, perfil ANCHOR en `:180`), sigue siendo ancla de la travesía: Q nunca rompe una lámpara y el clic nunca te lanza desde ella.
- **Efecto.** Una moneda en el cristal apaga la lámpara: sale de `_lamp_positions` y de `get_nearest_lamps`, se apaga su emisivo y desaparece su bonus de visibilidad. Una ráfaga de 12 partículas de cristal y **ruido de cristal de 15 m**.
- **Reacción.** Quien lo oye va a investigar la lámpara (tope de alerta 0,85, como hoy). Si un guardia veía al jugador al lanzar, investiga **la posición del jugador** (regla de lanzamiento visto, S-AC-14).
- **Reencendido.** El primer guardia que llega pasa 6 s junto al poste y **cuelga su farol**. La lámpara vuelve con un radio de **6 m** en vez de 10 m para el resto de la noche, y ese guardia sigue sin farol. Si lo eliminan antes, la lámpara se queda apagada. Cada lámpara se reenciende una sola vez. Así se evita la oscuridad permanente tras un solo disparo (trampa T6) sin luces nuevas.
- **Lectura.** Cada lámpara encendida pinta en el suelo un charco de luz nítido **del mismo radio que usa la regla de visibilidad** (10 m; 6 m si está reencendida).
- **Adaptación** (C). Muchas lámparas rotas en una zona: los guardias salen con el farol encendido en la mano, como en MGSV. Hace falta limitar las luces dinámicas.

**Prioridad y coste.** Romper, visibilidad e investigar: A. Reencendido, lanzamiento visto y charco de luz: B. Adaptación: C. Coste: **ninguna luz extra**, porque siguen siendo las mismas 8. Actualizar la lista (1037 entradas) una vez por rotura es despreciable. El charco de luz, como una malla plana sin sombreado en la propia lámpara, cuesta unos 0,05–0,1 ms. Como decal, 0,1–0,3 ms en la HD 620; las dos cifras son estimadas. No se comprobó qué renderer usa el proyecto ni si las lámparas son MultiMesh.

### 6. Usos de sigilo: un ruido que se ve, límites que salen del mundo

**Hoy.** Empujar a un guardia lo delata (alerta ≥ 0,9 y grito). Los guardias reaccionan al ruido de cualquier moneda, venga de donde venga, con un tope de 0,85: investigan, no combaten (`guard.gd:206-222`). Cada moneda suena a 20 m, también la del salto. No hay regla de lanzamiento visto ni anillo de ruido. Los guardias no trepan: si estás a más de 2,5 m, se quedan mirando.

**Referentes y canon.** El canon trae un señuelo sonoro. Vin empuja un libro, oye cómo golpea una aguja y «The Inquisitor had fallen for her ruse» ([TFE, Goodreads p. 2](https://www.goodreads.com/notes/123224254-mistborn/120010527-joshua-gamez?page=2), verificado). La capa de bruma «was too noisy to be worth wearing» ([anotación de HoA, cap. 27](https://www.brandonsanderson.com/blogs/blog/annotation-mistborn-3-chapter-twenty-seven), verificado). Las líneas azules solo marcan a quien lleva metal ([*The Alloy of Law*](https://reactormag.com/the-alloy-of-law-excerpt/), Era 2, verificado).

Mark of the Ninja solo se entendió cuando el efecto de sonido coincidió «exactamente con el radio del ruido» ([Game Informer](https://www.gameinformer.com/b/features/archive/2012/10/15/afterwords-mark-of-the-ninja.aspx), verificado). En Hitman, la moneda es la distracción estándar, y un guardaespaldas «recogió mi moneda» y volvió a su puesto ([Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113), verificado). En Blood Money, la moneda «está muy rota» si nadie te ve sostenerla ([PC Gamer](https://www.pcgamer.com/uk/hitman-blood-money-speedrun-devolves-into-hilarity-with-the-help-of-a-magic-coin/), verificado). Que un NPC que **ve** el lanzamiento te grite a ti solo lo dice speedrun.com, sin verificar (403). Chaos Theory mide tu ruido frente al ruido ambiente ([Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory), verificado). Los Serafitas de TLOU2 propagan con silbidos la «alarma en eco al encontrar a uno de los suyos muerto» ([A Sound Effect](https://www.asoundeffect.com/the-last-of-us-part-ii-sound/), verificado). En Dishonored, la regla oficial fue «matar a menos del 20 % de los personajes mantiene el Caos bajo» ([PC Gamer, post oficial](https://www.pcgamer.com/dishonored-chaos-guide-stealth-no-detection-explanation/), verificado).

**Brecha.** El Acero no tiene ni un verbo de sigilo. Su único ruido, el del salto con moneda, lo delata a 20 m. Y una distracción sin límites trivializaría a los guardias (trampa T1, el caso de Blood Money).

**Propuesta (S-AC-14).** El equipo de sigilo del Acero queda así. Se excluye a propósito lo que es de otros metales: posarse (Hierro), derribo silencioso (Peltre) y escuchar (Estaño).
1. **Distracción.** Clic izquierdo sobre una superficie: ruido según la tabla de S-AC-10. Agachado o con el Foco, en el punto de impacto se pinta el **anillo previo**, con radio = radio del ruido × oído medio de un guardia. Al chocar, el anillo se expande durante 0,4 s. De pie y sin Foco no se pinta, para no ensuciar la pantalla al moverse.
2. **Lanzamiento visto.** Si un guardia tiene línea de visión al jugador dentro de su cono y a ≤ 25 m en el momento de lanzar, el ruido se atribuye a **la posición del jugador**, no al impacto.
3. **Recoge la moneda.** El guardia que llega al punto se guarda la moneda, que suelta al caer. Así la distracción no se repite sin coste.
4. Romper lámparas (S-AC-11).
5. Muerte silenciosa a la cabeza y aturdimiento por casco (S-AC-10).
6. Desarme por sorpresa (S-AC-12).
7. **Subida silenciosa con tapas** (S-AC-13), frente a la moneda del salto, que se oye a 10 m.
8. Monedas envueltas en tela (C).
9. Un cadáver con una moneda clavada indica de dónde vino el tiro (C; la fuente de TLOU2 está sin verificar). También la alarma que se propaga de guardia en guardia (C).

**Prioridad y coste.** 1, 2, 4 y 5: A. 3, 6 y 7: B. 8 y 9: C. Coste: el anillo es una malla plana sin sombreado (0,05–0,1 ms de GPU, estimado); las comprobaciones de IA son despreciables.

### 7. Densidad de metal: tapas para subir en silencio, puestas con intención

**Hoy.** Hay 2344 anclas fijas en Luthadel: 826 farolas, 417 remates y 217 sombreretes, entre otras (`luthadel_district.gd:176-178`, sonda `probe_city`). De pie en la calle, se ven de media 2,5 anclas a < 35 m. El **15,7 %** de los puntos de calle no ve ninguna. En el **100 %** no hay metal en el cono de 35° bajo el pecho, y a 8 m de altura sigue sin haberlo en el **96,9 %**. Solo hay 102 anclas a ras de suelo y **ninguna tapa**. Los huecos mayores:
1. 30 000 m² en el Barrio noble y la Fortaleza Venture (centro (142, −315)).
2. 19 100 m² en el Barrio noble (centro (−266, −473)).
3. 7000 m² en la Ciudad vieja (centro (154, 438)).
4. Plaza del Mercado (centro (−76, 59)).
5. Suburbio skaa (centro (−288, −39)).
6. Fundiciones (centro (487, 53)).

Por barrio, la Fortaleza Venture no tiene ancla visible en el 42,5 % de sus calles, y el Canal, en el 0 %.

**Referentes y canon.** No hay fuente de la Era 1 sobre rejillas ni alcantarillas: las tapas son una **invención de diseño** legítima. Las herrerías de Luthadel sí son canon ([TFE, Goodreads p. 2](https://www.goodreads.com/notes/123224254-mistborn/120010527-joshua-gamez?page=2), verificado) y justifican más metal suelto en las Fundiciones. Los juegos que mejor guían marcan los puntos. En Spider-Man, lo que admite *zip* lleva una mira blanca ([Screen Rant](https://screenrant.com/marvels-spider-man-web-slinging-basics-guide-upgrades/), verificado). El lanzacuerdas de Syndicate frustra porque el reseñista no entiende por qué llega a chimeneas lejanas y no a un tejado cercano ([PC Gamer](https://www.pcgamer.com/assassins-creed-syndicate-review/), verificado). La crítica de que en inFAMOUS Second Son la ciudad está menos cuidada porque el movimiento sirve en todas partes viene de TechRaptor, sin verificar (403).

**Brecha.** No hay metal bajo los pies en la calle. Subir en vertical solo es posible con la moneda, que ahora hace ruido y cuesta.

**Propuesta (S-AC-13).**
- **La tapa.** Disco de hierro de 0,9 m, a ras de suelo, ancla fija (masa 10⁶, nunca se levanta), perfil ANCHOR. Empujarla no suena a moneda; solo el impulso, a 4 m.
- **Colocación.**
  - En los cruces de calle y cada 25–30 m en las calles largas.
  - 2–4 en cada plaza.
  - Al menos 1 por cada 30 × 30 m dentro de los 6 huecos medidos.
  - **A ≥ 10 m de cualquier farola**, para despegar desde la sombra.
  - A 12–20 m de cada puesto de guardia, fuera de su línea de visión directa.
  - Se dejan sin tapas a propósito los patios y jardines de las mansiones: la ciudad tiene que guiar, no regalar.
- **Objetivo medible** (repetir `probe_city`):
  - Calles sin ancla visible: del 15,7 % a ≤ 5 %.
  - Una tapa a ≤ 30 m en ≥ 95 % de los puntos de calle.
  - Cono de 35° a +8 m: del 3,1 % a ≥ 20 % en las rutas marcadas.
  - Estimación: **unas 350 tapas**.
- **Lectura.** La tapa debe verse como tal; con el Acero ardiendo, su línea azul es gruesa porque su masa es grande (S-UI-02).

**Prioridad y coste.** Tapas en los 6 huecos y junto al punto de salida: A. El resto de la ciudad: B. Coste: unas 350 dianas más (+15 % de candidatos; la puntuación es aritmética y solo los 6 mejores pagan rayo) y una MultiMesh en una llamada de dibujo. Menos de 0,05 ms.

### 8. Presentación: la moneda necesita retícula, sonido y gesto propios

**Hoy.**
- HUD: rombo, TÚ/METAL, flecha en el borde, LEJOS/TAPADO y bolsa siempre visible (`allomancy_hud.gd:298-516`).
- Líneas y Visión: hasta 10 hilos (`targeting_controller.gd:89-110`).
- Arco con el Foco y anillo de aterrizaje (`scripts/allomancy/traversal_preview.gd:1-22`).
- Tacto: clang con tono por masa (medido en B8: moneda 1,6, farola 1,23, pared 0,65), temblor, capa que se tensa y pausa de impacto de 0,06 s a ×0,15 (`scripts/allomancy/allomantic_feel.gd:146-181`).
- Cámara: patada de FOV de hasta 1,25° (`scripts/player/camera_rig.gd:66-68`).
- Pose de brazos con los clips Pistol_Aim según la altura del metal (`scripts/player/power_pose_modifier.gd:1-27`).
- **No hay sonido ni animación de lanzar.**
- La ficha F1 todavía dice «Espacio mantenido en el aire empuja el metal de debajo» y «avivar» (`allomancy_hud.gd:151`, `:154`).
- Nada de esto se ha visto en pantalla: todo se ejecutó sin pantalla.

**Referentes y canon.** En Hitman, el arco de lanzamiento «se fija» a la cabeza con un arma blanca ([manual de Feral](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/), verificado). En Spider-Man Remastered para PC, un icono fijo dice si el balanceo está alternado ([Can I Play That](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/), verificado). En The Force Unleashed, los soldados agarrados «se retuercen… se protegen la cabeza o se agarran a objetos» ([PlayStation Blog](https://blog.playstation.com/2008/09/09/star-wars-the-force-unleashed-on-playstation-platforms-next-week/), verificado). El gesto canónico de la moneda es lanzarla al aire y empujar (HoA, verificado).

**Propuesta.**
- **HUD de la travesía (Q).** Rombo con la tecla remapeada y anillo de destino (S-AC-02); «SIN METAL» en gris; se borra la etiqueta «Q · E»; se corrige la ficha F1.
- **HUD de la acción (clic).** Se ve a la vez que el de la travesía, pegado a la retícula.
  - La retícula es una moneda pequeña si el clic lanzaría una moneda, y un rombo pequeño si empujaría metal.
  - Bajo el objetivo, una etiqueta de resultado de 1–2 palabras: «MATA», «CASCO FUERA», «DERRIBA», «DESARMA», «HIERE», «REBOTA», «ROMPE», «RUIDO», «PESADO» tachado, «ANCLA · Q», «TOPE» o «LEJOS».
  - El anillo de ruido en el punto de impacto, agachado o con el Foco.
  - El contador «×97» junto a la retícula, siguiendo S-UI-04.
- **Cámara.** Ningún cambio al correr ni al pasar de la travesía a la acción. La precisión la da el Foco (cámara al hombro a 2,4 m y tiempo bala ×0,14, ya existen). La cámara no sigue a la moneda.
- **Sonido.** Nuevos: el gesto de lanzar (lanzar al aire y zumbido; los guardias lo oyen a 3 m), impactos por superficie (piedra, metal, carne, cristal), casco que salta y golpe sordo de «PESADO», que solo oye el jugador. El volumen de cada impacto debe corresponder a su radio de juego. Ya existen `coin_clink`, `steel_anchor`, `impact` y `metal_off`.
- **Animación.**
  - Jugador: muñeca hacia arriba en 0,08 s y luego el brazo extendido con la pose que ya existe.
  - Guardia: cabeza que da un latigazo (casco fuera, 0,3 s), mano hacia atrás (desarme, 0,4 s), trastabillar (0,6 s), el derribo que ya existe y la caída del muerto (1,2 s).
  - Sin ragdolls. «PESADO» no tiene animación.

**Prioridad y coste.** HUD de la acción, gesto de lanzar, sonidos de impacto y ficha F1: A. Anillo de destino pulido y reacciones del guardia: B. Coste: el HUD 2D, los sonidos y los clips nuevos sobre esqueletos que ya existen son despreciables (estimado).

### 9. Controles: una lista de objetivos por entrada

> **Revisión del 2026-12-09:** el director aprobó E-2. La regla «el metal se empuja; la carne recibe moneda» de esta sección queda en revisión: ver el **anexo** al final («Empujar o lanzar moneda con el clic izquierdo»).

**Hoy.**
- Acero: clic izquierdo, Q y botón lateral 1, todos en la misma acción `steel_push`. Hierro: clic derecho, E y botón lateral 2, en `iron_pull`. Correr: Shift (`input_setup.gd:10`, `:23-30`).
- Medido: Shift + clic izquierdo dispara `steel_push` y Shift + clic derecho, `iron_pull`.
- Ctrl es el Foco con Acero o Hierro elegidos y avivar con otro metal (`scripts/metals/allomancy_router.gd:9-17`, `:257-269`).
- Rueda: ciclo. Botón central: fijar. X: borrar. V: Visión. Espacio×2: moneda (ventana de 0,42 s).
- No hay ninguna entrada de mando definida.
- Cada metal ya lleva un perfil: `ANCHOR`, `SMALL_OBJECT`, `CHARACTER`, `PROJECTILE` o `DECORATIVE` (`scripts/allomancy/targetable.gd:28`). Lo asignan la ciudad (anclas, `scripts/city/luthadel_architecture_library.gd:180`; la diana de cada farola está en el farol, `:343`), los guardias (coraza `CHARACTER`, `scripts/ai/guard.gd:157`), las monedas (`PROJECTILE`, `scripts/allomancy/coin.gd:119`) y el resto (`scripts/main.gd:585-593`). Hoy el perfil solo pesa en la puntuación y en la Visión (`targeting_controller.gd:497`, `:599`, `:903`). No decide qué entrada puede elegir qué metal.

**Referentes.**
- **El modificador de perfil alto.** En AC1 iba en el clic derecho y cambiaba a la vez el verbo y el ruido: el asesinato vistoso «seguro que atrae a los guardias» ([GamePressure](https://gamepressure.com/assassinscreedpc/controls/z31198), verificado). En Odyssey, **Shift + clic izquierdo es el ataque fuerte** ([Shacknews](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey), verificado). En Black Flag Resynced, Shift es a la vez esprintar y apuntar el cañón giratorio ([Shacknews](https://www.shacknews.com/article/149927/assassins-creed-black-flag-resynced-controls), verificado).
- **Las quejas** son por mantener el modificador sin opción de alternar en el menú ([Quarter To Three](https://forum.quartertothree.com/t/assassins-creed-2-the-pc-edition/57941?page=3), verificado; [Steam AC IV](https://steamcommunity.com/app/242050/discussions/0/666827315642338195), verificado) y por la tecla que hace dos cosas y el juego elige la equivocada ([Shadow of War](https://steamcommunity.com/app/356190/discussions/0/3148556875508123001/), verificado).
- **Accesibilidad.** Las pautas de Xbox piden evitar pulsaciones simultáneas obligatorias, ofrecer alternar en lo que se mantiene mucho (esprintar) y permitir remapeo completo por acción, con avisos que enseñen la tecla remapeada ([XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107), verificado).
- **Separar la intención entre entradas** (el candidato E-2 del director). Cinco referentes lo hacen, cada uno a su manera:
  - **Spider-Man.** El balanceo tiene su propia entrada mantenida (Shift en PC, R2 en mando) con ancla automática ([Can I Play That](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/), verificado; [Newsweek](https://www.newsweek.com/entertainment/video-games/spiderman-ps4-beginners-guide-tips-tricks-1110064), verificado). Lanzar objetos del entorno va en otra (L1 + R1). Durante el desarrollo, Insomniac sacó el *zip* a pared del botón que compartía con los saltos a puntos (L2 + R2) para que su selección no chocara ([GDC 2019, PDF](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf), verificado). Es el precedente más directo: separar las categorías de objetivo por entrada quita elecciones equivocadas.
  - **Control.** Lanzar es combate con retícula, y el objeto lo elige el juego; va en E (RB mantenido en mando). Esquivar, que es movimiento, va en Ctrl (B). Escudo, lanzar y apuntar se pueden alternar en vez de mantener ([ShortcutPosters](https://shortcutposters.com/games/control/), verificado; [GameAccess](https://gameaccess.info/control-controls-walkthrough-video/), verificado).
  - **Batman: Arkham Knight.** Tirar de uno mismo (gancho) y tirar de un enemigo (batgarra) son artilugios distintos en entradas distintas: batgarra rápida con LT + Y, batarang con un toque de LT ([GottaBeMobile](https://www.gottabemobile.com/every-batman-arkham-knight-gadget-how-to-use-it/), verificado). La tecla del gancho de movimiento no sale en ninguna fuente leída (sin verificar).
  - **Dishonored.** Clic izquierdo = arma de la mano derecha. Clic derecho = poder de la mano izquierda, que puede ser Blink (mantener y soltar) u otro poder elegido con la rueda o con 1-0 ([manual de Steam](https://store.steampowered.com/manual/205100), verificado). Separa por mano, no por intención: Blink comparte botón con los poderes de combate y el jugador los cambia a mano.
  - **Jedi: Survivor.** Separa por polaridad (empujar RT o 2, atraer LT o 3), no por intención: las dos actúan sobre enemigos y entorno. El Foco va en Ctrl o RB ([EA ABLE](https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller), verificado). No le hace falta más, porque el empujón no mueve al Jedi: no tiene el choque entre moverse y atacar que tiene el Acero.
  - **Hitman.** Mantener el clic derecho para apuntar (arco blanco que se fija a la cabeza) y clic izquierdo para lanzar ([manual de Feral](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/), verificado). En E-2 el clic derecho es del Hierro, así que «ver antes de lanzar» lo da el Foco.

**Tres esquemas para el director.**
- **E-0**, el de `00_DECISIONES.md`: Shift + clic izquierdo lanza una moneda y Shift + clic derecho atrae a un enemigo. Sin Shift, todo sigue como hoy.
- **E-1**, E-0 corregido por este informe (perfil alto): Shift declara la intención y solo cambia los clics; cada perfil tiene su lista de objetivos.
- **E-2**, el candidato del director del 2026-12-09: Q/E = Acero y Hierro para moverse (**travesía**); clics = Acero y Hierro para combate y entorno (**acción**). Shift solo corre.

| Criterio | Hoy | E-0: Shift + clic | E-1: perfil alto | E-2: travesía / acción |
|---|---|---|---|---|
| Quién declara la intención | Nadie: el sistema adivina, igual para Q y para el clic | El jugador, con Shift, solo para la moneda | El jugador, con Shift, para todos los clics | La entrada misma |
| ¿Se cruzan las listas de objetivos? | Sí: un guardia ligero bajo la retícula gana a la intención | Sí, sin Shift | No, si Shift se usa como se pretende | No, por construcción |
| Pulsaciones simultáneas | Ninguna | Shift + clic por moneda | Shift + clic por acción | Ninguna |
| Clic mientras se corre | Mueve | Lanza moneda | Lanza moneda o empuja a alguien | Igual que sin correr |
| Mano de sigilo y combate | — | Acorde con Shift | Acorde con Shift | Clics: la mano precisa |
| Mano del movimiento | Ratón y Q | Ratón y Q | Ratón y Q | Q/E y botones laterales (o los clics, con un preajuste) |
| Mando | Sin definir | Modificador + gatillo | LB mantenido + gatillo | Gatillos = acción; bumpers = travesía |
| Coste de implementarlo | — | Bajo | Medio: modificador con coincidencia exacta y acción nueva en Shift | Bajo: los perfiles ya existen; dos acciones nuevas |
| Lo que se pierde | — | — | — | Volar con el clic por defecto |

**Efecto en la métrica fija.** Un objetivo no deseado tiene tres orígenes:
1. **Cruce de lista.** El jugador quería moverse y el sistema empuja a un guardia o rompe una lámpara, o al revés.
2. **Ancla equivocada** dentro de la travesía.
3. **Fallo de retícula** en la acción.

Hoy existen los tres. Un guardia ligero bajo la retícula gana a la intención (regla 2 de §1), y en una pulsación rápida la elección coincide con la retícula solo el 50 % de las veces. E-0 deja el origen 1 igual cuando no se pulsa Shift. E-1 lo quita cuando el jugador usa Shift como se pretende, pero **crea un origen nuevo**: Shift también es correr, así que todo clic izquierdo mientras se corre deja de moverte y lanza una moneda o empuja a alguien. E-2 quita el origen 1 **por construcción**. Cada lista va en su propia entrada, y un metal está en una sola lista en cada instante, porque lo decide la regla binaria de quién se mueve. E-2 también acota el origen 3: la acción solo hace lo que dice la etiqueta de la retícula. Queda el origen 2, que es lo que atacan el anillo de destino y el umbral de M-B. **Ninguna de estas diferencias está medida.** El registro por pulsación debe guardar el origen de cada error para poder compararlas.

**Ergonomía y accesibilidad.** E-2 no pide dos teclas a la vez para nada, como piden las pautas de Xbox ([XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107), verificado); E-0 y E-1 piden Shift mantenido para cada moneda. E-2 pone el sigilo y el combate, las prioridades 1 y 2, en los clics, que es la mano precisa. El movimiento pasa a la mano izquierda, y ese es su riesgo. Q se pulsa con el anular, el mismo dedo que A, y el empuje de travesía se mantiene hasta 0,8 s: empujar con Q mientras se va a la izquierda es incómodo (inferencia, sin probar). Hay dos remedios:
- Los **botones laterales del ratón son travesía por defecto**. Ya están en `steel_push` e `iron_pull` (`input_setup.gd:25-26`).
- Un preajuste en Opciones, **«Travesía en los clics»**, intercambia los dos pares. Las listas van con la acción y no con la tecla, así que el intercambio no rompe nada.

Hay además un coste de costumbre: en el build actual se vuela con el clic izquierdo (Pass 22), y con E-2 ese clic lanza monedas. Por eso un clic sobre un ancla no lanza nada y lo dice («ANCLA · Q»).

**Mando: gatillos para la acción, bumpers para la travesía.** E-2 necesita cuatro entradas de Acero y Hierro sin modificador.
- **Gatillos para la acción** (RT Acero, LT Hierro). Es la convención de Jedi: Survivor (empujar RT, atraer LT; EA ABLE, verificado) y de los disparos de Control (RT). La acción es un disparo apuntado con el stick derecho.
- **Bumpers para la travesía** (RB Acero, LB Hierro). La travesía son pulsaciones encadenadas y mantenidas hasta 0,8 s, como Lanzar (RB mantenido) y Escudo (LB mantenido) en Control (GameAccess, verificado). Spider-Man pone el balanceo en R2, pero el balanceo es largo y continuo; la travesía del Acero son golpes cortos.
- Con los bumpers ocupados, el Foco pasa a **R3** (mantener o alternar) y fijar pasa a la cruceta arriba.
- En mando, la acción necesita ayuda al apuntado: imán de 0,07 de pantalla a piezas y cristales, y cámara un 30 % más lenta sobre un objetivo de acción, como la «stickiness» de Control (GameAccess, verificado).

Todo el mando está sin probar y lo cierra el informe de controles.

**Casos límite.**
1. **La coraza de un guardia como ancla de travesía.** No existe en E-2: la lista de Q/E excluye `CHARACTER`. Encaja con la decisión del director (empujar a un guardia más pesado no hace nada) y con R3 de §4 (un empujón a un guardia nunca te mueve). Se pierde la lectura canónica de que, si el guardia pesa más, el que sale despedido eres tú (TFE); también se pierde en E-1, por la regla del director. La única excepción posible es «Aplastar» (R5 de §4, opcional).
2. **Una farola: volar o romperla.** La misma farola tiene dos usos en dos entradas. Q sobre el farol metálico = ancla y vuelo; nunca la rompe. Clic izquierdo con la retícula en el cristal = moneda que la rompe (S-AC-11); nunca te lanza. El HUD lo dice con «Q» en el rombo y «ROMPE» en la retícula. En E-1 lo decide Shift, así que con Shift mantenido para correr un clic sobre la farola la rompe sin querer.
3. **Una moneda en el suelo.** La moneda del Espacio×2, y cualquier objeto suelto dentro del cono de 35° bajo los pies (≤ 22 m) o bloqueado contra una superficie en la dirección del empuje, es de la travesía: te movería a ti. Un objeto suelto que sí se movería es de la acción.
4. **Los clics nunca mueven al jugador.** Si el objeto de acción está bloqueado (pegado a un muro), el clic no hace nada y la retícula dice «TOPE»; no hay retroceso. El tutorial se resume en una frase: «Q te mueve a ti; el clic mueve lo demás».
5. **Clic sobre un ancla.** No lanza moneda; la retícula dice «ANCLA · Q», con la tecla remapeada.
6. **Clic sin nada a ≤ 35 m** (cielo, vacío). No hace nada; dice «LEJOS» y no gasta moneda.
7. **Clic sobre un guardia.** Sobre su metal (casco, arma, farol): empujón directo a la pieza (S-AC-12). Sobre la carne: moneda a esa zona (S-AC-10). Sobre la coraza de un guardia más pesado que tú: «PESADO» y nada. Es la regla de E-1 («el metal se empuja; la carne recibe moneda»), pero sin Shift.
8. **Hierro.** Clic derecho sobre un guardia = atraer por pieza; sobre una moneda suelta = recuperarla (P08). E = tirar de anclas para moverse. Lo cierra el informe de Hierro.
9. **Travesía y acción a la vez** (volar con Q mantenida y lanzar con el clic): permitido. No es un acorde obligatorio y son dos verbos distintos. La rebaja al 60 % solo existe entre Acero y Hierro, y Q + E se retira.

**Coste de implementarlo.** Es bajo, y menor que el de E-1:
1. `input_setup.gd`: `steel_push` e `iron_pull` se quedan con Q, E y los botones laterales (travesía), así que no se rompe nada que ya las lea. Se crean `steel_act` (clic izquierdo) e `iron_act` (clic derecho). Desaparecen `perfil_alto`, `steel_offense` y la coincidencia exacta de Shift que pedía E-1.
2. `targeting_controller.gd`: un filtro por lista al recoger candidatos, con los perfiles que ya existen y la regla de quién se mueve. Cada lista es más corta que la de hoy, así que la CPU baja o se queda igual.
3. La acción usa la selección por retícula que ya existe (regla 2 de §1, radio 0,07), sin intención ni histéresis.
4. HUD: dos marcadores 2D a la vez.
5. Tutorial: el paso del lingote (`scripts/tutorial/tutorial_course.gd:385`, «empújalo con {Q}») pasa al clic.
6. Pruebas: las que empujan a un guardia con `steel_push` (GM2–GM4 de `guard_metal_playtest`) pasan a `steel_act`.

GPU: 0.

**Recomendación: E-2 por defecto, si el director lo aprueba.** Sustituiría a «Shift + clic» de `00_DECISIONES.md`. E-2 gana en los cuatro ejes que importan:
- Quita por construcción el cruce de listas, que E-1 solo quita si el jugador acierta con Shift.
- No pide dos teclas a la vez.
- Deja Shift para correr y elimina el clic mientras se corre, el mayor riesgo de E-1.
- Pone las dos primeras prioridades en la mano precisa.

Además es más barato. Tiene cuatro condiciones: botones laterales = travesía por defecto; preajuste «Travesía en los clics»; los clics nunca mueven al jugador; un clic sobre un ancla no gasta moneda. Una prueba con personas debe confirmar dos cosas: el choque del anular entre Q y A, y cuántas monedas se lanzan por costumbre. E-1 queda como alternativa si el director prefiere mantener Shift + clic. E-0 tal cual no se recomienda, porque sin Shift conserva el solapamiento de hoy.

**Propuesta (S-AC-09, con E-2).**

| Acción | Teclado y ratón | Mando (a probar) | Lista de objetivos | Selección |
|---|---|---|---|---|
| Acero de travesía (`steel_push`) | Q, botón lateral 1 | RB | Anclas, y metal que te movería (moneda o tapa bajo los pies, objeto bloqueado) | Intención, M-B (puede elegir detrás) |
| Hierro de travesía (`iron_pull`) | E, botón lateral 2 | LB | Informe de Hierro | M-B |
| Acero de acción (`steel_act`) | Clic izq. | RT | Metal de personas, objetos sueltos que se moverían, cristales de lámpara; si no hay ninguno, moneda al punto de la retícula | Retícula (radio 0,07; imán 0,03 a cabezas y cristales) |
| Hierro de acción (`iron_act`) | Clic der. | LT | Metal de personas, monedas y objetos sueltos (informe de Hierro) | Retícula |
| Correr | Shift (mantener o alternar) | L3 | — | — |
| Foco | Ctrl (mantener o alternar) | R3 | Con el Foco, la retícula manda también en la travesía | — |
| Moneda bajo los pies | Espacio×2 | A ×2 | — | — |
| Ciclo / fijar / borrar | Rueda / botón central / X | Cruceta izq. y der. / cruceta arriba / — | Solo travesía | — |

Reglas:
1. Cada acción tiene su lista. Un metal está en una sola lista en cada instante, según la regla de quién se mueve.
2. Los clics nunca mueven al jugador.
3. Clic sobre un ancla: «ANCLA · Q», sin efecto y sin gastar moneda.
4. El HUD enseña siempre la tecla remapeada.
5. Preajuste «Travesía en los clics», que intercambia los dos pares.
6. Q + E a la vez: desactivado. Travesía y acción a la vez: permitido.
7. Ningún verbo pide dos teclas a la vez; lo que se mantiene (Foco, correr) tiene opción de alternar.

**Alternativa E-1, si se mantiene Shift + clic.** Shift mantenido = perfil alto, con dos acciones distintas, `perfil_alto` y `sprint`, que comparten el valor por defecto. Shift solo cambia los clics. Sin Shift, el clic izquierdo y Q son travesía. Con Shift, el clic izquierdo es la acción, con las mismas listas y reglas que E-2, y el clic derecho es el Hierro de acción. El evento de clic izquierdo de `steel_push` no debe dispararse con Shift (coincidencia exacta o leer `shift_pressed`), y se crea `steel_offense`. Si correr se alterna, `sprint` pasa a Bloq Mayús. En mando: RT/LT con LB mantenido como modificador. Su riesgo principal es el clic mientras se corre.

**Prioridad y coste.** Listas por entrada, «los clics no te mueven», etiquetas «ANCLA · Q», «TOPE» y «LEJOS», y el paso del tutorial: A. Preajuste, mando y ayuda al apuntado en mando: B. Coste: 0 en GPU; en CPU, igual o menor que hoy (estimado).

## Tres decisiones delegadas: 60 kg, Q + E fuera, una lista por entrada

**Peso de la protagonista: 60 kg (decisión).** El canon pide una protagonista ligera. Vin tiene 16 años, se ve «scrawny» en el espejo ([TFE, Goodreads p. 2](https://www.goodreads.com/notes/123224254-mistborn/120010527-joshua-gamez?page=2), verificado) y pierde el duelo del *clip* contra Kelsier porque «her smaller size and weight put her at a disadvantage» ([Shire Post, producto con licencia](https://www.shirepost.com/products/era1-vins-clip), verificado). Ninguna fuente legible da su peso: los 50 kg de un perfil de fans y el «Kelsier pesa casi el doble» de la Coppermind están sin verificar (403).

Se descartan las alternativas:
- **75 kg** (hoy). El guardia de 70 kg sale volando con cada empujón. Es lo contrario de la regla del director y del canon, y alimenta el arrastre que el director critica.
- **50 kg**. Obligaría a que los enemigos sin armadura pesaran menos de 50 kg para poder empujar a alguien.

Con **60 kg**, el umbral cae justo en la coraza. **Quien lleva coraza pesa más que tú y no le pasa nada; quien no la lleva, sí**. Es una regla que se lee de un vistazo, como la complexión de los Purge Troopers o el tope de 250 de Half-Life 2. Así el Acero contra soldados queda en piezas, sorpresa, bordes y monedas: el sigilo primero. Se implementa con `gameplay_mass = 60` y `HERO_STRENGTH = 2,08`, para que el vuelo no cambie.

**Q + E a la vez: sobra (decisión).** Hoy cada poder baja al 60 % mientras el otro sujeta metal (`steel_controller.gd:96-98`, `iron_controller.gd:255`). No se midió con números. El canon tiene un uso real: anclarse tirando de un metal fijo mientras se empuja. El Inquisidor «stabilized himself by Pulling on koloss weapons» ([HoA, cap. 3](https://www.brandonsanderson.com/blogs/blog/mistborn-3-chapter-three), verificado). Pero en el juego ese anclaje ya lo dan el suelo bajo los pies y la regla «un empujón a un guardia nunca te mueve».

En sigilo y combate, Q + E no aporta ningún verbo que no exista ya. En cambio, duplica las ocasiones de objetivo no deseado, porque son dos objetivos a la vez. Además pide una pulsación simultánea, que las pautas de Xbox piden evitar ([XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107), verificado). Cuando un referente lo tiene como verbo propio (el «wrenching pull» de Jedi: Survivor), en PC le da una tecla aparte, y que no se pueda remapear genera quejas ([Steam](https://steamcommunity.com/app/1774580/discussions/0/755052476150885916/), verificado).

Se pone `allow_simultaneous_push_pull = false`: la última tecla pulsada manda, como ya ocurre sin la opción. Se borra la etiqueta «Q · E». Solo se recupera si aparece un verbo único, con tecla propia remapeable y acorde en mando.

**Controles contextuales del Acero: una lista de objetivos por entrada (recomendación: E-2; la aprueba el director).** Se compararon cinco recetas:
- **Mantener el clic derecho para apuntar y el izquierdo para lanzar**, como Hitman. Le quita el clic derecho al Hierro.
- **Tecla directa para la moneda**, como los atajos 1-0 de Dishonored o Arkham. Funciona, pero gasta una tecla en un solo verbo y deja sin resolver el choque entre moverse y empujar a alguien.
- **Una tecla con prioridades ocultas.** Es la fuente principal de quejas.
- **El modificador de perfil alto** de Assassin's Creed (E-1). Separa la intención, pero con un acorde y compartiendo Shift con correr.
- **Una lista por entrada** (E-2, el candidato del director): Q/E para moverse, clics para actuar.

Gana **E-2** (§9). El contexto queda solo dentro de la acción, y es una regla física, no una prioridad oculta: **metal = empujón; carne o cristal = moneda**. Además, empujar el casco y darle una moneda llevan casi al mismo resultado, así que equivocarse cuesta poco. Si el director prefiere mantener Shift + clic, E-1 es la mejor versión de ese esquema.

## Cambios a la biblia, código a código

Cada entrada dice **qué hacer** y el **texto exacto** que se pega. «AMPLIAR» añade el bloque al final del código; «CAMBIAR» sustituye el código entero (o la frase indicada); «BORRAR» lo quita; «NUEVO» lo crea.

### 00_INDICE.md

**CAMBIAR** la fila de referencias de la tabla de nomenclatura, y **NUEVO** una fila al final de la tabla:
```markdown
| **R01–R34** | Referencias: juegos que hacen bien (o mal) algo que queremos | `03_REFERENCIAS.md` |
| **INV** | Investigación por metal y controles. Manda sobre esta biblia donde difiera, hasta que se integre aquí | `docs/INVESTIGACION/` |
```

### 02_PILARES.md

**P01 — AMPLIAR:**
```markdown
**Ampliación (Acero, 2026-12-09).** En la travesía (Q, botón lateral 1) el objetivo de Acero lo elige la
intención (rumbo WASD relativo a la cámara, elevación fija), porque el metal que te lleva adelante suele
estar detrás o debajo; la cámara solo corrige cuando la retícula está sobre un metal (Q · ESTE) o con el
Foco. En la acción (clic izq.) manda la retícula. La dirección de la fuerza es siempre la línea centro–metal.
```

**P04 — AMPLIAR** (y BORRAR de la biblia cualquier ponderación fija 40/30/20/10):
```markdown
**Ampliación (2026-12-09).** (1) Mejor ningún objetivo que uno malo: si ningún metal pasa el umbral, Acero no
hace nada y el HUD dice «SIN METAL» (R01). (2) Se enseña el resultado, no solo el metal: anillo de destino
del empuje previsto antes de pulsar. (3) Cada entrada tiene su lista de objetivos y nunca la cruza
(S-AC-09). La fórmula vigente está en S-AC-02.
```

**P08 — AMPLIAR:**
```markdown
**Monedas (2026-12-09).** Se empieza con 100. Cada moneda lanzada o soltada con Espacio×2 se descuenta en el
momento, con el contador visible («−1»). Ninguna vuelve sola a la bolsa: se recupera al pisarla, al tocarla
o al tirar de ella con Hierro. Recuperarla no es una mecánica de sigilo.
```

**P09 — AMPLIAR** (la línea de Peltre sobre el arrastre queda anulada por `00_DECISIONES.md`; la corrige el informe de Peltre):
```markdown
Acero: moverse y herir con monedas ↔ las monedas hacen ruido y se quedan en el mundo (canon, HoA); contrapoder:
corazas que pesan más que tú, cascos y escudos, Matanieblas sin metal, Inquisidores que paran monedas.
```

**P11 — CAMBIAR** el paréntesis de la regla por:
```markdown
(moneda bajo los pies = salto; moneda lanzada = disparo; empujar el casco o el arma de un guardia desprevenido
= casco fuera o desarme; empujar a un guardia más ligero que tú = derribo; a uno más pesado, nada)
```

**P12 — CAMBIAR** el párrafo «Canon de control» por:
```markdown
**Canon de control:** Acero/Hierro empujan/tiran **en línea recta** de metal. Se mueve el más ligero; si el
objeto choca con algo más pesado (suelo, muro), te mueves tú; con pesos parecidos, los dos (TFE). Lo que una
persona lleva o sujeta pesa lo que ella, salvo que esté desprevenida (HoA). El metal clavado en un cuerpo no
se puede empujar ni tirar (TFE; según el autor, solo seres como el Lord Legislador lo logran). La caída de
la fuerza con la distancia es decisión de diseño, no canon. Las farolas como anclas son canon de la Era 2
llevado a Luthadel (canon doblegado); las tapas de alcantarilla son invención de diseño. Zinc/Latón avivan o
aplacan emociones; **no dan órdenes**.
```

### 04_ACERO_HIERRO.md

**Cabecera — CAMBIAR** la línea de referencias:
```markdown
Pilares: P01, P02, P03, P04, P07, P08, P09, P11. Referencias: R01–R10, R13, R14, R30–R34.
Física del vuelo: `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` (sus valores están integrados abajo).
```

**S-AC-01 — CAMBIAR:**
```markdown
## S-AC-01 — Física canónica, por golpes, sin volante de cámara
- Fuerza en la línea pecho-del-alomántico ↔ metal. Acero aleja, Hierro acerca. La cámara solo selecciona.
- Cada acción que te mueve es un **golpe**: Q pone tu velocidad en la línea del metal a 15 m/s × alcance,
  anula lo que llevabas en contra, empuja después al 70 % hasta 0,25 s y se agota a 0,8 s. Tope de un golpe
  30 m/s; velocidad total 34 m/s. Gravedad completa en vuelo (15 m/s²).
- Alcance: 35 m para empezar, 42 m para mantener; `range_factor` = 1,0 a 0 m, 0,80 a 10 m, 0,42 a 35 m y
  cae suave a 0 a 42 m (decisión de diseño: un corte seco se siente a tirones, R13).
- Quién se mueve: si la masa del metal (más lo que lo bloquea a ≤ 2 m) ≥ la tuya, te mueves tú; si no, el
  metal. **La protagonista pesa 60 kg** (`HERO_STRENGTH` 2,08 para conservar la aceleración).
- **Guardias:** un empujón a un guardia nunca mueve al jugador (S-AC-12).
- Subir = empujar algo que está debajo; nunca mirar al cielo.
```

**S-AC-02 — CAMBIAR:**
```markdown
## S-AC-02 — Selección de objetivo visible (P04): modo híbrido
- Travesía (Q, botón lateral 1): solo metales que te mueven. Orden: fijado/rueda (≤ 35 m) → Q · ESTE (retícula
  quieta 0,05 s sobre un metal pesado, radio 0,07) → ranking por intención: smoothstep(alineación)² ×
  alcance × (1 + 0,15 × peso de perfil); se descartan los que se apartan > 45° de la intención y los de
  utilidad < 0,25 → histéresis del 25 % → en el aire, metal en el cono de 35° bajo los pies (≤ 22 m).
- Acción (clic izq.): manda la retícula (S-AC-09, S-AC-10).
- Antes de pulsar: rombo sobre el metal (flecha en el borde si está fuera de pantalla) + **anillo de destino**
  del empuje previsto (colores de S-CAM-06, alfa 0,35). Sin candidato: «SIN METAL» en gris.
- Mantener fija el objetivo hasta soltar. Rueda entre los 3 mejores (caduca a 3 s). Con el Foco, la retícula
  gana siempre.
- Opciones (solo travesía): «Apuntado del Acero: Asistido (por defecto) / Al soltar / Retícula».
- Objetivo no deseado: empuje corregido o cancelado en ≤ 1 s, empuje a > 60° de la intención al pulsar, o
  impacto en algo distinto de lo marcado. Se registra cada pulsación (candidatos y puntuaciones).
```

**S-AC-03 — CAMBIAR:**
```markdown
## S-AC-03 — Previsualización de resultado
Siempre que hay candidato: línea azul fina al metal + anillo de destino (S-AC-02). Con el Foco: arco de
trayectoria completo (supone 0,6 s de empuje). En la acción: etiqueta de resultado y anillo de ruido
(S-AC-10, S-AC-14).
```

**S-AC-04 — CAMBIAR** (se BORRA «Empujar abajo» con Espacio mantenido):
```markdown
## S-AC-04 — Moneda bajo los pies (Espacio×2)
- Segunda pulsación de Espacio en ≤ 0,42 s, solo en el aire. Una sola pulsación nunca suelta moneda.
- Desde un salto: golpe de 21 m/s × alcance hacia arriba (+7 m/s horizontales con WASD). Más tarde en el
  aire: rebote de 15 m/s conservando lo horizontal. En los 0,35 s antes de un aterrizaje que dolería:
  aterrizaje con moneda (caída a 5 m/s, sin daño 1,5 s).
- Mantener Espacio da un apoyo del 70 % del peso que se apaga en 1 s; soltar mientras subes duplica la gravedad.
- La moneda sale del pecho hacia abajo (≤ 25° con WASD) hasta 35 m; si no toca nada, no se gasta.
  **Cuesta 1 moneda, se queda en el mundo y suena a 10 m.**
- Una tapa o placa debajo (cono de 35°, ≤ 22 m) la elige Q por intención: subida silenciosa y gratis.
```

**S-AC-05 — CAMBIAR:**
```markdown
## S-AC-05 — Monedas (recurso)
- 100 al empezar, finitas. Contador «MONEDAS n» siempre visible; «−1» al gastar; también junto a la
  retícula cuando el clic lanzaría una moneda.
- Se gastan al lanzarlas (S-AC-10) o con Espacio×2 (S-AC-04). Se recuperan al pisarlas (0,82 m), al tocarlas
  o al tirar de ellas con Hierro. Nunca vuelven solas.
- Un guardia que va a investigar una moneda se la guarda; la suelta al caer. Cada guardia lleva 5 monedas.
- Máximo 64 monedas sueltas en el mundo; por encima, la más antigua se pierde.
```

**S-AC-06 — CAMBIAR** (se BORRAN Empujón lateral y Freno de capa; Picado de Hierro pasa a S-HI y Golpe en picado a S-PE):
```markdown
## S-AC-06 — Verbos aéreos del Acero (P02)
| Verbo | Entrada | Efecto |
|---|---|---|
| Cambiar ancla | Q mantenida (engancha al empezar a caer) o pulsación nueva | Golpe en la línea del nuevo metal |
| Rebote con moneda | Espacio×2 en el aire | +15 m/s × alcance hacia arriba; 1 moneda; ruido 10 m |
| Aterrizaje con moneda | Espacio×2 ≤ 0,35 s antes de un golpe que duele | Caída a 5 m/s, sin daño |
| Tapa o placa debajo | Q por intención | Subida silenciosa, sin gastar moneda |
| Trípode | Q mantenida ≥ 0,25 s con metal debajo y 2 alrededor | Subida recta |
| Disparo | Clic izq. (acción) | Moneda (S-AC-10) |
| Aplastar (opcional) | Clic izq. sobre un guardia debajo | S-AC-12 R5 |
Regla: en cualquier tramo aéreo > 1,5 s debe haber al menos un verbo con objetivo válido (P06).
```

**S-AC-07 — CAMBIAR:**
```markdown
## S-AC-07 — Combate con Acero (P11)
Monedas con daño por zona (S-AC-10) y empujones a piezas según masa y sorpresa (S-AC-12). Abrir la guardia
de un escudo y atraer enemigos por pieza son del Hierro de acción (clic der.). El metal que atraviesa un
cuerpo no responde.
```

**S-AC-08 — AMPLIAR:**
```markdown
Moneda lanzada: gesto de lanzar al aire y empujar (0,08 s), zumbido, impacto por superficie (piedra, metal,
carne, cristal), latigazo de cabeza si salta el casco. «PESADO»: golpe sordo que solo oye el jugador. Sin
ragdolls: reacciones animadas (casco 0,3 s, desarme 0,4 s, trastabillar 0,6 s, muerte 1,2 s).
```

**S-AC-09 — NUEVO:**
```markdown
## S-AC-09 — Entradas del Acero: travesía y acción (esquema E-2, pendiente de que lo apruebe el director)
- **Travesía** (`steel_push`: Q, botón lateral 1; mando RB): solo metales que te moverían a ti: anclas
  (perfil ANCHOR) y monedas, tapas u objetos bajo los pies (cono de 35°, ≤ 22 m) o bloqueados en la
  dirección del empuje. Nunca personas ni cristales. Selección por intención (S-AC-02).
- **Acción** (`steel_act`: clic izq.; mando RT): metal de personas (CHARACTER), objetos sueltos que se
  moverían (PROJECTILE, SMALL_OBJECT) y cristales de lámpara. Manda la retícula (radio 0,07; imán 0,03 a
  cabezas y cristales). Sobre **metal de un enemigo = empujón directo** (S-AC-12); sobre **carne, cristal
  o superficie = moneda** (S-AC-10).
- Un metal está en una sola lista en cada instante: lo decide la regla de quién se mueve (S-AC-01).
- **Los clics nunca mueven al jugador.** Objeto bloqueado: «TOPE», sin efecto. Clic sobre un ancla:
  «ANCLA · Q», sin moneda. Nada a ≤ 35 m: «LEJOS», sin moneda.
- Hierro, igual: travesía con E, botón lateral 2 o LB; acción con clic der. o LT (informe de Hierro).
- Shift = correr (mantener o alternar). Ctrl = Foco (mantener o alternar; mando R3); con él, la retícula
  manda también en la travesía. Ningún verbo pide dos teclas a la vez. Q + E a la vez: desactivado.
  Travesía y acción a la vez (volar con Q y lanzar con el clic): permitido.
- Mando (a probar): RT/LT acción, RB/LB travesía, A ×2 moneda bajo los pies, R3 Foco, cruceta arriba
  fijar, cruceta izq. y der. ciclo, L3 correr. Ayuda al apuntado de la acción: imán 0,07 y cámara un 30 %
  más lenta sobre el objetivo.
- Opciones: preajuste «Travesía en los clics», que intercambia los dos pares (las listas van con la
  acción, no con la tecla). El HUD enseña siempre la tecla remapeada.
- Alternativa E-1 (si el director mantiene Shift + clic): acción `perfil_alto` en Shift, distinta de
  `sprint`; Shift solo cambia los clics; Shift + clic izq. = acción; clic izq. sin Shift y Q = travesía.
```

**S-AC-10 — NUEVO:**
```markdown
## S-AC-10 — Moneda lanzada
- Línea recta a 60 m/s, alcance 35 m (más lejos: «LEJOS», no sale). Imán de 0,03 de pantalla a cabezas y
  cristales. Sale ≤ 0,08 s tras pulsar el clic izq. (acción).
- Vida del guardia humano 100; daño 40 (≤ 15 m) → 30 (35 m). Cabeza descubierta ×4 = muerte silenciosa
  (ruido del cuerpo 6 m). Casco: salta, aturdido 2,0 s; otra moneda a la cabeza mata. Torso sin coraza ×1
  (trastabilla 0,6 s y grita). Coraza o escudo ×0 (rebota; la coraza hace trastabillar 0,3 s). Brazo ×0,5
  (mano armada: suelta el arma). Pierna ×0,75 y cae 1,5 s.
- Cadáver: se queda; un guardia que lo ve (≤ 20 m con luz, ≤ 8 m a oscuras) da la alarma (42 m).
- Ruido del impacto: piedra/teja 12 m, metal 18 m, madera/tela/carne 6 m, cristal 15 m; gesto 3 m.
- Desbloqueables: puñado (se elige en la rueda de metales: 5 monedas, abanico 8°), monedas envueltas en
  tela (ruido ×0,4).
```

**S-AC-11 — NUEVO:**
```markdown
## S-AC-11 — Lámparas
- El cristal de farolas y faroles de pared es objetivo de la acción (clic izq.: una moneda lo rompe). El
  farol metálico sigue siendo ancla de la travesía (Q: vuelo). Q nunca rompe una lámpara; el clic nunca te lanza.
- Roto: sin luz, sin emisivo, sin bonus de visibilidad; ruido de cristal 15 m.
- Quien lo oye investiga la lámpara; si vio el lanzamiento, investiga al jugador.
- El primer guardia que llega cuelga su farol en 6 s: la lámpara vuelve con 6 m de radio (antes 10) el resto
  de la noche, una sola vez. Si lo eliminan antes, queda apagada.
- Cada lámpara pinta en el suelo un charco de luz nítido del mismo radio que su regla de visibilidad.
- Sin luces dinámicas nuevas: siguen siendo las 8 que siguen a las lámparas cercanas.
```

**S-AC-12 — NUEVO:**
```markdown
## S-AC-12 — Masa, piezas y tipos de enemigo
- Protagonista 60 kg. Masa de juego: Vigía 55, Soldado de la Guarnición 90, Guardia pesado 120, Matón de
  Peltre 95, Matanieblas 70 (sin metal), Obligador 65 (sin metal); Inquisidor: jefe, clavos no empujables.
- R1: una pieza puesta o sujeta pesa lo que el guardia; si está desprevenido (alerta < 0,5 y sin verte en 3 s)
  casco, arma de mano y farol cuentan solos. Coraza y escudo, siempre con el guardia.
- R2: más ligero que 60 kg → golpe de 10 m/s × alcance (derribo ≥ 5 m/s, sin arrastre al mantener); igual o
  más pesado → nada, avisado antes con «PESADO» tachado.
- R3: un empujón a un guardia nunca mueve al jugador; un guardia ligero con pared a ≤ 2 m cae derribado 2,5 s.
- R4: guardia ligero a ≤ 1,5 m de un borde con caída > 4 m se cae (> 8 m: muere).
- R5 (opcional): Aplastar. En el aire, clic izq. sobre un guardia debajo (≤ 10 m, ≤ 45° de la vertical):
  él derribado 2,5 s con grito; tú no recibes golpe (los clics no mueven al jugador, S-AC-09). Si se quiere
  el golpe canónico de +12 m/s hacia arriba, es la única excepción a esa regla, con etiqueta «APLASTAR».
- Tabla completa por tipo y pieza: `docs/INVESTIGACION/01_ACERO.md`, §4.
- Desbloqueable: «Empujón firme» (piezas solas aunque esté alerta).
```

**S-AC-13 — NUEVO:**
```markdown
## S-AC-13 — Tapas de alcantarilla y densidad de metal
- Tapa: disco de hierro de 0,9 m a ras de suelo, ancla fija que nunca se levanta. Empujarla no suena a
  moneda (solo el impulso, 4 m).
- Colocación: cruces, cada 25–30 m en calles largas, 2–4 por plaza, ≥ 1 por 30 × 30 m en los huecos medidos;
  a ≥ 10 m de toda farola; a 12–20 m de los puestos, fuera de su vista. Sin tapas en jardines de mansiones.
- Objetivo (sonda `probe_city`): calles sin ancla visible ≤ 5 % (hoy 15,7 %); tapa a ≤ 30 m en ≥ 95 % de la
  calle; cono de 35° a +8 m ≥ 20 % en rutas marcadas (hoy 3,1 %). Estimación: ~350 tapas.
```

**S-AC-14 — NUEVO:**
```markdown
## S-AC-14 — Ruido y sigilo del Acero
- Agachado o con el Foco, el clic de acción pinta el anillo de ruido en el punto de impacto con el radio
  real (ruido × oído medio); al chocar, el anillo se expande 0,4 s.
- Lanzamiento visto (guardia con línea de visión al jugador, en su cono, ≤ 25 m): el ruido se atribuye al
  jugador, no al impacto.
- El guardia que investiga recoge la moneda. La distracción es para guardias; atraer skaa será otra acción.
- Fuera del Acero: posarse (Hierro), derribo silencioso (Peltre), escuchar (Estaño).
```

**Tabla de estado — CAMBIAR** estas filas:
```markdown
| S-AC-02 | Parcial: hay intención, rueda, LEJOS/TAPADO y objetivo fijo. La ponderación 40/30/20/10 nunca existió; faltan el anillo de destino, el umbral y las listas por entrada. |
| S-AC-04 | Hecho con Espacio×2 (MOVIMIENTO_DINAMICO). Pendiente: la moneda cuesta y se queda en el mundo. |
| S-AC-05 | Parcial: 100 monedas en el código, pero la del Espacio×2 vuelve a la bolsa a los 0,6 s. |
| S-AC-07 | Parcial: empujar la armadura derriba (guardia de 70 kg, una sola pieza). Pendiente: S-AC-10 y S-AC-12. |
| S-AC-09 a S-AC-14 | Pendiente. |
```

### 03_REFERENCIAS.md

**R01 — AMPLIAR:**
```markdown
Algoritmo (diapositivas GDC 2019): la entrada da un ancla ideal; los candidatos se puntúan con una suma
ponderada de cuatro términos; «no tener cuerda era mejor que tener una mala»; trampas invisibles (ancla sobre
el borde); historial de depuración con entrada, cámara y velocidad. Spider-Man 2: deslizador de asistencia de
10 niveles que empieza al máximo (GamesRadar). → S-AC-02 (umbral, anillo de destino, registro). Insomniac
sacó el *zip* a pared del botón compartido (L2 + R2) para que su selección no chocara con la de los otros
puntos; el balanceo tiene su propia entrada (Shift en PC, Can I Play That). → S-AC-09 (una lista por entrada).
[PDF GDC 2019](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf) ·
[GamesRadar](https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces) ·
[Can I Play That](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/)
```

**R03 — AMPLIAR:**
```markdown
Arkham Knight: el gancho para moverse y la batgarra que tira de enemigos son artilugios distintos en entradas
distintas (batgarra rápida = LT + Y; batarang = toque de LT; GottaBeMobile). La tecla del gancho de movimiento
y que la batgarra tire matones de las cornisas quedan sin verificar (wiki). → S-AC-09: «tirar de mí» y «tirar
de él» no comparten entrada. [GottaBeMobile](https://www.gottabemobile.com/every-batman-arkham-knight-gadget-how-to-use-it/)
```

**R02 — CAMBIAR** la línea de la regla:
```markdown
→ P02, P03. El tirón de Hierro en el aire es un tirachinas (la capa de bruma es solo visual: no planea).
```

**R04 — AMPLIAR:**
```markdown
Gravity Rush 2: «absurdamente fácil perder la fijación y salir disparado al vacío» (AV Club). ✗ Evitar que
el objetivo elegido se pierda a mitad de movimiento. [AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque)
```

**R05 — CAMBIAR** la primera frase de la regla y AMPLIAR:
```markdown
Blink: mantener el **clic derecho** muestra el icono; soltar ejecuta (manual oficial). Regla: ver el destino
antes de comprometerse → modo «Al soltar» (S-AC-02). Caos de D1: matar a menos del 20 % de los personajes de
una misión lo mantiene bajo (post oficial); D2 pesó distinto a cada personaje. Clic izq. = arma de la mano
derecha; clic der. = poder de la mano izquierda (Blink u otro, que se cambian con la rueda o 1-0): separa
por mano, no por intención. → S-AC-09.
[Manual](https://store.steampowered.com/manual/205100) ·
[PC Gamer, Caos](https://www.pcgamer.com/dishonored-chaos-guide-stealth-no-detection-explanation/)
```

**R06 — AMPLIAR:**
```markdown
AoT2: fijar + el stick derecho cambia de parte; si algo se interpone, pierdes el cable (Player.One). AoT3:
«Focus Mode» casi para el tiempo para apuntar a una parte (RPG Site) → el Foco como modo precisión.
[Player.One](https://www.player.one/attack-titan-combat-guide-how-subjugate-titans-ease-553150) ·
[RPG Site](https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode)
```

**R07 — AMPLIAR:**
```markdown
Lanzar no exige puntería de pistola (PC Gamer); los enemigos solo se lanzan debilitados y tras mejoras
(Gamepressure) → clase resistente con puerta por estado. Lanzar va en su propia tecla (E; RB mantenido)
y esquivar en otra (Ctrl; B); escudo, lanzar y apuntar se pueden alternar (GameAccess). → S-AC-09.
[GameAccess](https://gameaccess.info/control-controls-walkthrough-video/) · [PC Gamer](https://www.pcgamer.com/control-gameplay-telekinesis/) ·
[Gamepressure](https://www.gamepressure.com/control/character-development/z0c607)
```

**R10 — CAMBIAR:**
```markdown
**R10 — Sekiro (FromSoftware).** Marcadores circulares en los puntos de gancho; el símbolo se vuelve verde
al alcance (soporte oficial). El estado «tachado» y la dependencia de la cámara solo los dan guías, sin
verificar. → P04. Estados del objetivo de Acero/Hierro.
[Activision](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice) ·
[Fextralife](https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook)
```

**R13 — CAMBIAR** la crítica y AMPLIAR:
```markdown
Crítica de jugadores del juego fan de **MightyJor** (no de *Children of Preservation*): el empuje se corta en
seco al límite del alcance y el vuelo va a tirones. «En los libros cae gradualmente» es opinión de un
jugador, no canon. → Caída suave por sensación de juego. Cosmere RPG (adaptación oficial): se mueve el más
pequeño; si el objeto choca con una superficie grande, sales tú; lo que se lleva o se sujeta usa el tamaño
combinado. [MightyJor](https://mightyjor.itch.io/mistborn-fan-game/comments) ·
[Cosmere RPG](https://app.demiplane.com/nexus/cosmererpg/powers/steel-allomancy)
```

**R14–R16 — NUEVO** (sustituyen la línea «R14–R16 quedan libres…»):
```markdown
**R14 — Star Wars Jedi: Fallen Order / Survivor (Respawn).** El empujón depende de una clase de resistencia
visible (Purge Trooper de martillo, «complexión robusta»); cerca de un borde decide el combate; Unrelenting
Pull vence la resistencia; Foco en Ctrl/RB. Separa empujar (RT o 2) y atraer (LT o 3) por polaridad, no
por intención: el empujón no mueve al Jedi. → S-AC-12, S-AC-09.
[Android Central](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order) ·
[TechRadar](https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master) ·
[mp1st](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed) ·
[EA ABLE](https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller)
**R15 — inFAMOUS Second Son (Sucker Punch).** La zona de impacto codifica la moral: piernas = Karma Bueno.
→ S-AC-10 (cabeza mata, pierna derriba). Crítica sin verificar: si el movimiento sirve en todas partes, la
ciudad se cuida menos. [GamerGuides](https://www.gamerguides.com/infamous-second-son/guide/extras/trophies/trophy-guide-part-2)
**R16 — Ghostrunner (One More Level).** Contraejemplo: gancho de precisión pura; «si fallas por unos pocos
clics, el gancho no responde». ✗ No es el modelo del Acero.
[Kakuchopurei](https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around)
```

**R24 — AMPLIAR:**
```markdown
Chaos Theory: los guardias notan luces disparadas o apagadas y encienden bengalas en la oscuridad; medidor
de ruido frente al ruido ambiente; el director avisa de que la iluminación moderna se lee peor. → S-AC-11, S-AC-14.
[Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) ·
[PC Gamer](https://www.pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read/)
```

**R25 — AMPLIAR:**
```markdown
Ladrillo o botella: cerca distrae; lanzado al enemigo lo aturde unos segundos (Kotaku). Silbidos serafitas:
alarma en eco al encontrar a uno de los suyos muerto (A Sound Effect). → S-AC-10, S-AC-14.
[Kotaku](https://kotaku.com/tlou-last-of-us-2-no-return-roguelike-build-unlock-1851173824/9) ·
[A Sound Effect](https://www.asoundeffect.com/the-last-of-us-part-ii-sound/)
```

**R26 — CAMBIAR:**
```markdown
**R26 — Thief (2014).** La sombra no basta: la luz cambia si alguien enciende o pasa con antorcha, y los
enemigos reaccionan a las luces apagadas (GamePressure). Que los guardias reenciendan y la gema de luz de
tres colores: sin verificar (Prima, wiki). → S-AC-11 (reencendido).
[GamePressure](https://www.gamepressure.com/thief/the-basics-of-operating-in-shadows/zb5daa)
```

**R30 — AMPLIAR:**
```markdown
La moneda es la distracción estándar; un guardaespaldas la recogió y volvió a su puesto (Kotaku). En Blood
Money, sin que te vean sostenerla, «muy rota» (PC Gamer). Hitman 3: incluso un cuerpo inconsciente provoca
búsqueda (DBLTAP). → S-AC-14 (lanzamiento visto, recoger la moneda). Lanzar: mantener clic der. (arco
visible que se fija a la cabeza) + clic izq. (manual de Feral); en Mistborn el clic der. es del Hierro y
«ver antes de lanzar» lo da el Foco. [Manual de Feral](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/) ·
[Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113) ·
[PC Gamer](https://www.pcgamer.com/uk/hitman-blood-money-speedrun-devolves-into-hilarity-with-the-help-of-a-magic-coin/) ·
[DBLTAP](https://dbltap.com/posts/hitman-3-silent-assassin-requirements-01exd43krjht)
```

**R31–R34 — NUEVO:**
```markdown
**R31 — Assassin's Creed (1, Unity, Odyssey): perfil alto.** Un modificador mantenido cambia el sentido de
las teclas y el ruido (AC1); Unity separa arriba/abajo con RT + A / RT + B; Odyssey usa Shift + clic izq.
para el ataque fuerte. ✗ Evitar mantener sin opción de alternar (AC2, AC IV). → S-AC-09 (alternativa E-1).
[GamePressure](https://gamepressure.com/assassinscreedpc/controls/z31198) ·
[Inquisitr](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/) ·
[Shacknews](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey)
**R32 — Mark of the Ninja (Klei).** Luz binaria; el anillo de sonido coincide exactamente con su alcance y se
ve antes de romper una luz; un guardia va a investigar la luz rota; la colocación de cada luz decide el
encuentro. → S-AC-11, S-AC-14.
[Game Developer](https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules) ·
[Game Informer](https://www.gameinformer.com/b/features/archive/2012/10/15/afterwords-mark-of-the-ninja.aspx) ·
[Postmortem](https://media.gdcvault.com/GD_Mag_Archives/GDM_February_2013.pdf)
**R33 — Metal Gear Solid V (Kojima Productions).** El dardo rebota en el casco; si abusas de la cabeza, el
ejército se pone casco en tres niveles visibles; modo reflejo; lo no letal da mejor puntuación. → S-AC-10
(casco), adaptación futura. [Steam](https://steamcommunity.com/app/287700/discussions/0/2595630410174549993) ·
[Gamer Guides](https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty)
**R34 — Half-Life 2 (Valve).** Tope duro de masa en el código (`physcannon_maxmass` 250; 35 a mano): un
umbral claro se aprende antes que una curva. → S-AC-12.
[Código de Valve](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp)
```

### 09_CHECKLIST.md

**Q-A04 — AMPLIAR:** «…y el anillo de destino del empuje se ve antes de pulsar; en la acción, la etiqueta de resultado.»

**NUEVO:**
```markdown
- **Q-A07** Menos de 1 objetivo no deseado por minuto con Acero (registro de pulsaciones; definición en S-AC-02).
- **Q-B06** El anillo de ruido de la moneda coincide (±1 m) con el radio al que la oye un guardia de oído medio (S-AC-14).
- **Q-B07** Ningún clic de acción, incluido el empujón a un guardia, mueve al jugador (S-AC-09, S-AC-12 R3).
```

**Sin cambios:** S-CAM-01 a 07 (el Foco ya da la cámara al hombro), S-UI-01 a 06 y S-HI-01, que es del informe de Hierro.

## Tres métricas candidatas además de la fija

**La fija: menos de 1 objetivo no deseado por minuto.** Se mide con el registro por pulsación de S-AC-02. Cuenta como no deseado:
1. Un empuje que el jugador corrige o cancela en ≤ 1 s: suelta Q en < 0,3 s y vuelve a pulsar, pulsa E o invierte WASD.
2. Un empuje cuya dirección real se aparta > 60° de la intención al pulsar.
3. En la acción (clic), un impacto en algo distinto de lo marcado en el HUD.
4. Cualquier empujón a un guardia o lámpara rota desde la travesía (Q/E). Con E-2 debe ser 0 por construcción.

Para comparar E-2 con E-1, el registro debe guardar el origen de cada error (cruce de lista, ancla equivocada o fallo de retícula, §9). Fuera de la métrica conviene contar además, con E-2, los **clics de acción seguidos de Q o E en ≤ 0,5 s sin objetivo de acción**: son una posible confusión de entrada, sobre todo en quien viene del build actual, donde el clic izquierdo vuela. Con E-1, los **clics con Shift mantenido para correr**.

Hoy no se sabe cuántas veces pulsa Acero un jugador por minuto: nadie lo ha jugado. Si fueran unas 20, cumplir la métrica exigiría **menos de un 5 % de error por pulsación**. Hoy, en los escenarios sintéticos, el error está entre el 7 % (retícula quieta) y el 50 % (pulsación rápida). Un bot puede dar una cota previa repitiendo `probe_choice` con M-B. La cifra que cuenta sale de partidas grabadas.

**Candidata 1 — Distracciones limpias (sigilo).** Porcentaje de monedas de distracción tras las cuales un guardia que las oye va al **punto de impacto** en ≤ 3 s, sin pasar a sospecha hacia el jugador. Se miden solo los lanzamientos no vistos, con ≥ 1 guardia dentro del radio. Objetivo inicial: **≥ 80 %**. Además, la misma moneda no debe funcionar dos veces seguidas en el mismo sitio (regla de recogerla). Se mide con el registro de impactos y de estados de la IA, con bot y con personas. Sale de Hitman (la moneda como distracción, [Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113), verificado) y de la transparencia de Mark of the Ninja.

**Candidata 2 — Parpadeo del marcador (apuntado).** Cambios del objetivo marcado por segundo **antes** de pulsar, con la cámara moviéndose a velocidad normal. Objetivo inicial: **≤ 0,5 por segundo**. Se mide registrando la predicción del HUD cada 0,06 s durante recorridos grabados o un bot con trayectorias de cámara reales. Sale de la histéresis por zonas del autoapuntado publicado en [Game Developer](https://gamedeveloper.com/design/how-to-create-a-fair-auto-aiming-system-in-a-robot-shooter-) (verificado) y de la pérdida de fijación criticada en Gravity Rush 2.

**Candidata 3 — Muertes que acaban en alarma (equilibrio letal).** Porcentaje de muertes con moneda cuyo cadáver se encuentra y da la alarma en la misma noche. Banda objetivo: **30–60 %**. Por debajo, matar no tiene consecuencia; por encima, nunca compensa y el sigilo no «decide cuándo matar». Se mide en pruebas con personas: muertes, cadáveres encontrados y alarmas por noche. Sale del Caos de Dishonored, con su regla oficial del 20 % ([PC Gamer](https://www.pcgamer.com/dishonored-chaos-guide-stealth-no-detection-explanation/), verificado), y de Asesino Silencioso en Hitman 3 ([DBLTAP](https://dbltap.com/posts/hitman-3-silent-assassin-requirements-01exd43krjht), verificado).

## Lo que sigue sin verificar y sin probar

**Nada de este informe lo ha jugado una persona.** Las medidas del juego vienen de sondas sin pantalla y de un bot. El aspecto del HUD, las poses, los sonidos y la cámara no se han visto. Tampoco se sabe cuántas pulsaciones por minuto hace un jugador, así que la métrica fija solo tiene una aproximación por pulsación. **Los costes en la HD 620 son estimaciones**: no se ejecutó nada en el i3-7100U, no se comprobó el renderer ni si las lámparas son MultiMesh, y no se midió el tiempo de fotograma actual en ese equipo. No se midió Q + E con números. No hay entradas de mando definidas, así que todo el esquema de mando está sin probar. El esquema E-2 tampoco se ha probado: el choque del anular entre Q y A es una inferencia, y no se sabe cuántas monedas lanzará por costumbre quien venga del build actual. Tampoco se midió cómo oyen los guardias la moneda con la bruma y el ruido ambiental de la ciudad. Las sondas `probe_city.gd`, `probe_choice.gd` y `probe_guard_coin.gd` no están en el repositorio y hay que rehacerlas a partir de su descripción para comprobar las metas de S-AC-13 y de M-B. Las medidas se tomaron en la rama `ccr-8d420d96-i8bmmu`, no en la base `ccr-ad371ab5-exuw6g` que nombra el encargo. Cambiarán las pruebas GM2–GM4 de `guard_metal_playtest` y las que dependen de la masa o de que la moneda vuelva a la bolsa.

**Webs que rechazaron el acceso automático** (403, reto anti-bots, 202 vacío o 404) y no se intentaron esquivar: coppermind.net, wob.coppermind.net, todo fandom.com, 17thshard.com, TV Tropes, RPGnet, writeups.org, primagames.com, gamespot.com, twinfinite.net, gameskinny.com, giantbomb.com, strategywiki.org, magicgameworld.com, destructoid.com, trustedreviews.com, stevivor.com, cyberpost.co, rpgcodex.net, backloggd.com, speedrun.com, store.epicgames.com, game8.co, developer.valvesoftware.com, steelministry.com y GitHub (salvo el código de Valve). Por eso siguen **sin verificar** estas afirmaciones, que el informe usa como apoyo secundario:
- El estado «tachado» de Sekiro.
- Los cascos de los Veteranos de Dishonored 2 y el casco que salta en Sniper Elite (apoyan «el casco salta»; el rebote del dardo en MGSV sí está verificado).
- Que los guardias de Thief vuelvan a encender las luces (apoya el reencendido; que reaccionan a las luces apagadas sí está verificado).
- La regla de Hitman 2 de que un lanzamiento visto no distrae.
- Los 15 s de la bolsa de dinero de Unity.
- El equipo exacto de los Matanieblas y de la Guarnición.
- Los 50 kg de Vin y que Kelsier pese «casi el doble».
- Un posible WoB sobre la caída de la fuerza con la distancia.
- Las botas magnetizadas del Purge Trooper de The Force Unleashed.
- El efecto de Howling Push sobre los enemigos grandes.
- La reseña «Fuerza tímida» de G2A.
- La crítica de TechRaptor a la ciudad de inFAMOUS Second Son.
- La tecla del gancho de movimiento de Batman: Arkham Knight y que la batgarra tire matones de las cornisas (precedente secundario de E-2).

Ningún referente publicó cifras de tasa de objetivo equivocado, radios de ruido ni duraciones de aturdimiento. Todos los números de este informe son iniciales y salen de pruebas por hacer.

## Conclusión

El hallazgo que cambia el enfoque es que **el problema del Acero no es la física sino la intención**. El modelo de golpes ya es canónico («jolting, blunt») y el bot lo valida. Lo que falla es que un mismo clic quiere moverte, empujar a un guardia y, pronto, disparar, y el sistema adivina. Separar la intención por entradas, con Q para moverse y el clic para actuar, elimina de raíz la mayor fuente de objetivos no deseados en un juego de sigilo, sin acordes y sin quitarle Shift a correr. Enseñar el destino, y no el metal, convierte el 94 % de elecciones fuera de pantalla en algo legible sin quitar la asistencia. El segundo hallazgo es que el canon ya resuelve el dilema de masa del director mejor de lo esperado. Si la coraza pesa, si lo sujetado pesa lo que su dueño y si solo la sorpresa suelta las piezas pequeñas, el Acero contra soldados se vuelve **un verbo de sigilo por naturaleza**. El guardia atento es una pared; el desprevenido pierde el casco o la porra. Y el fallo nunca lanza al jugador por los aires.

Hay tres cosas que hacer antes de seguir. La primera, una sesión de juego grabada con el registro por pulsación, que dé la cifra real de la métrica fija. La segunda, una medida del tiempo de fotograma en la HD 620 antes y después de las tapas y del anillo de ruido. La tercera, que el director decida tres cosas: E-2 o E-1 para los controles, si acepta los 60 kg con su tabla de masas y si quiere «Aplastar», la única excepción a su regla de «más pesado = nada».


## Anexo del 2026-12-09: empujar o lanzar moneda con el clic izquierdo

**Encargo.** El director aprobó E-2 con una condición: el jugador debe sentir que usa Acero en cada interacción que en el canon es de Acero. Aplazó «Aplastar» hasta resolver una pregunta: con un solo clic, ¿cómo se distingue **empujar** una pieza de metal de **lanzar una moneda**? Este anexo responde a esa pregunta y sustituye, si el director lo aprueba, la regla «el metal se empuja; la carne o el cristal recibe moneda» de §9 y de S-AC-09.

**Resumen.** La regla por superficie no aguanta la distancia de juego. A 20 m, un casco mide unos 5 px de radio en pantalla, y un desliz de esos pocos píxeles convierte «quitarle el casco» en «moneda a la cara»: muerte, cadáver y alarma. Ningún referente con muertes por error decide el verbo por el material apuntado. Por eso se propone **separar los dos verbos**: el clic izquierdo solo empuja metal y la moneda va en su propia tecla (F), con trayectoria visible mientras se mantiene. Los dos gestos son de Acero, como en el canon: empujar es agarrar una línea que ya existe; lanzar moneda es tirarla al aire y empujar su línea.

### A1. Lo medido: el imán de la retícula no separa casco, cara y porra

Cálculo con la cámara del juego: FOV vertical 60° (`camera_rig.gd:38`), cámara a 4,2 m detrás del jugador (`camera_rig.gd:26`), casco de 0,14 m de radio y porra de 0,7 × 0,06 m (`scripts/ai/guard.gd`, `_dress`), imán de la acción de 0,07 de la altura de pantalla (`targeting_controller.gd:53`, normalizado por el lado corto en `:545`). Es geometría de cámara, no una captura con sonda.

| Guardia a | Radio del casco (1080p / 720p) | Ancho de la porra (1080p / 720p) | Lo que abarca el imán de 0,07 |
|---|---|---|---|
| 5 m | 14 px / 9 px | 6 px / 4 px | 0,74 m |
| 10 m | 9 px / 6 px | 4 px / 3 px | 1,15 m |
| 20 m | 5 px / 4 px | 2 px / 1,5 px | 1,96 m |
| 35 m | 3 px / 2 px | 1,4 px / 1 px | 3,17 m |

Consecuencias:
- Desde 10 m, el imán abarca casco, cara, coraza y porra a la vez. La regla por superficie depende entonces del píxel exacto del rayo, no del imán.
- A 20 m o más, casco y cara están a 4–5 px. Por debajo de unos 4 px, el rendimiento al apuntar con ratón empeora (Chapuis y Dragicevic, citados por Browning; no se leyeron los datos originales). En el equipo objetivo, que probablemente juegue a 720p, todo mide dos tercios.
- Hoy el guardia tiene **un solo** punto de metal, a 1,25 m de altura (`guard.gd`, `ArmourMetal`). Las piezas separadas de S-AC-12 aún no existen, así que esto no se puede medir jugando: es la geometría que tendrán.

### A2. Lo que hace el canon: dos gestos, los dos de Acero

- **Lanzar moneda son dos tiempos.** Vin «flipped the coin into the air, then mentally grabbed its line and—burning steel—Pushed on the coin» (WoA cap. 1, [brandonsanderson.com](https://www.brandonsanderson.com/blogs/blog/mistborn-2-chapter-one), verificado en la investigación; en la ronda de verificación la página dio 403). La moneda no estaba en el mundo: la pone la mano. En combate, el gesto es un puñado: «throwing up a handful of coins and Pushing them» (WoA cap. 3, [brandonsanderson.com](https://www.brandonsanderson.com/blogs/blog/mistborn-2-chapter-three), verificado). Una sola moneda es la señal: «her coin—which she had Pushed out into the square as a signal» (WoA cap. 1, verificado). Según el director, esto no separa dos usos: los libros dicen «puñado» por epicidad.
- **Empujar una pieza es un tiempo y es mental.** Hay una línea por cada metal, con grosor «proportionate to the size of the metal pieces» (WoA cap. 1, verificado en la investigación; en la ronda de verificación la página dio 403). Con muchas líneas, lo normal es aislar una: «Blue lines were a jumbled mess, but she didn't need to isolate the coins to Push them all away» (WoA cap. 2, [brandonsanderson.com](https://www.brandonsanderson.com/blogs/blog/mistborn-2-chapter-two), verificado en la investigación; en la ronda de verificación la página dio 403). Empujar el metal que alguien lleva **mueve a la persona entera**: la bolsa de Vin la desequilibra y los brazaletes de Sazed lo estampan contra la pared (WoA, verificado en las notas de esta ronda).
- **El juego de rol oficial los separa igual.** En el Cosmere RPG, «Propel» y «Shoot Coin» son dos efectos de la misma acción, elegidos antes: «Choose one of the following effects» ([Demiplane](https://app.demiplane.com/nexus/cosmererpg/powers/steel-allomancy), verificado).
- **Lo que el canon no dice:** qué pieza gana en un guardia con casco, hebilla y porra. No hay ninguna escena verificada de empujar un casco o una hebilla concretos. Es decisión de diseño.

Para el control: **empujar** es «resaltar una línea que ya existe y agarrarla»; **lanzar moneda** es «sacar una moneda, tirarla delante y empujar su línea». Separarlos en dos entradas respeta el canon. Una moneda que sale sola porque no había metal bajo la retícula, no.

### A3. Lo que hacen los referentes: el verbo letal no depende de dónde apuntas

Se revisaron 21 juegos. Notas completas: `research_notes/Acero frente a juegos de éxito/empujar_o_moneda_referentes.md`.
- **Ninguno con muertes por error usa una sola tecla cuyo efecto cambie según el material del blanco.** O separan el verbo, o hacen elegir la munición antes del clic:
  - Half-Life 2: golpe en el clic izquierdo y agarre en el derecho.
  - Psychonauts 2: PSI-Blast y Telequinesis en ranuras propias.
  - Desperados III: la moneda de Cooper es una habilidad y el cuchillo otra (verificado).
  - Shadow Tactics: la piedra y el shuriken de Hayato, igual.
  - Dishonored: dardo somnífero o virote, elegidos antes del disparo.
  - Thief 2014: el tipo de flecha se elige con el número.
  - Hitman 2: cortante mata y contundente deja inconsciente (verificado).
  - Splinter Cell: Blacklist tiene una acción «Toggle knock down/stab» (verificado).
- **Sin objetivo válido, no pasa nada.** En Half-Life 2, el clic izquierdo sin objeto llama a `DryFire()`, que suena a vacío (código de Valve, verificado). Control hace lo contrario: arranca hormigón para no fallar nunca. En un juego de acción vale; en uno de sigilo convertiría un fallo en un proyectil.
- **Lo letal pide el gesto más deliberado.** En Deus Ex: Mankind Divided, tocar deja inconsciente y mantener mata (controles de PS4, verificado). En Thief 2014, el clic izquierdo saca el arco, mantener y soltar dispara y el derecho lo guarda; los objetos lanzables tienen «cancelar» (manual oficial de PC, verificado).
- **La selección contextual falla justo donde se teme.** En Dishonored 2, un jugador quería traer una runa con Alcance y el poder le llevaba a él; otro usuario le aconsejó fijarse en el círculo del tamaño del objeto, que ya existía (foro de Steam, verificado). En Psychonauts 2, la búsqueda de la Telequinesis agarraba sin querer al Clon y Double Fine le bajó mucho la prioridad (verificado).
- **Diseño de entradas.** Norman distingue el error de modo (moneda creyendo empujar) del error de descripción (cara en vez de casco); piden remedios distintos. Separar verbos quita el primero; la vista previa reduce el segundo. Un modo que el usuario mantiene (un pedal pisado) provoca menos errores que uno enclavado, y el aviso visual ayuda menos (Sellen, Kurtenbach y Buxton, 1992, [PDF](https://research.autodesk.com/app/uploads/2023/03/the-prevention-of-mode.pdf_recnGhCKDmVQoUNXq.pdf), verificado; se probó con un pedal, no con una tecla). Notas: `empujar_o_moneda_entradas.md`.

### A4. Seis esquemas comparados

| Esquema | Cómo funciona | Error que queda | Riesgo de moneda no deseada | Latencia | Teclas nuevas |
|---|---|---|---|---|---|
| A. Por superficie (el de §9) | Metal bajo la retícula = empujar; carne, cristal o superficie = moneda | Píxel equivocado → moneda | **Alto** a ≥ 15 m | 0 | 0 |
| B. Tocar = moneda, mantener = empujar | Un botón con umbral | Soltar pronto → moneda | **Alto** | Empujar espera al umbral | 0 |
| B'. Tocar = empujar, mantener = apuntar moneda y soltar | Un botón con umbral; X cancela | Sostener de más entra en apuntar | Medio-bajo | Empujar +0,1–0,2 s | 0 |
| **C. Moneda en su tecla (F)** | Clic izq. solo empuja metal; F lanza moneda | Puntería de la moneda | **Bajo** | 0 | 1 |
| D. El Foco cambia el clic | Sin Ctrl = moneda, con Ctrl = empujar | Ctrl en alternar = modo olvidado | Bajo con mantener, medio-alto con alternar | 0 | 0 |
| E. Clic = moneda; empujar solo con Foco | El verbo por defecto es el letal | Clic por costumbre = moneda | **Alto** | 0 | 0 |

Se descartan A, B y E porque dejan el verbo letal en el gesto fácil de hacer sin querer. D obliga a mantener Ctrl para no caer en un modo, y la accesibilidad exige ofrecer alternar ([XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107), verificado; también pide poder cancelar antes de completar la acción). B' es la mejor opción de un solo botón y queda como alternativa en Opciones.

### A5. Propuesta: el clic empuja, la moneda tiene su tecla (esquema C)

**Clic izquierdo = empujar (`steel_act`).**
- Solo ve metal que se movería: piezas de un guardia (casco, porra, hebilla, farol), objetos sueltos y metal de lámparas que no sea ancla. Nunca lanza una moneda.
- Antes de pulsar, la **línea azul** de la pieza elegida se engrosa y la retícula dice el resultado: «QUITA CASCO», «DESARMA», «DERRIBA», «PESADO». Es el «aislar una línea» del canon.
- Imán amplio (0,07) y prioridad a la pieza más cercana al centro, porque ya no puede producir una muerte por error.
- Sin metal válido: **vacío**. Suena como un empuje que no encuentra nada, la retícula dice «SIN METAL» y no se gasta nada (Half-Life 2).
- Respuesta en el cuerpo de quien lleva la pieza: se tambalea, la suelta o cae (canon: «a sudden pressure… thrown off balance»).

**F = moneda (`coin_throw`, remapeable).**
- **Al pulsar F** se ve el arco de la moneda hasta el punto de impacto, con su anillo de ruido (S-AC-14) y la etiqueta de resultado: «RUIDO», «ROMPE» (lámpara), «HIERE», «LETAL». **Al soltar** se lanza. **X cancela** mientras se mantiene. Un toque rápido lanza al centro de la retícula, así que el gesto rápido sigue existiendo; la latencia es la de soltar (unos 0,1–0,2 s), aceptable para un verbo que no es de reflejos.
- Animación canónica: la mano saca la moneda, la tira delante, la línea azul aparece del pecho a la moneda y el empuje la dispara (WoA cap. 1). Así la moneda se siente Acero y no una honda.
- La moneda usa su propia búsqueda: **sin imán hacia cabezas**. Hoy S-AC-09 prevé un imán de 0,03 a cabezas y cristales; se queda solo para cristales. Si se mata, es porque el jugador apuntó a la cabeza.
- El daño por zona (decisión del director, S-AC-10) se mantiene. La etiqueta «LETAL» antes de soltar es la defensa contra el error de descripción.
- F está libre porque escuchar pasa a Ctrl con el Estaño (decisión del director). Si el informe de Peltre necesita F para cargar cuerpos, la moneda pasaría a otra tecla cercana; lo cierra `05_CONTROLES.md`.

**Lámparas.** Romper una lámpara pasa a la moneda (F), como la vidriera del salón del trono en TFE («glass weakened by coins»). El clic izquierdo sobre el farol de una farola sigue diciendo «ANCLA · Q».

**Aplastar deja de estar bloqueado.** Con C, un clic izquierdo sobre un guardia que está debajo solo puede empujar su metal: nunca saldrá una moneda. La ambigüedad que lo aplazó desaparece y el director puede decidir R5 de S-AC-12 sin esperar más. **El director lo mantiene aplazado** hasta revisar en el canon cuánto metal llevan los guardias y dónde.

**Alternativa de un solo botón (B', en Opciones).** Tocar el clic izquierdo = empujar; mantenerlo ≥ 0,35 s (ajustable entre 0,25 y 0,6 s; Unity usa 0,2 s para tocar y 0,4 s para mantener, verificado en su API `InputSettings`) = apuntar la moneda con el arco; soltar = lanzar; X cancela. Soltar antes de tiempo solo produce un empuje. Requisitos: umbral ajustable y opción C siempre disponible.

**Variante descartada (director, 2026-12-09).** Se planteó que una moneda no matara y solo el puñado sí. El director la descarta: el canon no separa moneda y puñado (los libros hablan de puñados por epicidad) y **se mantiene el daño por zona**.

**Mando (a probar, lo cierra `05_CONTROLES.md`).** RT = empujar (acción) y LT = Hierro de acción, como en S-AC-09. Los bumpers ya son de la travesía, así que la moneda iría en Y/triángulo (mantener = arco, soltar = lanzar, B = cancelar).

### A6. Prioridad y coste en la HD 620

- Clic izquierdo solo metal, vacío y etiquetas: **A**. Es un filtro más en la lista de la acción; CPU igual o menor que la regla por superficie.
- Tecla F con arco, anillo y etiqueta: **A**. Arco de unos 32 puntos en una malla de líneas (1 llamada de dibujo) y un rayo por fotograma solo mientras se mantiene F: estimado < 0,05 ms.
- Animación de lanzar y línea azul a la moneda: **B**.
- Alternativa B' en Opciones: **B**. Variante «puñado letal»: solo si el director la pide.
- Todo es estimación: no se ha ejecutado en el i3-7100U.

### A7. Métricas candidatas

1. **Monedas letales no deseadas: 0 por hora.** Una muerte con moneda cuya etiqueta antes de soltar no decía «LETAL», o que se canceló y se relanzó en ≤ 1 s hacia otro punto. Es el error grave que motiva este anexo.
2. **Vacíos por minuto ≤ 2.** Clics izquierdos sin metal válido. Mide la molestia de la regla «sin metal = nada» y avisa si el resaltado de líneas no se entiende.
3. **Cancelaciones de moneda entre el 5 % y el 25 %.** Monedas con F mantenida y cancelada con X. Por debajo del 5 %, quizá nadie mira el arco; por encima del 25 %, la etiqueta o el arco confunden.

La métrica fija (< 1 objetivo no deseado por minuto) sigue igual; el registro debe separar «verbo equivocado» de «objetivo equivocado».

### A8. Cambios a la biblia

- **S-AC-09, acción:** «clic izq. = solo metal que se movería; sin metal = vacío («SIN METAL»), nunca moneda; moneda en F (mantener = arco y etiqueta, soltar = lanzar, X = cancelar); imán a cabezas retirado». Queda **pendiente del director**: hasta que lo apruebe, la biblia lo marca como propuesta.
- **S-AC-10 (moneda lanzada):** la entrada pasa a F; animación en dos tiempos (tirar al aire y empujar la línea).
- **S-AC-11 (lámparas):** se rompen con la moneda (F).
- **S-AC-12 R5 (Aplastar):** sigue aplazado (director, 2026-12-09) hasta revisar en el canon cuánto metal llevan los guardias y dónde.

### A9. Sin verificar

- Nada de esto se ha jugado. El tamaño en píxeles es geometría de cámara, no una captura, y el umbral de ~4 px viene de una cita secundaria.
- Sin verificar por 403 o páginas incompletas: cómo elige objeto Control; el acorde para lanzar el sable en Jedi: Survivor; los botones de Ghost of Tsushima; que Human Revolution use tocar/mantener como Mankind Divided; si la moneda de Hitman deja inconsciente.
- No se encontró texto verificado de la lección de TFE en la que Vin aprende a distinguir líneas, ni ninguna escena de empujar un casco o una hebilla concretos.
- La tecla F depende de lo que pida el informe de Peltre.


## Anexo B del 2026-12-09: cómo implementar un sistema de apuntado

**Encargo.** El director no elige todavía entre la moneda en F (esquema C) y todo en el clic (B'). Pide analizar cómo implementar un sistema de apuntado que permita elegir con precisión la pieza que se empuja o el punto donde impacta la moneda. Mantiene el daño por zona y deja Aplastar aplazado. Este anexo es análisis: no se ha tocado el código del juego.

**Resumen.** El juego ya tiene medio sistema de apuntado: el **Foco (Ctrl)** acerca la cámara al hombro y ralentiza el mundo. Le faltan cuatro cosas:
1. Un zoom de verdad: hoy solo quita 7° de FOV.
2. Piezas de metal separadas en el guardia: hoy es un solo punto.
3. Un rayo de cámara que diga qué hay exactamente bajo la retícula (casco, cara, porra).
4. Una vista previa del resultado antes de soltar.

Con un FOV de 30° al apuntar, el casco a 20 m pasa de 3,6 a 8,5 px de radio a 720p. El sistema de apuntado resuelve el error de **puntería** (cara en vez de casco). Separar los verbos (anexo anterior) resuelve el error de **verbo** (moneda creyendo empujar). Se necesitan los dos, y el apuntado sirve tanto con C como con B'.

### B1. Lo que hay hoy (medido en el código)

- **Foco = Ctrl mantenido**, solo con Acero o Hierro elegidos (`allomantic_focus_controller.gd`). Mundo a ×0,05 y jugador a ×0,14 (`world_time_controller.gd:21`, `player_controller.gd:171`). Transición de 0,14 s. **Sin límite ni coste.** No hay opción de alternar.
- **Cámara con Foco** (`camera_rig.gd:96-100`, `:302-366`): distancia 3,3 m (4,2 sin Foco), hombro 0,9 m, +0,12 m de altura y −7° de FOV (60° → 53°), con una transición de 0,18 s. La sensibilidad del ratón no cambia (`mouse_sensitivity` 0,08, `:13`).
- **Selección de la acción** (`targeting_controller.gd:1124-1162`): cada metal es **un punto** (`targetable.gd:297`). Gana el punto más cercano al centro en pantalla dentro de un imán de 0,07 de la altura (`:53`); solo se lanza un rayo de línea de visión por candidato, y de forma perezosa. **No hay ningún rayo que diga qué superficie hay bajo la retícula**, así que hoy el juego no distingue casco, cara o pared.
- **Guardia:** una cápsula de colisión (capa 8, `guard.gd:705`) y un único metal, `ArmourMetal`, a 1,25 m de altura (`guard.gd`, `_dress`). El casco (esfera de 0,14 m), la porra (0,7 × 0,06 m) y el farol son mallas sin diana propia. El modelo tiene enganches por hueso (`humanoid_rig.gd:128`, `get_bone_attachment`).

**Tamaño del casco en pantalla según la cámara** (radio en px; 1080p / 720p; geometría de cámara):

| Cámara | 10 m | 20 m | 35 m |
|---|---|---|---|
| Hoy, sin Foco (4,2 m, 60°) | 9 / 6 | 5 / 3,6 | 3 / 2 |
| Foco de hoy (3,3 m, 53°) | 11 / 8 | 6,5 / 4 | 4 / 2,6 |
| Apuntar a 40° (2,2 m) | 17 / 11 | 9 / 6 | 6 / 4 |
| **Apuntar a 30° (2,2 m)** | **23 / 15** | **13 / 8,5** | **8 / 5** |
| Apuntar a 25° (2,2 m) | 28 / 19 | 15 / 10 | 9 / 6 |

Por debajo de unos 4 px el ratón empieza a fallar (cita secundaria, anexo anterior). El Foco de hoy apenas mejora; a 30° el casco supera los 8 px hasta 20 m en el equipo objetivo.

**Sondas de coste** (en este contenedor, CPU Xeon; el i3-7100U será más lento, estimado entre 2 y 3 veces):
- Un rayo de cámara contra 40 guardias con 6 cajas cada uno: **1,6 µs por rayo**.
- Mover 240 cajas de zona (40 guardias × 6) cada fotograma de física: **134 µs**, solo en asignar posiciones. Es demasiado para algo que solo importa en el guardia apuntado, así que las zonas no deben existir en todos los guardias.

### B2. Lo que hacen los referentes

Notas completas: `research_notes/Acero frente a juegos de éxito/apuntado_referentes.md`.
- **Elegir pieza.** En TLOU2, «Lock-On Aim» apunta al centro del cuerpo y el stick derecho lo pasa a cabeza o piernas ([Naughty Dog](https://www.naughtydog.com/blog/THE_LAST_OF_US_PART_II_ACCESSIBILITY_FEATURES_DETAILED), verificado). En Horizon, el Foco resalta las piezas desmontables ([Digital Trends](https://www.digitaltrends.com/gaming/horizon-zero-dawn-beginners-guide/), verificado); en Forbidden West, la ayuda al apuntado solo sigue a un enemigo con el Foco activo ([Can I Play That](https://caniplaythat.com/2022/03/31/horizon-forbidden-west-review/), verificado; con el Foco activo Aloy no puede sacar el arma). En RDR2, los rangos 4 y 5 de Dead Eye resaltan los puntos letales y los críticos ([Shacknews](https://www.shacknews.com/article/114815/how-to-upgrade-dead-eye-in-red-dead-redemption-2), verificado). En Fallout 4, el porcentaje por parte cambia en vivo durante la cámara lenta (GamesRadar, verificado).
- **Ralentizar al apuntar.** Hay dos familias:
  - Como recurso: Horizon (Concentración: Concentración+ suma 6 s hasta 12 s, así que la base serían unos 6 s; se deduce, no se dice; fextralife, verificado), Ghost of Tsushima, BotW (gasta resistencia) y Dead Eye.
  - Como accesibilidad, sin coste: TLOU2 con ralentización al apuntar o alternada ([PlayStation](https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/), verificado); Ratchet & Clank: Rift Apart con velocidad al 70, 50 o 30 % (asignada a un botón de atajo; [Sony](https://sonyinteractive.com/en/news/blog/inside-the-accessibility-features-of-ratchet-clank-rift-apart/), verificado).
  - En sigilo, Mark of the Ninja para el tiempo al usar objetos.
- **Vista previa antes de soltar.** El patrón común es una retícula con estado más la consecuencia: arco, círculo de ruido o porcentaje. TLOU2 trae «Arc-Throw Lock-On» ([PlayStation](https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/), verificado). Mark of the Ninja enseña el círculo de ruido mientras se apunta. En Hitman 2 los objetos lanzados se curvan hacia el blanco ([PC Gamer](https://www.pcgamer.com/hitman-2-homing-briefcase/), verificado; el autor se basa en vídeos de jugadores).
- **Ayuda al apuntado.** Fricción y magnetismo de retícula son **solo para mando** en Destiny y Halo ([wiki de Destiny](https://d2.destinygamewiki.com/wiki/Aim_Assistance), verificado; wiki comunitaria). Con ratón se ayuda al resultado, no a la retícula. No hay radios ni grados publicados; el único número oficial encontrado es el −25 % de Apex con mando en salas de PC (sin verificar en esta ronda).
- **Accesibilidad.** XAG 107 pide sensibilidad ajustable en al menos ±50 % ([XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107), verificado), poder ralentizar el juego y cancelar antes de completar la acción.
- **No publicados:** ningún juego comercial publica el FOV, el offset ni la transición de su cámara de apuntado. Los números de abajo son propuesta, no copia.

### B3. Propuesta: Apuntar con el Foco, en seis piezas

**1. Cámara (camera_rig.gd).**
- Con el Foco, **FOV absoluto de 30°** (no «−7°»), distancia **2,2 m**, hombro 0,9 m (el de hoy). Transición: los 0,18 s actuales.
- **Sensibilidad proporcional al zoom:** multiplicar por tan(15°)/tan(30°) ≈ 0,46 mientras dura el Foco, para que un mismo gesto mueva lo mismo en pantalla. Un ajuste aparte, «Sensibilidad al apuntar», de 50 a 150 % (XAG 107).
- **Cambiar de hombro** con una tecla: hoy no existe. Se decide en `05_CONTROLES.md`.
- Opción **«Apuntar: mantener / alternar»**. Con alternar, el zoom y la cámara lenta dejan claro el modo (el aviso visual ayuda, aunque menos que mantener: Sellen et al., anexo anterior).

**2. Piezas de metal reales en el guardia (guard.gd).**
- `ArmourMetal` se parte en una diana por pieza: casco (socket `neck`), porra (`hand_r`), hebilla (`hips`) y farol (`hips`). Cada una es hija de la malla que ya se crea con `rig.add_prop`, así que sigue la animación sin coste extra.
- Cada pieza tiene su masa, su perfil y su **radio de imán en metros**: casco 0,18 m, porra 0,12 m, hebilla 0,08 m, farol 0,12 m.
- Qué piezas lleva cada tipo de guardia **no está decidido**: el director lo deja para la revisión del canon (cuánto metal llevan y dónde). Esta estructura sirve para cualquier lista.

**3. Un rayo bajo la retícula (targeting_controller.gd).**
- **Un solo rayo** de cámara por fotograma, solo mientras se apunta (Foco o tecla de moneda). Choca con el mundo y con los cuerpos de los guardias (capa 8).
- Si choca con un guardia, se crean **en ese momento** sus 6 zonas (cabeza, casco, torso, brazos, piernas y porra) como formas sencillas sobre sus huesos, y el rayo se repite solo contra ellas. Se borran cuando el guardia deja de estar bajo la retícula. Coste: unos 6 µs en vez de los 134 µs de tenerlas siempre en los 40 guardias (medido en Xeon).
- Las zonas sirven para dos cosas: decir qué pieza se empuja y decidir el daño de la moneda (S-AC-10, daño por zona, decisión del director).

**4. Regla de selección al apuntar.**
- **Empujar (clic izquierdo):**
  1. El rayo toca una pieza de metal: esa pieza.
  2. Si no, la pieza más cercana con su imán **en metros** (proyectado a píxeles con la distancia y el FOV).
  3. Si tampoco, «SIN METAL».
  
  Histéresis: la pieza marcada se mantiene mientras siga dentro de 1,5 veces su imán.
- **Moneda:** va **exactamente al punto del rayo**, sin imán y sin curva (a diferencia de Hitman 2), porque decide el daño. La etiqueta dice la zona y el resultado: «CABEZA · LETAL», «TORSO · HIERE», «CASCO · RUIDO», «FAROL · ROMPE».
- **Sin apuntar** (clic rápido): se queda la selección de hoy, pero con el imán en metros. Así deja de abarcar 1,15 m a 10 m.

**5. Fijar y ciclar pieza (opción de accesibilidad).**
- Inspirado en el «Lock-On Aim» de TLOU2 y en el VATS de Fallout. Con el Foco, el botón central fija al guardia bajo la retícula y la rueda recorre sus piezas (casco, porra, hebilla, farol), y con la tecla de moneda mantenida sus zonas.
- La retícula salta al centro de la pieza elegida. Así nadie necesita precisión de píxel: es la red de seguridad para quien no puede apuntar fino.
- Usa las entradas que ya existen para fijar y ciclar (`target_lock`, `target_cycle_*`).

**6. Vista previa y feedback.**
- La pieza elegida se resalta con `material_overlay`, igual que las siluetas del Estaño (`humanoid_rig.gd`, `set_tin_overlay`), y su línea azul se engrosa: es el «aislar una línea» del canon.
- Moneda: arco de 32 puntos hasta el impacto, anillo de ruido (S-AC-14) y etiqueta. X cancela.

### B4. La cámara lenta del Foco en un juego de sigilo

Hoy el Foco es ilimitado: el mundo va a ×0,05 y el jugador a ×0,14, así que el jugador se mueve **2,8 veces más rápido que los guardias** mientras mantiene Ctrl. Eso sirve para apuntar, pero también para cruzar por delante de un guardia sin que reaccione: un atajo que rompe el sigilo. Hay dos salidas, y la elige el director:
- **Recurso (recomendado):** la cámara lenta dura como mucho **6 s seguidos** (la base deducida de Horizon) y se recarga sin apuntar. Al agotarse, el zoom sigue y el tiempo vuelve a ×1. Es independiente de las reservas de metal, que llegan más tarde.
- **Accesibilidad:** una opción «Ralentizar al apuntar: sin límite» (TLOU2, Rift Apart), desactivada por defecto.
- Alternativa más simple: mientras dure el Foco, el jugador va a ×0,05 como el mundo, así que nada se gana corriendo. Se apunta igual, pero ya no sirve para cruzar.

### B5. Mando (a probar; lo cierra `05_CONTROLES.md`)

Apuntar con LT mantenido (como TLOU2 y Horizon), salvo que LT quede para el Hierro de acción; esa colisión la resuelve el informe de controles. Con mando sí hay fricción (la retícula se frena un 30 % sobre una pieza) y magnetismo hacia el centro de la pieza, como Destiny y Halo. Con ratón, ninguno de los dos.

### B6. Prioridad y coste en la HD 620

| Pieza | Prioridad | GPU | CPU (estimado en i3-7100U) |
|---|---|---|---|
| Cámara a 30° y sensibilidad proporcional | A | 0 | 0 |
| Piezas de metal por guardia | A | 0 (mallas ya existen) | ≈ igual que hoy; 4 dianas en vez de 1 por guardia |
| Rayo bajo la retícula y zonas bajo demanda | A | 0 | < 0,02 ms mientras se apunta |
| Imán en metros con histéresis | A | 0 | ≈ 0 |
| Vista previa (resaltado, arco, etiqueta) | A | 1–2 llamadas de dibujo | < 0,05 ms |
| Límite de 6 s de cámara lenta | A (sigilo) | 0 | 0 |
| Fijar y ciclar pieza | B | 0 | ≈ 0 |
| Mantener/alternar, sensibilidad al apuntar, cambio de hombro | B | 0 | 0 |
| Fricción y magnetismo con mando | B | 0 | ≈ 0 |

Todo es estimación: nada se ha ejecutado en el i3-7100U. Las dos sondas se midieron en el contenedor.

### B7. Métricas candidatas

1. **Pieza equivocada ≤ 2 %** de los empujes apuntados: el impacto en una pieza distinta de la resaltada al pulsar. Sale del registro por pulsación.
2. **Tiempo hasta apuntar ≤ 1,5 s** de mediana, desde que se pulsa Ctrl hasta el clic, a 20 m. Si es mayor, el zoom o la sensibilidad no ayudan.
3. **Uso de la cámara lenta para moverse:** metros recorridos con el Foco activo por minuto. Si sube, el Foco se está usando para cruzar y no para apuntar.

### B8. Cambios a la biblia

- **S-AC-02:** añadir «Apuntar (Foco): FOV 30°, 2,2 m, sensibilidad × 0,46, cámara lenta de 6 s como máximo; opción mantener/alternar». Pendiente del director.
- **S-AC-09:** acción con imán en metros por pieza y rayo bajo la retícula; la moneda va al punto exacto. Pendiente del director.
- **S-AC-12:** cada guardia lleva dianas por pieza; la lista de piezas por tipo de guardia espera la revisión del canon.
- **S-CAM-01:** el Foco pasa de «−7°» a un FOV absoluto de 30°.

### B9. Sin verificar

- Nada se ha jugado. Los tamaños en píxeles son geometría de cámara. Las sondas de coste se midieron en un Xeon, no en el i3-7100U.
- Ningún juego comercial publica el FOV, el offset ni la transición de su cámara de apuntado: los 30° y 2,2 m son propuesta propia.
- El −25 % de Apex y la charla de Insomniac (solo se leyó el resumen) no se verificaron en esta ronda.
- Que la cámara lenta ilimitada permita cruzar ante los guardias es una inferencia de las escalas de tiempo, no una medida jugando.


## Anexo C del 2026-12-09: qué metal llevan los guardias, según el canon

**Encargo.** El director mantiene «Aplastar» aplazado hasta saber cuánto metal llevan los guardias y dónde. Las piezas por guardia del anexo B también lo necesitan. Notas completas: `research_notes/Acero frente a juegos de éxito/canon_metal_guardias.md`, con su verificación en `canon_metal_guardias_verificacion.md`.

**Resumen.** El canon de la Era 1 describe poco equipo concreto, pero deja una regla clara: **quien se prepara contra alománticos no lleva metal**. El escuadrón de asesinos de WoA cap. 2 lleva un escudo de madera, bastones, una porra, una daga de cristal y las monedas en una bolsa a la cintura. Los Inquisidores pelean con hachas y cuchillos de obsidiana. Los soldados corrientes sí llevan metal: armadura, espadas y arcos. Para el juego, esto da tres familias de enemigos: con mucho metal, con poco metal (solo la bolsa) y sin metal.

### C1. Lo verificado por tipo

| Tipo | Metal verificado | Lo que no se pudo verificar | Fuente |
|---|---|---|---|
| Guardias de puerta de Luthadel (TFE) | «armored guards»: llevan armadura, sin detalle de piezas | Casco, coraza, hebilla, lanza o espada | Goodreads TFE p. 3, verificado |
| Soldados de casas nobles (TFE) | Espadas: Vin saca una de la vaina de un soldado caído. Arqueros con arcos | Armadura y casco | Goodreads TFE p. 4, verificado en la investigación |
| Escuadrón de alománticos (WoA cap. 2) | Solo la **bolsa de monedas a la cintura**. Sin metal: escudo de madera (Atraedor), bastón y porra (Violento), daga de cristal, varillas de madera para hacer ruido (Humo) | — | [WoA cap. 2](https://www.brandonsanderson.com/blogs/blog/mistborn-2-chapter-two), ver nota de método |
| Cazanieblas | Existen y son «harder… than regular soldiers, but weaker than Allomancers» | Que no lleven metal y que sus escudos sean de madera: Coppermind (403). La anotación de TFE cap. 5 da escudos a «those soldiers», sin nombrarlos | Anotaciones de TFE cap. 5 y HoA cap. 60 |
| Obligadores | Ninguno: túnica gris y tatuajes | Anillos, insignias o bolsas | [Prólogo TFE](https://www.brandonsanderson.com/blogs/blog/mistborn-prologue) |
| Inquisidores (HoA) | Coraza ajustada («form-fitting breastplate») y placa sobre el clavo de la espalda. Clavos en los ojos. Armas de obsidiana: «a pair of obsidian axes» | — | [HoA cap. 3](https://www.brandonsanderson.com/blogs/blog/mistborn-3-chapter-three), ver nota de método |
| Koloss (HoA) | Espadas enormes a la espalda, «so blunt they were almost clubs». Cuatro clavos | Dónde llevan los clavos; si llevan armadura | HoA cap. 1 y 3, ver nota de método |
| Skaa armados (HoA cap. 1) | Espadas; ropa remendada y «bits of leather». El Hierro arranca una espada de la mano | — | [HoA cap. 1](https://www.brandonsanderson.com/blogs/blog/mistborn-3-chapter-one), ver nota de método |

Reglas ya verificadas que se aplican:
- **El metal clavado no se empuja:** «Metal in your body—even if only a bit of it is in your body—can't be Pushed or Pulled» (Goodreads TFE p. 2, verificado). Los clavos del Inquisidor y de los koloss no son diana; la coraza y la placa del Inquisidor sí lo son, porque no están clavadas (inferencia).
- **Llevar metal delata:** quien lo lleva deja «telltale moving lines of blue» (WoA cap. 1, verificado). Un enemigo sin metal no aparece en la vista del Acero.

**Nota de método.** En la ronda de verificación, brandonsanderson.com respondió con una página de comprobación anti-bots, que cuenta como 403. Esas páginas se habían leído completas durante la investigación. En la verificación se leyeron con WebFetch, que devuelve un resumen, así que sus citas no se cotejaron con el texto completo. Goodreads se leyó entero.

### C2. Propuesta: tres familias de enemigos por metal

| Familia | Tipos | Piezas de metal (dianas) | Sin diana |
|---|---|---|---|
| **Con mucho metal** | Guardia de puerta, guardia de casa noble, Inquisidor | Casco, coraza, arma de mano, hebilla y bolsa | Clavos (Inquisidor) |
| **Con poco metal** | Alomántico de una casa (escuadrón de WoA), skaa armado | Bolsa de monedas a la cintura; la espada del skaa | Escudo de madera, bastón, daga de cristal |
| **Sin metal** | Cazanieblas (sin verificar), obligador | Ninguna | Todo |

Esta tabla **sustituye la lista de piezas** de la tabla de §4, no sus masas ni sus reglas. Consecuencias:
- **Bolsa de monedas, pieza nueva con respaldo directo** (WoA cap. 2): con Hierro, el guardia la pierde y las monedas caen; con Acero, la bolsa tira de su cintura y lo desequilibra («thrown off balance»). Sirve para robar munición y para desequilibrar sin matar.
- **Los enemigos sin metal no se ven con la vista del Acero.** Da tensión de sigilo y obliga a usar el Estaño. Contra ellos, el canon sugiere usar el metal propio o el del entorno (anotación de TFE cap. 5, en la que Kelsier necesita «that ingot»).
- **Escudo de madera:** para las monedas y no se puede empujar.

### C3. Lo que cambia para «Aplastar»

El único precedente verificado es Kelsier derribando a «armored guards» al pasar por encima (TFE). Si el director lo aprueba, Aplastar solo funciona sobre la **familia con mucho metal** (coraza o casco puestos). Sobre la familia con poco metal, empujar la bolsa desde arriba solo desequilibra. Sobre la familia sin metal, no hay nada que empujar. Es inferencia de diseño, no canon. La decisión sigue siendo del director.

### C4. Cambios a la biblia

- **S-AC-12:** añadir las tres familias por metal, la bolsa de monedas como pieza y «sin metal = invisible a la vista del Acero». Pendiente del director.
- **S-AC-12 R5 (Aplastar):** si se aprueba, solo sobre la familia con mucho metal.

### C5. Sin verificar

- Equipo de los cazanieblas, armadura de la Guarnición, metal de los obligadores, dónde llevan los clavos los koloss y las fichas de enemigos del Cosmere RPG (Coppermind da 403; Demiplane solo muestra el título).
- Qué piezas concretas (casco, coraza, hebilla) llevan los guardias de puerta: el canon solo dice «armored».
- Que los guardias de Elend cambien el metal por madera: no aparece en ninguna fuente y probablemente no es canon.


## Anexo D del 2026-12-09: el Foco que redirige y el «Foco de combate» en el clic derecho

**Encargo.** El director propuso tres ideas, como sugerencias:
1. Fusionar el apuntado con el Foco, y encender los metales eligiéndolos en la rueda en vez de con teclas.
2. Un Foco en el que el jugador no vaya más rápido que el mundo, pero que lo «lance» al decidir: un sistema para redirigir la trayectoria.
3. Un «Foco de combate» en el clic derecho: mantenerlo apunta, el clic izquierdo lanza la moneda y Q/E hacen su acción de combate sobre lo apuntado.

Pidió opinión y contras. Este anexo los compara con los esquemas C y B' del primer anexo, con los mismos criterios.

**Resumen.** Las tres ideas encajan y se refuerzan. Se proponen **dos Focos con una sola regla de tiempo**:
- **Ctrl** es el Foco de travesía. Tú y el mundo vais igual de lentos; eliges ancla y, al soltar, sales en la nueva dirección conservando tu rapidez.
- **El clic derecho mantenido** es el Foco de combate: cámara al hombro a 30°. El clic izquierdo lanza la moneda y Q/E actúan sobre la pieza apuntada. Solo ralentiza en el aire.

Así desaparece el atajo de cruzar ante los guardias con el tiempo lento, y con él la necesidad de limitar el Foco a 6 s (anexo B). El esquema del clic derecho («E-3») separa los verbos por tecla, como C, sin añadir la tecla F. Su contra principal es que obliga a mantener una tecla mientras se pulsa otra.

### D1. El Foco de hoy (medido en el código)

- Al entrar en el Foco se cortan las fuerzas de Q/E activas, pero se conserva el impulso (`player_controller.gd:378-385`).
- Mientras se mantiene Ctrl, el jugador elige un ancla con Q o E, y queda «preparada» aunque la retícula se mueva (`targeting_controller.gd:255-296`). Al soltar Ctrl se ejecuta.
- Tras soltar en el aire hay 0,55 s de «asistencia al soltar» y un control en el aire ×1,8 (`player_controller.gd:175-176`, `:386-393`).
- Mundo a ×0,05 y jugador a ×0,14: el jugador va 2,8 veces más rápido que el mundo.

Así que media idea del director ya existe: elegir en tiempo lento y ejecutar al soltar. Lo que falta es que **la ejecución redirija** la trayectoria, y que el jugador no saque ventaja del tiempo lento.

### D2. El Foco de travesía como redirección

**Propuesta.**
1. **Mismo tiempo para todos:** mientras se mantiene Ctrl, jugador y mundo van a ×0,05. El Foco sirve para pensar, no para moverse.
2. **Elegir:** como hoy, Q o E sobre un ancla la prepara; se ve el anillo de destino (S-AC-02).
3. **Soltar = redirigir:** la velocidad del jugador **gira hacia la dirección del empuje o del tirón conservando su rapidez**, y a eso se suma el golpe normal del ancla. Quien cae a 20 m/s y elige un ancla a un lado sale a 20 m/s hacia el otro lado, más el golpe. Es el «salir disparado» del director.
4. **Sin ancla elegida:** al soltar no pasa nada; se conserva la velocidad.
5. **En el suelo:** la redirección solo ocurre si el ancla elegida te levantaría. Un ancla lateral en el suelo no te lanza, para no delatar en sigilo.
6. **Límite de tiempo: ya no hace falta.** Con el jugador igual de lento que el mundo, no hay atajo. Se puede añadir más tarde como recurso si el director quiere.

**Referente.** El «Bash» de *Ori and the Blind Forest*:
- «Hold the Y button to freeze the action and bring up a compass-like arrow. Direct the arrow with the analog stick, release, and jet forward» ([Xbox Wire, avance de 2014](https://news.xbox.com/en-us/2014/08/14/gamescom-ori-preview/), verificado; si el juego final para o solo ralentiza el tiempo, sin verificar).
- Ori sale en una dirección y el objetivo en la contraria ([SDA Knowledge Base](https://kb.speeddemosarchive.com/Ori/Skills_and_Abilities), verificado). Es la misma física del Acero: empujar te lanza a ti y al objeto en sentidos opuestos.
- En *Will of the Wisps* vuelve Bash y se añade «Launch: Launch yourself in any direction» ([PC Gamer](https://www.pcgamer.com/all-ori-and-the-will-of-the-wisps-abilities-best-skills-map/), verificado).

**Contras.**
- Conservar la rapidez puede encadenar velocidades altas. Hace falta un tope: por ejemplo, la velocidad máxima de vuelo que ya usa la cámara (32 m/s para el FOV, `camera_rig.gd:43`). El número se decide al probarlo.
- Girar la velocidad de golpe puede marear si la cámara no lo acompaña. La cámara ya gira hacia la dirección del viaje en el aire (S-CAM-03); habría que comprobar que llega a tiempo.

### D3. El «Foco de combate» en el clic derecho (E-3)

**Cómo sería.**
- **Mantener el clic derecho:** la cámara pasa al hombro con FOV de 30° (anexo B) y aparece la retícula de combate.
- **Clic izquierdo, apuntando:** lanza una moneda al punto exacto bajo la retícula, con la etiqueta de zona («CABEZA · LETAL»).
- **Q o E, apuntando:** empujar o atraer la pieza de metal apuntada (casco, arma, bolsa).
- **Sin apuntar:** Q/E son travesía, como en E-2. El clic izquierdo no hace nada y la retícula dice «APUNTA · clic der.»: así lo letal nunca sale del gesto fácil.
- **Tiempo:** el Foco de combate solo ralentiza en el aire (a ×0,05, igual que Ctrl). En el suelo, el tiempo es normal, como en *Hitman* y *TLOU2*, para no regalar ventaja en sigilo.

**Comparación con los esquemas del primer anexo.**

| Criterio | C: moneda en F | B': todo en el clic | **E-3: clic derecho apunta** |
|---|---|---|---|
| Error de verbo (moneda creyendo empujar) | No: tecla distinta | Posible si se alarga el toque | No: tecla distinta |
| Error de puntería | Con el sistema de apuntado del anexo B | Igual | Igual (apuntar = anexo B) |
| Lo letal pide el gesto deliberado | A medias: F lanza al soltar | Sí: mantener | **Sí: hay que apuntar** |
| Teclas a la vez | Ninguna | Ninguna | **Clic der. + Q, o clic der. + clic izq.** |
| Teclas nuevas | F | Ninguna | Ninguna |
| Convención conocida | Poco común | Poco común | **Muy común** (Hitman, TLOU2: apuntar y disparar) |
| Mando | Moneda en Y | RT con umbral | **LT apunta, RT moneda, RB/LB empujar/atraer** |
| Hierro de acción en el clic derecho | Sí | Sí | **No: pasa a «apuntar + E»** |
| Empujar sin apuntar | Sí | Sí | No (hay que apuntar) |

**Contras de E-3.**
1. **Acorde obligatorio.** Clic derecho + Q y clic derecho + clic izquierdo son dos entradas a la vez. Las pautas de Xbox piden evitarlo o ofrecer «alternar» ([XAG 107](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107), verificado). Con alternar vuelve el riesgo de olvidar el modo. Lo mitigan el zoom y el tiempo lento, pero no del todo (Sellen et al., primer anexo).
2. **Q/E cambian de significado** al apuntar. Apuntando no se puede usar un ancla para salvarse en el aire; hay que soltar el clic derecho.
3. **El Hierro de acción deja el clic derecho.** Atraer a un enemigo pasa a «apuntar + E». Es coherente, pero cambia lo que pedía `00_DECISIONES.md` (atraer con clic derecho).
4. **No hay empujón rápido sin apuntar.** Contra un guardia cercano, apuntar añade unos 0,2 s (la transición de cámara de hoy es 0,18 s). En sigilo es aceptable; en combate puede notarse.
5. **El empujón va en la mano izquierda.** Q se pulsa con el anular, el mismo dedo que A; empujar mientras se va a la izquierda es incómodo (inferencia, sin probar).

**Recomendación: E-3, con tres condiciones.**
- Apuntar se mantiene por defecto, con la opción «alternar».
- Q/E apuntando solo actúan sobre piezas; si no hay pieza, «SIN METAL», nunca una travesía.
- Hay un preajuste «moneda en F» (esquema C) para quien no quiera acordes.

Gana a C porque no añade tecla, sigue la convención más conocida y deja lo letal detrás del gesto deliberado. Gana a B' porque no depende de un umbral de tiempo.

### D4. Encender los metales desde la rueda

**Hoy** (`allomancy_router.gd:4-17`): la rueda (Tab) solo cambia qué metal es el foco contextual y nunca apaga otros. V enciende o apaga el metal elegido (o es la Visión con Acero o Hierro), R enciende el Peltre y Ctrl aviva (avivar ya está quitado por el director). Se pueden quemar varios metales a la vez.

**Propuesta.**
- **Acero y Hierro** arden solos al usarlos (Q/E, clics); no necesitan encenderse.
- **La rueda enciende o apaga** los demás metales (Estaño, Peltre y los futuros): elegir uno lo enciende sin apagar los otros, y elegirlo otra vez lo apaga.
- Quedan libres V y R.

**Contras.**
- Encender o apagar obliga a abrir la rueda. Hoy la rueda ralentiza el tiempo, así que es aceptable, pero es más lento que una tecla.
- La Visión del Acero (V) necesitaría otro sitio: con el Foco de combate, la Visión podría encenderse sola mientras se apunta, como el Foco de Horizon resalta piezas (anexo B). Lo cierra `05_CONTROLES.md`.
- Hay que cuidar no perder el Estaño al usar Acero: el canon quema varios metales a la vez, y el sigilo lo necesita.

### D5. Prioridad y coste en la HD 620

- Foco de travesía como redirección: **A**. CPU ≈ 0 (girar un vector al soltar).
- E-3 (clic derecho apunta): **A** si el director lo elige. Mismo coste que el anexo B; no añade nada a la GPU.
- Encender metales en la rueda: **B**. Coste 0.

### D6. Métricas candidatas

1. **Redirecciones que acaban donde marcaba el anillo de destino ≥ 90 %**, medido por el punto de llegada frente al anillo previsto al soltar.
2. **Clics izquierdos sin apuntar** (con E-3): menos de 1 por minuto tras la primera hora. Si hay más, el jugador espera que el clic haga algo.
3. **Soltar el clic derecho para salvarse en el aire:** veces por minuto que el jugador suelta el apuntado y pulsa Q/E en ≤ 0,3 s. Mide el coste del contra 2.

### D7. Cambios a la biblia (si el director aprueba)

- **S-AC-02 / S-CAM-01:** el Foco de Ctrl iguala el tiempo de jugador y mundo y redirige la velocidad al soltar.
- **S-AC-09:** E-3 sustituye a E-2 en la parte de acción: clic derecho mantenido apunta; apuntando, clic izq. = moneda y Q/E = pieza; sin apuntar, el clic izquierdo no hace nada.
- **Rueda (Pass 20):** enciende y apaga los metales que se quedan encendidos.

Hasta que el director decida, la biblia no cambia.

### D8. Sin verificar

- Nada de esto se ha jugado. El choque del anular y el mareo al girar la velocidad son inferencias.
- El tope de velocidad tras redirigir no está decidido.
