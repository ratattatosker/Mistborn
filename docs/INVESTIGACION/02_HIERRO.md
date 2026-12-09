# Convertir el Hierro en el verbo de posarse

El Hierro de hoy es un buen ascensor y un mal brazo. Tirar de un ancla te lleva en línea recta: 0,9 s a 16 m y 1,5 s a 32 m, siempre a unos 26 m/s. Si el ancla tiene plataforma subes encima; si no, te quedas colgado debajo sin postura. Lo demás falla:
- **Ancla fuera de la pantalla.** Si está fijada pero no se ve, falla sin avisar.
- **Péndulo.** No lo hay: en el aire la velocidad lateral se pierde de 11 a 6 m/s.
- **Lingote.** Uno de 6 kg vuelve a 59–85 m/s, te atraviesa y oscila como un yoyó. Nunca llega a la mano.
- **Objetos «pequeños» del mundo.** Son estáticos, así que tirar de ellos te mueve a ti.
- **Guardias.** Un toque de 0,4 s derriba a cualquier guardia a cualquier distancia. Mantenerlo lo arrastra hasta 0,6 m de tus pies.
- **Gasto.** El Hierro no gasta nada.

La propuesta hace del Hierro **el verbo de posarse**, en línea con el director, el canon y los juegos de sigilo que lo hacen bien:
- **Tirón a un ancla.** Dura un tiempo fijo, no depende de una fuerza: 0,45–1,05 s según la distancia. Frena antes de llegar para aterrizar sin ruido.
- **Llegada según el tipo de ancla.** Un **posadero** te deja de pie y agachado arriba; un **colgadero**, colgado con postura.
- **Inercia.** El tirón sigue siendo recto, como en el canon y como en Sekiro o Arkham. Deja de borrar la velocidad lateral, y el «péndulo» queda retirado de la biblia.
- **Ancla sin ver.** Solo se fija lo que se ve. Una pulsación sin objetivo suena a rechazo.
- **Objetos ligeros.** Entran en un **radio de captura** y llegan a la mano, como con la pistola de gravedad de Half-Life 2 y el hacha de God of War, con la velocidad limitada según la masa.
- **Guardias.** Con el esquema E-3 aprobado (apuntar con el clic derecho + E), el Hierro **desarma**: arranca el arma de la mano si el guardia está desprevenido, como Elend con Druffel. A quien pesa más que tú no le pasa nada, la misma regla que el Acero. A quien pesa menos lo desequilibra en el sitio y no lo arrastra. Tirar de un guardia hace ruido.
- **Picado de Hierro.** No necesita un verbo nuevo: es el Foco de travesía aprobado aplicado a un ancla baja.

El coste estimado en la HD 620 es inferior a 0,1 ms por fotograma. Nada de esto se ha jugado ni se ha medido en el equipo objetivo.

> **Precedencia.** Manda `docs/INVESTIGACION/00_DECISIONES.md` (sobre todo la «Ronda del 2026-12-09, tarde»); después `01_ACERO.md`; después, la biblia. Las medidas se tomaron con una sonda en el motor real: Godot 4.7.2 sin pantalla, física a 60 Hz, rama `ccr-d9e3ccd1-sc3zzc`, commit 862c831. El detalle está en `research_notes/Hierro frente a juegos de éxito/juego_actual_hierro.md`. Los números propuestos son **iniciales**: se ajustan al jugar.

## El Hierro actual sube bien y no sabe ni posarse ni coger

Código: `scripts/metals/iron_controller.gd` (tirón radial «CANONICAL RADIAL PULL») y `scripts/allomancy/allomantic_force_model.gd`.
- Alcance: 35 m para empezar y 42 m para mantener.
- Golpe inicial: `iron_kick_speed` 12 m/s × factor de alcance.
- La fuerza se apaga entre 3,2 y 0,9 m del ancla. La subida empieza a 2,6 m si la superficie lo permite (`arrival_mantle_distance`).
- Se re-arma cada 0,1 s mientras se mantiene la tecla.
- Acero y Hierro gastan 0: `burn_rate 0`, `infinite: true` en `scripts/metals/metal_reserves.gd:21-22`.

| Tema | Hoy (medido) | Brecha principal | Propuesta | Prioridad | Coste HD 620 (estimado) |
|---|---|---|---|---|---|
| Tirón a un ancla | 0,92 / 1,20 / 1,51 s a 16 / 24 / 32 m; pico 26 m/s; llega a la velocidad máxima | El tiempo crece con la distancia; llega rápido y hace ruido | Duración fija por distancia; frenada a ≤ 4 m/s en los últimos 2 m | A | 0 |
| Llegada | Con plataforma: sube encima. Sin ella: cuelga 1,4 m bajo el ancla, sin postura | Posarse no es un estado; colgar tampoco | Posadero y colgadero, marcados en el mundo | A | ≈ 0 |
| Inercia en el aire | Velocidad lateral de 11 a 6,5 m/s; sin péndulo | Pierde la velocidad que trae el jugador | Fuerza solo a lo largo de la línea; amortiguar la lateral solo en los últimos 3 m | B | 0 |
| Elegir el ancla | Fijada pero fuera de la pantalla: falla en silencio | Una pulsación sin efecto ni aviso | Solo se fija lo que se ve; tres estados; sonido de rechazo | A | ≤ 0,02 ms |
| Objetos a la mano | Lingote de 6 kg: 59–85 m/s, te atraviesa y oscila; moneda: recogida al contacto en 0,33 s | Sin atrapar; los «objetos pequeños» son estáticos | Radio de captura de 1,5 m; tope por masa; nunca atraviesa | A | ≤ 0,03 ms |
| Guardias | 0,4 s derriba a cualquiera; mantener lo arrastra hasta 0,6 m | Arrastra al guardia entero (queja del director) | Por pieza: desarmar; más pesado = nada; más ligero = desequilibrio sin arrastre | A | ≤ 0,02 ms |
| Sigilo | Tirar de un guardia no hace ruido; posarse no tiene contrapartida | Posarse sin coste rompe el sigilo (Arkham, «algo OP») | Ruido al tirar de enemigos; los guardias en búsqueda miran los posaderos | B | ≤ 0,05 ms |
| Gasto y entradas | Gasto 0; E y clic derecho = `iron_pull` | Contradice la rueda y E-3 | Encendido = gasto bajo y vista; uso = algo más; E = travesía; apuntar + E = acción | A | 0 |

## Siete frentes del Hierro

Cada frente sigue el mismo orden: **Hoy · Canon y referentes · Brecha · Propuesta · Prioridad y coste**. Prioridad A = antes de cualquier contenido nuevo; B = siguiente pase; C = con la progresión. El coste es siempre una estimación sin medir para el i3-7100U + HD 620 a unos 720p y 60 FPS (presupuesto de 16,7 ms).

Las fuentes están en `research_notes/Hierro frente a juegos de éxito/`:
- `hierro_canon.md`
- `hierro_referentes.md`
- `hierro_verificacion.md`, con la ronda de comprobación contra las páginas completas.

### 1. Tirar hacia un ancla: duración fija y llegada en silencio

**Hoy.**

| Distancia (ancla 10 m más alta) | Llega a ≤ 2,6 m | Velocidad máx. |
|---|---|---|
| 16 m | 0,92 s | 25,8 m/s |
| 24 m | 1,20 s | 25,9 m/s |
| 32 m | 1,51 s | 25,9 m/s |

El jugador llega siempre a la velocidad máxima. Lo frena la atenuación cercana (3,2 → 0,9 m), no una frenada pensada para aterrizar. Con plataforma, la subida (`try_arrival_mantle`) lo deja de pie a los 0,95 s.

**Canon y referentes.**
- **Canon.** El tirón es una fuerza en línea recta hacia el alomántico («people can only push away from themselves or pull toward themselves», anotación de El Imperio Final, cap. 7).
- **God of War.** Al hacha que vuelve le pusieron un **tope de 1,5 s**: si el vuelo fuera a durar más, sube la velocidad. Lo explica su diseñador de sistemas en Game Developer: un viaje largo y de duración variable se sentía lento y el jugador no lo veía venir.
- **Sekiro.** El destino depende del tipo de punto (posarse o salir lanzado), no de la física.
- **Mark of the Ninja.** Describe su gancho como «de punto a punto muy preciso».
- **Dishonored 2 (Far Reach).** El tránsito es visible y los guardias pueden verte en el aire. Ese es el coste de sigilo natural de tirar de uno mismo: no hace falta añadir otro.

**Brecha.** El tiempo crece con la distancia. Se llega a 26 m/s contra la cornisa: en un juego de sigilo, la llegada es el momento más delicado y hoy es el más rápido.

**Propuesta.**
- **Duración por distancia**, no por fuerza: `t = clamp(0,35 + d / 45, 0,45, 1,05) s`.
  - Resultado: 0,71 s a 16 m, 0,88 s a 24 m y 1,05 s a 32 m.
  - Velocidad máxima de crucero: 30 m/s. Coincide con el tope de un golpe de Acero (S-AC-01), para que los dos metales se sientan iguales.
- **Perfil de velocidad.**
  - **Arranque en 0,1 s**: el tirón se nota al pulsar, como el meneo de 0,1 s del hacha de God of War. Hoy ya hay golpe inicial.
  - **Crucero** después.
  - **Frenada** en los últimos 2 m hasta ≤ 4 m/s.
  - Con la frenada, la llegada usa el ruido de aterrizaje suave, no el de un golpe.
- **Soltar antes de llegar** conserva la velocidad, como hoy (decisión del director en el apartado Hierro).

**Prioridad y coste.** A. Cero: es el mismo cálculo por fotograma con otra curva.

### 2. Posaderos y colgaderos: la llegada se lee en el mundo

**Hoy.** Si el ancla tiene una superficie plana de 0,8 × 0,8 m o más (`standable_on`, `mountable_on_arrival` en `scripts/main.gd`), subes encima. Si no, te quedas flotando 1,4 m debajo mientras mantienes la tecla. No hay pose ni estado de «colgado»: al soltar, caes.

**Canon y referentes.**
- **Canon.** «Vin was left without a decent anchor»: sin un ancla buena no se va adonde se quiere. Que Vin y Kelsier se encaramen tirando de clavos y barras queda **sin verificar**: no se pudo leer el capítulo de El Imperio Final.
- **Arkham.** Las gárgolas (puntos de vigilancia) son el verbo central del Predator. Un blog sobre Arkham Asylum en Game Developer las llama «a little bit overpowered».
- **Sekiro.** El marcador del gancho dice qué hará el punto.
- **Thief.** Su flecha de cuerda solo se clava en vigas con cuerda blanca enrollada (sin verificar). El ancla se lee por su aspecto.
- **Assassin's Creed Syndicate.** Un reseñista no entiende por qué llega a una chimenea lejana y no a un tejado cercano.

**Brecha.** Posarse es la decisión central del director para el sigilo (gárgolas) y hoy es un accidente de la geometría.

**Propuesta.** Dos tipos de ancla, distintos a la vista y en el marcador:
- **Posadero.** Farola con caperuza, alero con remate, reja con travesaño, gárgola o estatua con base.
  - La llegada termina **agachado y quieto encima**, en el estado «posado».
  - En ese estado, la silueta se reduce y el ruido de pasos es 0.
  - Se baja con Espacio (salto) o con otro tirón o empujón.
  - Plataforma ≥ 0,8 × 0,8 m (como hoy).
- **Colgadero.** Gancho, viga, barandilla o cadena.
  - La llegada termina **colgado de una mano** 1,2 m por debajo, con la pose propia de P07.
  - En ese estado: se mantiene sin gastar uso de Hierro (solo encendido); soltar es caer.
  - Si hay un borde transitable a ≤ 1,5 m, Espacio sube.
  - El tiempo colgado es libre, para no castigar mirar.
- **Marcador.** Icono de posar (pie) o de colgar (mano) sobre el ancla en la vista de Hierro.

**Prioridad y coste.** A. Coste ≈ 0. Son dos estados en el controlador y un icono; la geometría ya existe. Las tapas de alcantarilla (S-AC-13) no son ni lo uno ni lo otro: son anclas de suelo para el Acero.

### 3. Inercia en el aire: línea recta, pero sin tirar la velocidad que traes

**Hoy.**
- **Cayendo de lado** con 12 m/s y un ancla a 18 m, arriba y delante:
  - La velocidad hacia el ancla sube de 9 a 24 m/s.
  - La lateral baja de 11 a 6,5 m/s, y luego a 2,6 m/s cerca del ancla.
  - El recorrido es una recta.
- **Cayendo hacia delante** sobre un ancla baja (picado): la velocidad de avance pasa de 5 a 20,9 m/s en 0,3 s y la vertical se conserva (−15 → −14,2 m/s). La velocidad de entrada se suma, no se reemplaza.

**Canon y referentes.**
- **Canon.** La fuerza va siempre en línea recta; no hay péndulo canónico. Sin cuerda no hay columpio.
- **Juegos de movimiento.** Los columpios viven ahí, porque su núcleo es moverse: Spider-Man, Bionic Commando, Attack on Titan.
- **Juegos de sigilo y posición.** Sekiro, Arkham, Syndicate, Mark of the Ninja y Far Reach usan trayectos dirigidos a un punto.
- **La línea pura también se siente mal.**
  - Attack on Titan: primero ignoraron la física y «no funcionó».
  - Spider-Man: trucan el pivote para que el jugador vaya recto cuando quiere ir recto («no tener línea era mejor que tener una mala», GDC 2019).
  - Lección: la física manda hasta que estorba la intención.

**Brecha.** La biblia (S-HI-01) promete un péndulo que el canon no da y que ningún referente de sigilo usa. A la vez, el Hierro actual borra la velocidad que trae el jugador, y eso es lo que de verdad se siente mal.

**Propuesta.**
- **Se retira el péndulo** de la biblia.
- **La fuerza solo actúa a lo largo de la línea.** No se frena la velocidad lateral, así que la trayectoria se curva de forma natural sin cuerda.
- **En los últimos 3 m**, la velocidad lateral se amortigua al 50 %, para acertar el ancla.
- **Picado de Hierro.** No es un verbo propio: es **el Foco de travesía aprobado** (Ctrl) sobre un ancla baja y delante.
  - Al soltar, la velocidad gira hacia el ancla conservando la rapidez, más el golpe.
  - Así, la altura se convierte en velocidad horizontal: lo que pide R03 sin una regla aparte.
  - Sin Foco, el tirón sobre un ancla baja ya suma velocidad hacia delante (medido).

**Prioridad y coste.** B. Cero.

### 4. Elegir el ancla: solo lo que se ve, con tres estados

**Hoy.** Con un ancla fijada 8 m delante y 10 m arriba (51° sobre el horizonte) y la cámara a +10° (la pantalla cubre ±30° en vertical), la tecla se apaga a los 0,11 s sin hacer nada y sin motivo (`blocked_reason` vacío). Mirando a +45°, llega en 0,64 s.

**Canon y referentes.**
- **Sekiro.** El marcador es un círculo que se pone **verde** cuando el punto está al alcance (soporte de Activision, Fextralife). No hay estados gris ni tachado: los tres estados de abajo son propuesta propia.
- **Dishonored.** Blink enseña el destino antes de soltar (manual de Steam).
- **Spider-Man.** Descarta las líneas malas: es mejor no tener ninguna.
- **Half-Life 2.** Suena un rechazo (`SPECIAL3`) si no se puede coger (código de Valve).
- **Canon.** Las líneas azules salen del pecho y su grosor es proporcional al tamaño del metal. Está verificado para el Acero. Que el Hierro muestre las mismas líneas es consenso de fans sin cita.

**Brecha.** Una pulsación sin efecto ni aviso cuenta contra la métrica fija y enseña al jugador que el poder «falla».

**Propuesta.**
- **Solo se puede fijar** un ancla dentro de la pantalla, con un margen del 5 % hacia dentro de los bordes.
- **Tres estados del marcador:**
  - Gris: fuera de alcance (> 35 m) o sin línea de visión.
  - Color del metal: usable.
  - Tachado: bloqueado, demasiado pesado o el ángulo no deja llegar.
- **Si el ancla sale de la pantalla** durante el tirón, el tirón sigue y aparece una flecha en el borde. La regla de S-AC-02 (el objetivo no cambia al mantener) se conserva.
- **Pulsar E sin objetivo válido** da un sonido seco de rechazo de 0,15 s y un destello del marcador gris más cercano. Nunca silencio.
- **Las líneas del Hierro son las del Acero.** Un solo HUD, con el grosor según la masa: una línea gruesa es un ancla, una fina es un objeto que vendrá hacia ti.

**Prioridad y coste.** A. ≤ 0,02 ms: una prueba de frustum por candidato, ya calculada para el marcador.

### 5. Atraer objetos a la mano: radio de captura y tope por masa

**Hoy.**
- **Lingote de 6 kg** (cuerpo rígido, como el del tutorial):
  - A 10 m: llega a 1,6 m de la mano en 0,30 s con un pico de **58,7 m/s**. Atraviesa al jugador, se aleja 9,9 m, vuelve y tarda 1 s en quedarse a 1,0 m.
  - A 20 m: pico de **84,6 m/s**. Oscila entre 2,4 y 18,4 m durante 2,5 s.
- **Objetos «SMALL_OBJECT» de `main.gd`.** Llevan `StaticBody3D`, así que su masa efectiva es la estática. Tirar de ellos mueve 9,2 m al jugador: son anclas disfrazadas.
- **Moneda suelta.** Llega y se recoge al contacto en 0,33 s. Basta: recuperar monedas no es una mecánica de sigilo (decisión del director).

**Canon y referentes.**
- **Canon.**
  - Vin tira de una moneda y «She caught it»: se atrapa en la mano (El Pozo de la Ascensión, cap. 2).
  - En la misma escena, otra moneda atraída entra «into the back of the Lurcher's chest»: lo atraído hiere a quien está en medio.
  - Elend arranca la espada de la mano de Druffel y la **atrapa** al pasar junto a su cabeza (El Héroe de las Eras, cap. 1). Es una demostración: luego se la devuelve.
- **Half-Life 2** (leído en el código de Valve):
  - Atrae desde 1000 u y engancha a 250 u.
  - El objeto sostenido queda a 24 + 2·radio u delante, con un tope de 1000 u/s.
  - Se suelta solo si se desvía más de 12 u.
  - La fuerza se escala con la masa para que lo ligero no salga disparado.
  - El radio del punto de sostén incluye el del jugador más la extensión del objeto hacia delante.
  - Con 1 u ≈ 2,54 cm (un comentario del código dice «24 inches»): enganche a unos 6 m, atracción a unos 25 m y tope de unos 25 m/s.
- **God of War.** La trayectoria es una **curva** visible. Tiene un tope de 1,5 s, un meneo de 0,1 s al empezar y la captura con fotogramas fijos («0 de transición»). Hay tres golpes de vibración (al recuperar, en el vuelo y al atrapar) y el hacha golpea lo que hay en el camino.
- **Control.** El objeto atraído flota junto a la mano hasta que se lanza.

**Brecha.** No existe el estado «en la mano». Lo atraído es un proyectil sin tope que te atraviesa, y el mundo casi no tiene objetos que se puedan atraer de verdad.

**Propuesta.**
- **Radio de captura.**
  - Fuera de 1,5 m de la mano, el objeto vuela con la fuerza normal.
  - Dentro, deja la física y pasa a un controlador que lo lleva al **punto de mano**: 0,5 m delante, a la altura de la cadera derecha.
  - Velocidad en el último metro: ≤ 8 m/s.
  - La captura usa una animación sin transición y un sonido propio.
- **Tope de velocidad por masa:** moneda ≤ 25 m/s; arma ≤ 18 m/s; lingote de 6 kg ≤ 14 m/s.
  - Tope de duración: 0,8 s. Si no llegara a tiempo, se acelera (God of War).
- **Nunca atraviesa.**
  - Con la mano ocupada, o con un objeto de más de 8 kg, se detiene a 1,2 m delante y cae al suelo.
  - Eso hace ruido (S-AC-14), y en sigilo es un riesgo útil.
- **Trayectoria visible.** Curva leve de 10–15° hacia la mano, nunca a la cara. El sonido sale del objeto.
- **Daño en el camino.** Lo atraído que golpea a un guardia en el trayecto lo aturde 1 s y hace ruido de impacto. Es combate, no sigilo.
- **Objetos del mundo.** Revisar `main.gd`: lo que el mundo presenta como pequeño debe ser un cuerpo rígido o dejar de llamarse objeto. Esto es trabajo de contenido, no de diseño.

**Prioridad y coste.** A. ≤ 0,03 ms: un controlador por objeto en vuelo, con como mucho 3 a la vez.

### 6. Guardias: desarmar por pieza, no arrastrar el cuerpo

**Hoy.**

| Distancia | Tecla | Queda a | Velocidad del guardia | Resultado |
|---|---|---|---|---|
| 6 m | 0,4 s | 0,6 m | 11,1 m/s | Derribado |
| 12 m | 0,4 s | 6,0 m | 8,8 m/s | Derribado |
| 20 m | 0,4 s | 17,4 m | 6,0 m/s | Derribado |
| 12 m | 1,5 s | 0,6 m | 15,9 m/s | Derribado; se levanta en **combate** |

El jugador nunca se mueve. Hay una sola diana por guardia (la coraza, perfil CHARACTER).

**Canon y referentes.**
- **Canon.**
  - **Tirar del metal de una persona** está en El Pozo de la Ascensión, cap. 2. Vin tira de la bolsa de monedas atada a la cintura de un Lanzamonedas: lo «jerked him forward». Un Matón lo sujeta y lo estabiliza, y entonces «Vin was instead Pulled toward it».
  - Lectura: suelto, el tirón **desequilibra** a la persona; sujeta, eres tú quien sale hacia ella.
  - Desarmar está verificado (la espada de Druffel), aunque allí es una demostración.
  - No hay ninguna escena que muestre tirar de la coraza de un guardia.
  - El metal dentro de un cuerpo no responde, salvo excepciones de nivel de dios («You can't Push on metals inside of someone's body», anotación de El Imperio Final, cap. 38).
  - Los asesinos de El Pozo de la Ascensión, cap. 2, llevan dagas de cristal, bastones y un escudo de madera. Es la contramedida canónica.
- **Arkham.** En su versión base, la batgarra desequilibra. En Arkham Knight, con mejoras, puede «pull an enemy all the way to batman for a quick stun attack»: el arrastre a los pies existe, pero es una mejora de combate.
- **Jedi: Survivor.** Atraer depende de una clase de resistencia visible: los grandes necesitan una mejora (mp1st).
- **Dishonored 2.** Atraer enemigos **no es sigiloso**: los de alrededor reaccionan (sin verificar, wiki).

**Brecha.** El arrastre del guardia entero, que el director rechaza en el apartado Hierro. Además, un derribo garantizado a 20 m convierte el Hierro en el arma más segura del juego.

**Propuesta.** Con E-3 aprobado (clic derecho mantenido = apuntar; E = tirar de la pieza apuntada), la tabla de S-AC-12 se completa para el Hierro:
- **Arma de mano, casco o bolsa con el guardia desprevenido** (la misma definición de R1: alerta < 0,5 y sin verte en 3 s):
  - La pieza sale sola y viene a tu mano (frente 5).
  - El guardia queda **desarmado y en sospecha** (no aturdido).
  - Un guardia sin arma va a buscar ayuda o el arma, nunca te ataca cuerpo a cuerpo con ventaja.
- **Con el guardia alerta:** la pieza pesa lo que el guardia (R1).
- **Coraza, escudo o pieza sujeta, guardia igual o más pesado que 60 kg:**
  - **No pasa nada**, con «PESADO» tachado antes de pulsar. Es la regla del director para el Acero aplicada al Hierro.
  - El canon diría que eres tú quien sale hacia él. Se descarta por ahora (decisión 2).
- **Guardia más ligero que tú** (Vigía de 55 kg):
  - Tambaleo de 0,8–1,2 m hacia ti y 1,0 s sin actuar. **Nunca arrastre al mantener.**
  - Solo cae (derribo de 2,5 s) si choca con algo o pierde el apoyo, como el borde de un tejado (R4).
  - Distancia final ≥ 2,5 m.
- **Metal dentro del cuerpo** (clavos, piercings): nunca es diana, como en el Acero.
- **Ruido.** Tirar de un guardia o de su pieza genera ruido de 6–8 m alrededor de él. Lo desarmado cae y suena donde caiga si no llega a tu mano.

**Prioridad y coste.** A. ≤ 0,02 ms: las mismas dianas por pieza que crea el Acero (anexo B de `01_ACERO.md`), sin nada nuevo.

### 7. Sigilo, gasto y entradas

**Hoy.**
- Posarse no tiene contrapartida.
- Tirar de un guardia no genera ruido propio. Lo alerta el derribo.
- Hierro gasta 0.
- E, clic derecho y botón 2 del ratón disparan `iron_pull` (`scripts/input_setup.gd`).

**Canon y referentes.**
- **Arkham Knight.** Pone minas en los puntos de vigilancia cuando los enemigos ya saben que estás, y escáneres.
- **Dishonored 2.** El tránsito de Far Reach se ve.
- **Mark of the Ninja.** El gancho es silencioso, pero los puntos están marcados.

**Propuesta.**
- **Contrapartida de los posaderos.**
  - Un guardia en búsqueda (alerta ≥ 0,5) **mira** el posadero más cercano a ≤ 15 m cada 8–12 s.
  - Un posadero iluminado (farola encendida) se ve desde abajo. Uno apagado no (S-AC-11).
  - Las minas o trampas de Arkham Knight se dejan para la progresión (C).
- **Tránsito visible.** El tirón a un ancla es ruido 0, pero es **vista**: un guardia que mira la línea del trayecto te ve como a alguien en un tejado iluminado. No hace falta otro coste.
- **Gasto** (decisión de la rueda):
  - Hierro encendido: 0,2 u/s, y muestra la vista.
  - Tirar: 1,0 u/s más 0,5 u por pulsación.
  - Tope de 100 u.
  - Una sola cifra de referencia: 100 u dan unos 8 minutos encendido con 30 tirones.
  - Son valores de partida: el equilibrio lo decide `05_CONTROLES.md` junto con el Acero.
- **Entradas (E-3).**
  - **E** = travesía: tirón a un ancla con la elección asistida (S-AC-02).
  - **Clic derecho mantenido + E** = acción: tirar de la pieza apuntada.
  - El clic derecho deja de ser `iron_pull`: pasa a ser el Foco de combate.
  - El botón 2 del ratón (si es el lateral) queda libre para `05_CONTROLES.md`.

**Prioridad y coste.** B (contrapartida de los posaderos), A (gasto y entradas). Mirar los posaderos ≤ 0,05 ms: una consulta por guardia en búsqueda cada 8 s, sobre una lista precalculada.

## Tres decisiones delegadas: sin péndulo, el pesado no se mueve, un solo HUD de líneas

**Sin péndulo (decisión).** El canon tira en línea recta, y los juegos de sigilo usan trayectos dirigidos a un punto. El columpio solo aparece donde moverse es el juego, y aun allí lo trucan para ir recto. Lo que sí se recoge es la queja de fondo: no tirar la velocidad que trae el jugador (frente 3).

**El guardia pesado no se mueve y tú tampoco (decisión provisional).** El director decidió que empujar a un guardia más pesado no hace nada, y la biblia dice que un clic de acción nunca mueve al jugador (S-AC-09, S-AC-12 R3). Tirar de él cumple lo mismo. Así el Hierro de acción nunca te lanza contra un soldado en mitad del sigilo.

El canon verificado dice lo contrario. Cuando el Matón sujeta al Lanzamonedas, «Vin was instead Pulled toward it» (El Pozo de la Ascensión, cap. 2): un tirón a alguien firme te lleva hacia él, como una carga de Lurcher. Queda como pregunta para el director (decisión 2), no como cambio.

**Un solo HUD de líneas para Acero y Hierro (decisión).** En el canon, las líneas salen del pecho y su grosor depende del tamaño del metal. Que el Hierro las muestre igual es un consenso sin cita, pero no hay razón de diseño para separarlas, y el grosor dice antes de pulsar si algo es ancla u objeto. Lo que cambia con el metal encendido es el color del marcador y el icono de llegada.

## Decisiones para el director

> **Respondidas el 2026-12-09:** 1 sí (posadero y colgadero); 2 «no pasa nada»; 3 sí (desarmar sin aturdir); 4 llegadas silenciosas ≥ 90 % y captura ≥ 95 %.

1. **Posadero y colgadero.** ¿Se aprueban los dos estados de llegada, con colgar libre (sin gastar uso)?
2. **Tirar de un guardia más pesado.** ¿«No pasa nada» (como el Acero) o la carga canónica hacia él («Vin was instead Pulled toward it»: te lleva a sus pies, sin derribarlo)?
3. **Desarmar.** ¿Se aprueba que el arma arrancada a un guardia desprevenido llegue a tu mano y lo deje desarmado y en sospecha (sin aturdirlo)?
4. **Métricas.** ¿Cuáles de las tres candidatas (abajo) se aceptan?

## Cambios a la biblia, código a código

«AMPLIAR» añade el bloque al final del código; «CAMBIAR» sustituye el código entero (o la frase indicada); «BORRAR» lo quita; «NUEVO» lo crea.

### 04_ACERO_HIERRO.md

**CAMBIAR** la nota de cabecera «S-HI-01 lo revisará el informe de Hierro» por:
```markdown
> Revisado el 2026-12-09 con `docs/INVESTIGACION/02_HIERRO.md` (S-HI-01 a S-HI-07).
```

**CAMBIAR** S-HI-01 entero y **NUEVO** S-HI-02 a S-HI-07:
```markdown
## S-HI-01 — Hierro como tirón recto con llegada (R05, R36)
- El tirón a un ancla va en línea recta hacia el pecho (canon). Su duración depende de la distancia, no de
  una fuerza: `t = clamp(0,35 + d / 45, 0,45, 1,05) s` (0,71 s a 16 m; 1,05 s a 32 m). Crucero ≤ 30 m/s,
  como el tope de un golpe de Acero.
- Perfil: arranque en 0,1 s; crucero; frenada en los últimos 2 m hasta ≤ 4 m/s, con el ruido de un
  aterrizaje suave (nunca un golpe contra la cornisa).
- Soltar antes de llegar corta la fuerza y conserva la velocidad.
- **Sin péndulo** (retirado el 2026-12-09: el canon tira recto y ningún referente de sigilo usa columpio).
  La fuerza solo actúa a lo largo de la línea: la velocidad lateral que traes no se frena, salvo un 50 %
  en los últimos 3 m para acertar el ancla.
- **Picado de Hierro:** es el Foco de travesía (S-AC-02) sobre un ancla baja y delante; sin regla propia.

## S-HI-02 — Posaderos y colgaderos (P06, R03, R36; aprobado por el director el 2026-12-09)
- **Posadero** (farola con caperuza, alero con remate, reja con travesaño, gárgola; plataforma ≥ 0,8 × 0,8 m):
  la llegada termina agachado y quieto encima (estado «posado»: silueta baja, pasos sin ruido). Se baja
  con Espacio o con otro tirón o empujón.
- **Colgadero** (gancho, viga, barandilla, cadena): la llegada termina colgado de una mano 1,2 m por
  debajo, con pose propia. Colgar no gasta uso (solo encendido). Soltar = caer; Espacio sube si hay un
  borde transitable a ≤ 1,5 m.
- El marcador lleva el icono de la llegada (pie o mano) antes de pulsar.

## S-HI-03 — Elegir el ancla: solo lo que se ve (P04, R36, R38)
- Solo se fija un ancla dentro de la pantalla (margen del 5 % hacia dentro).
- Tres estados del marcador: gris (fuera de alcance o sin visión), color del metal (usable), tachado
  (bloqueado o pesado).
- Si el ancla sale de la pantalla durante el tirón, el tirón sigue y aparece una flecha en el borde.
- Pulsar E sin objetivo válido: sonido seco de rechazo de 0,15 s y destello del marcador gris más cercano.
  Nunca una pulsación muda.
- Las líneas del Hierro son las del Acero (un solo HUD; el grosor dice ancla u objeto).

## S-HI-04 — Atraer objetos a la mano (R34, R35, R37)
- A ≤ 1,5 m de la mano, el objeto deja la física y un controlador lo lleva al punto de mano (0,5 m delante,
  cadera derecha) a ≤ 8 m/s en el último metro; captura con animación sin transición y sonido propio.
- Tope de velocidad por masa: moneda ≤ 25 m/s, arma ≤ 18 m/s, lingote de 6 kg ≤ 14 m/s; tope de duración
  0,8 s (si no llega, se acelera).
- Nunca atraviesa al jugador: con la mano ocupada o con más de 8 kg, se detiene a 1,2 m delante y cae
  (ruido, S-AC-14).
- Trayectoria visible con curva leve de 10–15° hacia la mano; el sonido sale del objeto.
- Lo atraído que golpea a un guardia en el trayecto lo aturde 1 s y hace ruido de impacto.
- Las monedas sueltas se recogen al llegar (recuperar no es una mecánica de sigilo).
- Lo que el mundo presenta como objeto pequeño debe ser un cuerpo rígido; si es estático, es un ancla.

## S-HI-05 — Hierro sobre guardias, por pieza (P11, S-AC-12 R6; desarme aprobado el 2026-12-09)
- Entrada: apuntar (clic derecho mantenido) + E sobre la pieza (E-3, S-AC-09).
- Nunca se arrastra al guardia entero. Detalle por pieza y masa: S-AC-12 R6.
- Tirar de un guardia o de su pieza genera ruido de 6–8 m alrededor de él.

## S-HI-06 — Contrapartida de posarse (P05, R03)
- Un guardia en búsqueda (alerta ≥ 0,5) mira el posadero más cercano a ≤ 15 m cada 8–12 s.
- Un posadero iluminado se ve desde abajo; uno apagado no (S-AC-11).
- El tirón no hace ruido, pero se ve: un guardia que mira el trayecto te ve.
- Trampas en los posaderos: con la progresión.

## S-HI-07 — Gasto y entradas del Hierro
- Encendido en la rueda: 0,2 u/s y muestra la vista. Tirar: 1,0 u/s más 0,5 u por pulsación.
  Valores de partida; se equilibran con el Acero en `05_CONTROLES.md`.
- E = travesía (elección asistida, S-AC-02). Clic derecho mantenido + E = acción sobre la pieza apuntada.
  El clic derecho deja de ser `iron_pull`.
```

**CAMBIAR** en S-AC-06 la fila «Aplastar (aplazado)» (ya aprobado el 2026-12-09) por: `| Aplastar | Apuntar + Q sobre un guardia debajo | S-AC-12 R5 |`.

**CAMBIAR** en S-AC-07 «atraer enemigos por pieza son del Hierro de acción (clic der.)» por «atraer piezas de enemigos es del Hierro de acción (apuntar + E, S-HI-05)».

**CAMBIAR** en la tabla de estado la fila «S-HI-01 | Cubierto por la llegada de Pass 22…» por «S-HI-01 a S-HI-07 | Pendiente (revisados el 2026-12-09, `02_HIERRO.md`)…».

**AMPLIAR** S-AC-12, antes de «Desbloqueable», con R6:
```markdown
- R6 (Hierro, 2026-12-09, `02_HIERRO.md` §6): arma de mano, casco o bolsa de un guardia desprevenido salen
  solos y llegan a tu mano (S-HI-04); el guardia queda desarmado y en sospecha, sin aturdir. Alerta: la pieza
  pesa lo que el guardia. Igual o más pesado que 60 kg → nada («PESADO» tachado); tú tampoco te mueves
  (director, 2026-12-09: se descarta la carga canónica hacia él). Más ligero → tambaleo de 0,8–1,2 m hacia ti y 1,0 s
  sin actuar, nunca arrastre al mantener; cae 2,5 s solo si choca o pierde el apoyo (R4); distancia final
  ≥ 2,5 m. El metal dentro del cuerpo nunca es diana.
```

### 00_INDICE.md

**CAMBIAR** «R01–R34» por «R01–R39» en la tabla de nomenclatura.

### 03_REFERENCIAS.md

**CAMBIAR** el título «# Referencias (R01–R34)» por «# Referencias (R01–R39)».

**NUEVO** al final de la sección F:
```markdown
**R35 — God of War (2018, Santa Monica).** El hacha que vuelve sigue una curva visible con tope de 1,5 s;
meneo de 0,1 s al empezar; captura con «0 tween time»; tres vibraciones (recuperar, vuelo, captura); golpea lo
que hay en el camino. → S-HI-04. [Game Developer](https://gamedeveloper.com/design/recalling-the-leviathan-axe)
**R36 — Sekiro (FromSoftware).** Gancho a puntos marcados: círculo que se pone verde al alcance; la mayoría te
deja encima y algunos te lanzan hacia delante; engancharte agachado te saca del sigilo al aterrizar. →
S-HI-01, S-HI-02, S-HI-03. [Activision](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice) ·
[Fextralife](https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook)
**R37 — Control (Remedy).** Se apunta en la dirección general del objeto hasta que aparece un resalte; el
objeto atraído flota junto a la mano hasta lanzarlo. → S-HI-04.
[Game Informer](https://www.gameinformer.com/index.php/2019/03/11/how-controls-gameplay-differs-from-past-remedy-games)
**R38 — Marvel's Spider-Man (Insomniac), GDC 2019.** Física con trampas para que el jugador vaya recto;
«no tener línea era mejor que tener una mala». ✗ Evitar el columpio en un juego de sigilo; sí conservar la
velocidad que trae el jugador. → S-HI-01, S-HI-03.
[GDC](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
**R39 — Attack on Titan (Omega Force).** Primero ignoraron la física y «no funcionó»; añadieron una curva a
una base lineal. → S-HI-01 (la línea pura sin inercia se siente mal).
[Inverse](https://www.inverse.com/article/20887-attack-on-titan-video-game-interview-controls)
```

**AMPLIAR** R03: «Gárgolas: verbo central del Predator, «a little bit overpowered» (blog sobre Asylum); Knight pone minas en ellas cuando te buscan. → S-HI-02, S-HI-06.» **AMPLIAR** R05: «→ S-HI-01 (llegada con frenada) y S-HI-05.» **AMPLIAR** R34: «Radio de captura y punto de sostén delante del jugador (24 + 2·radio u, tope 1000 u/s; se suelta si se desvía > 12 u). → S-HI-04.»

### 09_CHECKLIST.md

**NUEVO** Q-B09 y Q-B10 al final de la prioridad B (métricas aprobadas por el director el 2026-12-09; «pulsaciones mudas» no se aceptó como métrica y queda solo como regla de S-HI-03):
```markdown
- **Q-B09** Llegadas silenciosas ≥ 90 %: tirones a un posadero que llegan a ≤ 4 m/s sin ruido de golpe (S-HI-01;
  aprobada por el director el 2026-12-09).
- **Q-B10** Captura ≥ 95 %: lo atraído llega a la mano y nunca atraviesa al jugador, sin superar su tope por masa
  (S-HI-04; aprobada por el director el 2026-12-09).
```

## Tres métricas candidatas además de la fija

**La fija: menos de 1 objetivo no deseado por minuto.** Con el Hierro cuentan como no deseados:
- un tirón a un ancla distinta de la marcada;
- un tirón que se suelta en menos de 0,3 s y se repite;
- en la acción, una pieza distinta de la apuntada.

**Candidata 1 — Pulsaciones mudas: 0.** Toda pulsación de E sin efecto tiene aviso (sonido de rechazo o marcador). Se mide con el registro por pulsación: pulsaciones sin cambio de estado y sin aviso. Sale de Half-Life 2 (`SPECIAL3`) y de la GDC de Spider-Man.

**Candidata 2 — Llegadas silenciosas ≥ 90 %.** Porcentaje de tirones a un posadero que terminan con velocidad ≤ 4 m/s y sin ruido de golpe. Se mide con un bot sobre las anclas de la ciudad, en 100 tirones desde distancias de 8–32 m. Sale de Sekiro, de la precisión de Mark of the Ninja y del rebote criticado en Far Reach (R05).

**Candidata 3 — Lo atraído llega a la mano ≥ 95 % y nunca atraviesa.** En 100 tirones de lingote, moneda y arma, se cuentan las capturas en la mano y los cruces del cuerpo del jugador (0). También se registra el pico de velocidad (≤ tope por masa). Sale de God of War y Half-Life 2.

## Lo que sigue sin verificar y sin probar

**Nada de este informe lo ha jugado una persona.** Las medidas vienen de una sonda sin pantalla, con el objetivo fijado a mano. La elección asistida no participó, así que no hay datos de objetivos no deseados del Hierro. Los costes en la HD 620 son estimaciones. El colgadero, el posadero, el radio de captura y los topes no se han probado en el motor. No se sabe cuántas veces tira el jugador por minuto.

**Canon sin verificar** (detalle en `hierro_canon.md`):
- Las escenas de El Imperio Final en que Vin y Kelsier se encaraman tirando de clavos o barras.
- La recuperación de monedas tirando de ellas («Pulling the coins back to her hand», solo un fragmento).
- Que quemar Hierro muestre las mismas líneas que el Acero.
- Los alcances numéricos.
- Las WoB del Arcanum (wob.17thshard.com no resuelve en esta sesión; coppermind.net y 17thshard.com, 403).
- La terminología de la edición española.

**Referentes sin cifras o sin verificar:**
- Ningún referente publica alcance ni velocidad del gancho o del tirón: Arkham, Sekiro, Syndicate, Far Reach (las cifras que circulan son de un mod), Jedi, Control y Mark of the Ninja.
- El estado «tachado» de Sekiro y el desarme con la Fuerza en los juegos Jedi no tienen fuente.
- La equivalencia de unidades de Half-Life 2 (1 u ≈ 2,54 cm) está en la Valve Developer Wiki, que dio 403.
- Que tirar de un enemigo «no es sigiloso» en Dishonored 2 sale de la wiki de fandom vía buscador; Game Informer solo dice que se atrae «as a human shield or for a quick assassination».
- Las gárgolas «a little bit overpowered» vienen de un blog sobre Arkham Asylum en Game Developer, no de los desarrolladores. Las minas de Arkham Knight en los puntos de vigilancia solo aparecen cuando los enemigos ya saben que estás.

**Webs que rechazaron el acceso automático** y no se intentaron esquivar: coppermind.net, wob.coppermind.net, fandom.com, 17thshard.com, TV Tropes, writeups.org, Macmillan, Valve Developer Wiki, StrategyWiki, Destructoid, GameSpot, Twinfinite, Shacknews y PC Gamer (sin cuerpo).

## Conclusión

El Acero tenía un problema de intención. El del Hierro es de **llegada**: el tirón actual sabe ir, pero no sabe terminar. Llega a 26 m/s contra la cornisa, deja colgado al jugador sin postura, devuelve los objetos como balas y trae a los guardias hasta los pies. Las propuestas no añaden ningún verbo y casi no tocan la física. Todas cambian el final de un movimiento que ya existe:
- un tirón que frena,
- un ancla que dice si te posa o te cuelga,
- un objeto que entra en la mano,
- un guardia que pierde el arma en vez de perder el suelo.

Con E-3 ya aprobado, el reparto queda limpio. E te lleva a un sitio, y apuntar + E le quita algo a alguien. El Foco de travesía da el picado sin regla aparte.

Hay tres cosas que hacer antes de seguir:
1. Que el director decida las cuatro preguntas de arriba.
2. Una sonda con la elección asistida real, para medir los objetivos no deseados del Hierro.
3. Probar en el motor el radio de captura con el lingote del tutorial, que es el caso más visible del fallo actual.
