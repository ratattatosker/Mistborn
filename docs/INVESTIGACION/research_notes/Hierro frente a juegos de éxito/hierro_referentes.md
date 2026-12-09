# Hierro frente a juegos de éxito: tirar hacia un ancla, atraer objetos, tirar de enemigos

> Nota (2026-12-09): escrito antes de aplicar E-3; donde dice «Shift + clic derecho», manda «apuntar + E». Las correcciones de la ronda de verificación están en `hierro_verificacion.md` y ya se aplicaron en `02_HIERRO.md`.

Investigación del 2026-12-09. Solo investigación; no se ha tocado el repositorio.
Marco del proyecto: juego de sigilo en tercera persona; prioridad **sigilo > combate > moverse**.
El canon de control ya decidido en `01_ACERO.md` (P12) dice que Acero y Hierro empujan y tiran **en línea recta**.

**Leyenda.**
- **VERIFICADA**: leí la fuente en esta sesión.
- **VERIFICADA (previa)**: la verificó la investigación del Acero (`docs/INVESTIGACION/01_ACERO.md`). No la he releído hoy.
- **SIN VERIFICAR**: no pude leer la fuente (403, contenido vacío o solo un resumen del buscador). Se da la URL.

Ningún número de este documento se ha inventado. Donde un referente no publica un dato, se dice.

---

## Problemas medidos hoy (dados por el encargo)

| # | Problema | Verbo |
|---|----------|-------|
| H1 | Tirar hacia un ancla tarda 0,9 s a 16 m, 1,2 s a 24 m y 1,5 s a 32 m, con un pico siempre de 26 m/s. Con plataforma sube encima; sin ella cuelga 1,4 m por debajo mientras se mantiene la tecla. | (a) |
| H2 | No hay péndulo. En caída con velocidad lateral, la velocidad tangencial baja de 11 a 6 m/s y el jugador va en línea recta al punto. | (a) |
| H3 | Un ancla fijada fuera de la pantalla no hace nada, sin aviso. | (a) |
| H4 | Un lingote de 6 kg llega a 59–85 m/s, atraviesa al jugador y oscila como un yoyó. No hay «atrapar en la mano». | (b) |
| H5 | Tirar de la coraza arrastra al guardia hasta 0,6 m del jugador y lo aturde siempre. | (c) |

---

## Tabla resumen

| Referente | Verbo | Qué hace (dato clave) | Cómo elige | Feedback | Freno al abuso | Lección para el Hierro |
|---|---|---|---|---|---|---|
| **Batman Arkham** | a, c | Puntos de vigilancia (gárgolas) en casi todas las salas Predator; batgarra que desequilibra, desarma (mejora) o tira para aturdir | Puntos marcados; la batgarra tira de enemigos con un artilugio aparte | Modo detective | Escáneres, minas en los puntos de vigilancia y drones (Knight); las gárgolas se consideran «algo OP» | Posarse es un verbo de sigilo. El enemigo necesita contramedidas. Tirar de un guardia lo desequilibra, no lo arrastra |
| **Dishonored 1** | a | Blink: mantener clic derecho para ver el icono, soltar para ir; nivel 2 da más alcance | Icono apuntado con la cámara, también a salientes | Icono de destino antes de soltar | Alcance corto (10/15 m, sin verificar) | Se ve el destino antes de comprometerse |
| **Dishonored 2 (Far Reach)** | a, b, c | Tira de Emily hacia un punto (no teletransporta); con mejoras atrae objetos que se atrapan en el aire, y también enemigos | Retícula | Visible durante el trayecto | Los guardias la ven en tránsito; tirar de un enemigo no es sigiloso y alerta a los cercanos | Viajar visible es el coste de sigilo. Atraer a la mano es «atrapar en el aire» |
| **Jedi: Fallen Order / Survivor** | b, c | Tirar de enemigos y objetos con un toque; mejoras para sujetar a dos, vencer a los «más resistentes» y obligarles a disparar | Fijado de objetivo | — | Clases de resistencia: los pesados resisten salvo mejora | El resultado depende de una clase visible, no de la masa continua |
| **God of War 2018** | b | Hacha que vuelve en curva, con tope de 1,5 s, 0,1 s de «meneo», daño en el camino y captura con fotogramas fijos | Una tecla, sin apuntar | Sonido 3D en el hacha, tres vibraciones y un temblor de cámara | — | Duración con tope, curva visible, atrapar con animación y daño al pasar |
| **Half-Life 2 (gravedad)** | b | Atrae desde 1000 u y engancha a 250 u. Sostiene a 24 + 2·radio u del jugador, con un tope de 1000 u/s; suelta si se desvía más de 12 u | Rayo, casco de 8 u y cono 0,97 | Sonido de rechazo si no puede | `maxmass` 250 y tope de velocidad | **Radio de captura**: cerca, el objeto deja la física y pasa a un controlador con tope de velocidad |
| **Control (Launch)** | b | Se apunta en su dirección hasta que aparece un resalte; arranca objetos de las paredes (extintores) | Cámara + resalte tenue | Resalte | Energía (unas 3 lanzadas, según un speedrunner); pesados solo debilitados | El resalte antes de usar evita objetivos no deseados |
| **Sekiro** | a | Gancho a puntos fijos: marcador gris, que se vuelve verde al alcance; algunos puntos lanzan hacia delante | Puntos marcados; L2 | Círculo gris o verde (tachado si está bloqueado, sin verificar) | Solo puntos marcados; desde agachado, sales del sigilo al aterrizar | El estado del ancla se ve **antes** de pulsar |
| **AC Syndicate** | a | Lanzacuerdas a tejados para subir y tirolinas | Automático | — | — | Se critica que no se entienda por qué llega a unos tejados y a otros no |
| **Spider-Man (Insomniac)** | a | Zip a punto y *point launch* fusionados en L2+R2. Balanceo físico con trampas invisibles; menos de 30 m/s de media | Puntuación ponderada; se descartan los malos | Mira blanca en lo que admite zip | «Mejor ninguna línea que una mala» | Pivote trucado, sin línea mala, puntos marcados |
| **Just Cause** | a, c | Gancho a superficies; JC2 a 80 m | Retícula | — | — | Alcance largo; en sigilo no sirve de modelo |
| **Mark of the Ninja** | a | Gancho de punto a punto, preciso, a puntos predeterminados y marcados | Puntos marcados | Arte legible | — | Para sigilo, el gancho preciso a puntos marcados |
| **Bionic Commando / AoT** | a | Columpio con habilidad, con retícula manual y algo de margen. AoT: «hubo que añadir un columpio curvo a los movimientos lineales» | Retícula / fijado | — | AoT: obstáculos que se esquivan solos | El columpio es un juego de movimiento; no encaja con el canon recto |
| **Thief** | a | Flecha de cuerda solo en vigas marcadas con cuerda blanca (TDP) | Superficies marcadas | Marca visual | Material limitado | Anclas legibles por su aspecto |

---

## 1. Batman: Arkham (gancho, gárgolas o puntos de vigilancia, batgarra)

**Qué hace.**
- En Asylum, la mayoría de las salas «predator» tienen varias gárgolas que se alcanzan con el gancho para seguir sin ser visto y planear el ataque (resumen de búsqueda de la wiki de Arkham; **SIN VERIFICAR**: fandom, no se ha leído). Un análisis de diseño lo confirma desde fuera: las salas predator están «muy bien diseñadas, con caminos, rejillas, paredes rompibles y gárgolas», pero «las gárgolas son un poco OP», y solo una sección de la campaña intenta quitártelas «poniéndoles trampas» ([Game Developer, Arkham design analysis part 1](https://gamedeveloper.com/design/batman-arkham-design-analysis-part-1-), **VERIFICADA**).
- Otra reseña de diseño describe salas «con gárgolas en el techo donde Batman puede posarse», desde las que cuelga enemigos con una cuerda y por las que huye cuando lo detectan abajo. En esas salas, los enemigos se comportan distinto y adaptan sus gritos ([Game Developer, Game design review: Arkham Asylum](https://gamedeveloper.com/design/game-design-review-batman-arkham-asylum), **VERIFICADA**).
- Los enemigos escalan por estados: calma, búsqueda y «aterrorizados», cuando van en parejas y se dan la vuelta; solo en este último hacen giros de 180° ([Game Developer, parte 1](https://gamedeveloper.com/design/batman-arkham-design-analysis-part-1-), **VERIFICADA**).
- **Contramedidas (Knight).** Inhibidor del modo detective; escáner que te localiza si abusas del modo detective, con una barra de aviso en el centro de la pantalla; **minas de proximidad en el suelo o en los puntos de vigilancia**; torretas; drones Boa; y granadas a los conductos ([GamerGuides, Predator sequences](https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences), **VERIFICADA**). Desde los puntos de vigilancia se hacen derribos invertidos, y saltar entre ellos sirve para perder la atención tras ser detectado (misma fuente, **VERIFICADA**).
- **Batgarra.** En combate, «desequilibra temporalmente a un enemigo». Con mejoras, desarma o atrae al enemigo para aturdirlo rápido ([GamerGuides, Gameplay basics](https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics), **VERIFICADA**). La mejora «Disarm and Destroy» destruye el arma (resumen de búsqueda de Prima; **SIN VERIFICAR**, [Prima](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/close-combat-upgrades)). En Asylum, el enemigo atraído siempre caía; desde City «mantiene el equilibrio» salvo que toque algo mientras se tambalea. También sirve para tirar a enemigos desde cornisas (**SIN VERIFICAR**: wiki fandom, [Batclaw](https://arkhamcity.fandom.com/wiki/Batclaw)). Tirar de uno mismo (gancho) y tirar de otro (batgarra) son artilugios con entradas distintas (**VERIFICADA (previa)**, GottaBeMobile).
- **Números.** Ninguna fuente leída da alcance ni velocidad del gancho. Ni Asylum ni Knight publican esas cifras: no hay dato.

**Qué aprendemos.** Posarse en lo alto es el verbo central del sigilo, como ya decidió el director. Pero si no tiene coste, rompe el juego («OP»), y Arkham lo corrige con contramedidas del enemigo sobre los propios puntos (minas, escáneres). Tirar de un guardia lo **desequilibra en el sitio**; no lo arrastra hasta ti. Solo cae si hay un borde o si choca con algo.

## 2. Dishonored 1 y 2 (Blink, Far Reach)

**Qué hace.**
- **Blink (D1).** «Mantén el botón derecho para activar el icono de destino, apúntalo con el ratón y suelta para hacer Blink. Apunta el icono a salientes para alcanzar sitios más altos.» El nivel 2 da más alcance ([manual de Dishonored en Steam, PDF](https://store.steampowered.com/manual/205100), **VERIFICADA**). Alcance de 10 m en el nivel I y de 15 m en el nivel II, en forma de «esfera achatada», más ancha en horizontal (**SIN VERIFICAR**: wiki fandom vía buscador; no se usó el espejo).
- **Far Reach (D2, Emily).** Un poder de agarre: Emily tiene que agarrar un objetivo para ser arrastrada, así que **no teletransporta**. Cruza la pantalla rápido, pero **los enemigos pueden verla en tránsito**, y perder a un perseguidor puede costar 3 o 4 usos. Con mejoras, atrae objetos hacia sí, lo que agiliza registrar una sala. También puede esquivar un objeto lanzado para que golpee a un enemigo, o atraer enemigos como escudo humano o para asesinarlos rápido ([Game Informer, poderes de D2](https://gameinformer.com/b/features/archive/2016/05/09/breaking-down-the-new-and-enhanced-powers-of-dishonored-2.aspx), **VERIFICADA**).
- Según la wiki, «Pull Objects» acerca objetos para atraparlos en el aire (también cuerpos), y «Pull Enemies» los atrae y los mata o incapacita en el aire. Atraer a un enemigo **no es sigiloso** y hace reaccionar a los cercanos. No funciona a través de cristal, y en zonas con gente tiende a engancharse a ellos en lugar de a la superficie deseada. El alcance es el mismo que el de Far Reach (**SIN VERIFICAR**: resumen de búsqueda de la wiki fandom). Los incrementos de alcance de 2,5 m en horizontal y 8–9 m en vertical son de un **mod**, no del juego base (**SIN VERIFICAR**, [Nexus](https://nexusmods.com/dishonored2/mods/76)).

**Qué aprendemos.**
- Ver el destino antes de soltar (D1) es lo opuesto a H3.
- El tránsito visible (D2) es el coste de sigilo natural de tirar de uno mismo: no hace falta añadir otro.
- Atraer a un enemigo debe hacer ruido o alertar, porque no es sigilo.
- La queja de «se engancha a los enemigos cuando quería la superficie» es el mismo problema que el encargo describe (objetivos no deseados). Separar entradas lo evita, como ya decidió el director: Shift + clic derecho para enemigos.

## 3. Star Wars Jedi: Fallen Order / Survivor (Force Pull)

**Qué hace.**
- En Fallen Order, un toque atrae objetos y enemigos. Un combo conocido: Ralentizar el disparo y Tirar del soldado que lo disparó, para que el disparo le alcance (resúmenes de la wiki y de GameSpot; **SIN VERIFICAR**: GameSpot dio 403).
- En Survivor, las mejoras de Tirar son las siguientes ([mp1st, árbol completo](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed), **VERIFICADA**):
  - Wrenching Pull: acerca a **grupos** de enemigos.
  - Twin Pull: mientras sujetas a uno, sujeta a un segundo.
  - Unrelenting Pull: «mantén L2 para afectar a los enemigos más grandes y más resistentes a la Fuerza».
  - Redirected Strength: obliga al enemigo sujeto a disparar su arma, solo humanoides.
- No he encontrado ninguna fuente de un **desarme** con Tirar en Fallen Order ni en Survivor. Los resultados de búsqueda tampoco lo mencionan.
- Los enemigos pesados resisten por complexión, la Fuerza puede sacar a cualquiera de un borde, y la resistencia se vence con una mejora (**VERIFICADA (previa)**, Android Central, TechRadar).
- **Números.** No se encontró alcance ni velocidad.

**Qué aprendemos.** El efecto sobre un enemigo depende de una **clase visible** (ligero, resistente o pesado). Para el pesado hay una respuesta alternativa útil: el entorno y las piezas. Tirar «sujeta» al enemigo en lugar de arrastrarlo hasta los pies del jugador.

## 4. God of War 2018 (recuperar el hacha)

**Qué hace** (blog del diseñador principal de sistemas, Vince Napoli: [Game Developer, Recalling the Leviathan Axe](https://gamedeveloper.com/design/recalling-the-leviathan-axe), **VERIFICADA**):
- **Primera versión:** vuelo recto a la mano con aceleración y velocidad máxima fijas. Si el hacha estaba lejos la espera era larga, y a menudo el jugador **no la veía venir**.
- **Solución:**
  - Una **curva** desde el punto de recuperación hasta la mano.
  - Gira limpio y solo se orienta bien «en el último segundo».
  - Velocidad base y aceleración, más un **tope duro**: si el vuelo fuera a durar «más de 1,5 segundos», se sube la velocidad lo necesario.
- **Meneo.** Durante «los primeros 0,1 segundos» el hacha se sacude antes de volar. Antes era más largo y los jugadores lo sentían lento, hasta el punto de creer que había retraso de entrada; acelerar el vuelo no lo arreglaba.
- **Daño en el camino.** La trayectoria de vuelta pasa por los enemigos con «un ángulo bastante cerrado». Un pomo tardío la amplía a «¡180 grados!».
- **Atrapar.** Los momentos de recuperación y de captura usan fotogramas concretos con «0 de transición». Se puede mover, bloquear o esquivar mientras vuelve. La captura debía sentirse casual pero con inercia, sin sugerir que el hacha pesa demasiado para Kratos.
- **Feedback.**
  - El emisor de sonido va en el hacha y está ligado a su velocidad de giro.
  - **Tres vibraciones**: al recuperar, en el vuelo y al atrapar.
  - Un pequeño temblor de cámara al recuperar.
- Push Square confirma la curva que «se ajusta sutilmente para golpear enemigos en el camino» ([Push Square](https://www.pushsquare.com/news/2018/04/heres_why_recalling_kratos_leviathan_axe_in_god_of_war_feels_amazing), **VERIFICADA**).
- **Números no publicados:** la velocidad base y la aceleración.

**Qué aprendemos (H4).** Es el caso exacto del lingote: lo que vuela hacia el jugador necesita un **tope de tiempo** (no de fuerza), una trayectoria **visible**, una **llegada fija a la mano** con animación y tres golpes de feedback (inicio, vuelo y captura). El daño a lo que hay en el camino es un efecto secundario deseable en combate. En sigilo, ese mismo daño es **ruido**.

## 5. Half-Life 2 (pistola de gravedad)

Datos del código fuente de Valve ([weapon_physcannon.cpp, source-sdk-2013](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp), **VERIFICADA**):

| Parámetro | Valor | Qué hace |
|---|---|---|
| `physcannon_tracelength` | 250 u | Distancia de **enganche** |
| Rayo de búsqueda | `TraceLength() * 4` = 1000 u | Distancia desde la que **atrae** |
| Enganche | fracción del rayo ≤ 0,25 | Por encima, el objeto solo se atrae |
| `physcannon_pullforce` | 4000 (mega: 8000) | Fuerza de atracción |
| `physcannon_cone` | 0,97 | Cono de búsqueda si el rayo falla (≈14°) |
| Casco de respaldo | ±4 u | Si el rayo no da en nada |
| `physcannon_maxmass` | 250 | Tope de masa |
| `m_shadow.maxSpeed` | 1000 u/s | Tope de velocidad del objeto sostenido; baja con la masa por encima de `maxmass` |
| Punto de sostén | 24 + 2·radio u delante del jugador | Dónde queda el objeto |
| Gracia | 1 s (`m_errorTime = -1.0`) | Antes de acumular error |
| Soltar | error > 12 u | El objeto se suelta solo |
| Sonido de rechazo | `SPECIAL3` | Si no se puede coger |

- La fuerza de atracción se escala por `(masa + 0,5) / 50` cuando la masa es menor de 50. Así, un objeto ligero no sale disparado: la aceleración queda parecida para cualquier masa ligera (lectura del código).
- **Conversión aproximada:** 1 u de Source ≈ 1 pulgada (2,54 cm). Con esa equivalencia, el enganche queda a unos 6,4 m, la atracción a unos 25 m y el tope a unos 25 m/s. La equivalencia exacta está en la wiki de desarrolladores de Valve, que dio 403 (**SIN VERIFICAR**, [Valve Developer Wiki](https://developer.valvesoftware.com/wiki/Weapon_physcannon)).

**Qué aprendemos (H4).** La pistola de gravedad nunca deja que un objeto atraído «cruce» al jugador. Lejos, aplica una fuerza moderada. Dentro del **radio de captura**, el objeto deja de ser un proyectil y pasa a un **controlador** que lo lleva a un punto fijo delante del jugador, con velocidad limitada. Si algo lo desvía demasiado, lo suelta. Ese es el «atrapar en la mano» que falta.

## 6. Control (Launch)

**Qué hace.**
- Para levantar y lanzar, «apuntas la cámara en su dirección general hasta que aparece un resalte tenue alrededor del objeto» ([Game Informer, 2019](https://www.gameinformer.com/index.php/2019/03/11/how-controls-gameplay-differs-from-past-remedy-games), **VERIFICADA**).
- Se pueden coger piezas sueltas («solo un trípode o su cámara») y arrancar objetos de la pared, como extintores (misma fuente, **VERIFICADA**).
- Mantener el botón coge automáticamente el objeto más cercano (Game Informer según el buscador; **SIN VERIFICAR**: no está en el artículo leído). El hormigón se arranca de suelos y paredes «en un apuro» (**SIN VERIFICAR**: GameSpot dio 403).
- Contra pesados, solo funciona si están debilitados ([Gamepressure](https://www.gamepressure.com/control/character-development/z0c607), **VERIFICADA**). La energía da unas «tres lanzadas» antes de recargar, según un speedrunner (**SIN VERIFICAR**, PC Gamer, resumen de búsqueda).
- **Números:** no hay alcance ni velocidad publicados.

**Qué aprendemos.** El objeto atraído **flota junto a la mano** hasta que se lanza: un estado «sostenido», no un proyectil que te atraviesa. El resalte antes de pulsar evita objetivos no deseados.

## 7. Sekiro (gancho)

- Los puntos de gancho son círculos y se vuelven **verdes** cuando están al alcance ([Activision, soporte](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice), **VERIFICADA**).
- La mayoría te deja encima del punto; algunos, marcados de otra forma, te lanzan hacia delante. Va en L2/LT. Los enemigos pueden golpearte durante el gancho, y engancharte desde agachado te saca del sigilo al aterrizar ([Fextralife](https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook), **VERIFICADA**).
- Algunos jefes son objetivo del gancho (misma fuente, **VERIFICADA**).
- El estado «tachado» (bloqueado o con mal ángulo) aparece en guías (**SIN VERIFICAR**: Twinfinite, 403).
- **Alcance:** ninguna fuente da un número. Que el alcance empeore con el daño es la anécdota de un foro (**SIN VERIFICAR**).

**Qué aprendemos (H1, H3).** Hay tres estados visibles **antes** de pulsar: fuera de alcance, usable y bloqueado. La llegada se resuelve según el tipo de punto (posarse o salir lanzado), no según la física.

## 8. Assassin's Creed Syndicate (lanzacuerdas)

- Lo añadieron por la ciudad: «carruajes, trenes, barcos y el lanzacuerdas apuntaban a una ciudad enorme con buenas distancias» ([Game Developer, transcripción de Dumont](https://www.gamedeveloper.com/design/the-world-design-of-assassin-s-creed-syndicate-full-transcript), **VERIFICADA**).
- El equipo dudó por quitar peso al parkour, que es «un núcleo de la saga» ([Game Informer, Afterwords](https://www.gameinformer.com/b/features/archive/2015/11/11/afterwords-assassins-creed-syndicate.aspx), **VERIFICADA**).
- Un reseñista se frustra porque no entiende por qué llega a chimeneas lejanas y no a un tejado cercano (**VERIFICADA (previa)**, PC Gamer).
- **Alcance:** ninguna fuente lo da.

**Qué aprendemos.** La regla de qué es ancla y hasta dónde llega debe leerse en el mundo. Si no, el gancho frustra.

## 9. Spider-Man (Insomniac): zip a punto y columpio

Fuente: [GDC 2019, Doug Sheahan, «Concrete Jungle Gym»](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf), **VERIFICADA** (texto extraído del PDF).
- **Zip y point launch.** El *point launch* nació porque el «web tunnel» tenía límites. Es un zip a un punto encima de un objeto, con un rebote instantáneo, y se entra y sale **desde cualquier dirección**. Como solo necesita un punto, se puede colocar en muchos más sitios. Varios movimientos que el jugador sentía como «la misma acción» se fusionaron en L2+R2, y el zip a pared pasó a ser solo en modo apuntar para que su selección no chocara.
- **Columpio.** Es físico (gravedad y tensión), con trampas invisibles:
  - **Pivote desplazado.** El pivote de simulación se separa de la pared para ir recto, y el ancla visible se queda en la pared; luego vuelve a su sitio. Motivo: los jugadores sentían que era «imposible columpiarse en línea recta» y hacían zigzag.
  - **Altura del ancla.** Se exige una altura mínima del ancla sobre el jugador, y en secreto se deja que el ancla de simulación suba por encima del borde del edificio.
  - **Esquiva de obstáculos.** Un cono de pruebas por delante empuja al jugador a izquierda o derecha.
  - **Cuerda y media.** La cuerda se alarga a alta velocidad para que el tiempo en ella sea constante. La media debe quedar **por debajo de 30 m/s** por el streaming.
- **Selección.** Los puntos se puntúan y se descartan los que desviarían demasiado: «**no tener línea era mejor que tener una mala**, porque caer da más continuidad que el cambio brusco de una línea mala».
- **Feedback.** El historial de depuración guarda la entrada, la cámara y la velocidad en cada selección. Si las trampas se alejaban mucho de la física, los jugadores lo notaban y reaccionaban mal. La cámara se queda atrás con un muelle en los movimientos explosivos, como el zip y el point launch.
- Lo que admite zip lleva una mira blanca (**VERIFICADA (previa)**, Screen Rant).
- En Spider-Man 2, la asistencia del columpio es un deslizador de 10 niveles (**VERIFICADA (previa)**, GamesRadar).

**Por qué columpio.** Spider-Man es un juego **de movimiento** y su fantasía es el balanceo. Aun así, el equipo tuvo que trucar la física para que el resultado se acercara a la intención del jugador: ir recto.

## 10. Just Cause (gancho)

- En Just Cause 2 el gancho llega a superficies a menos de 80 m. En la Unlimited Edition de JC3, el alcance sube un 50 %. En JC4, un mod cita un valor por defecto de 80 (**SIN VERIFICAR**: resúmenes de búsqueda; Shacknews y PC Gamer devolvieron páginas sin texto útil).
- **Qué aprendemos.** El gancho de Just Cause está pensado para el caos y el alcance largo. No sirve de modelo de sigilo; solo como techo de distancia.

## 11. Mark of the Ninja (gancho en sigilo 2D)

- Gancho a **puntos predeterminados y marcados**, más rápido y silencioso que correr. El diseñador principal, Nels Anderson, lo describe como una herramienta de movimiento «de punto a punto muy precisa» (**SIN VERIFICAR**: resúmenes de búsqueda; Destructoid dio 403).
- El juego solo se entendió cuando el efecto de sonido coincidió con el radio del ruido (**VERIFICADA (previa)**, Game Informer).
- **Números:** no hay.

**Qué aprendemos.** En sigilo, el gancho es **preciso y predecible**: se sabe exactamente dónde vas a acabar.

## 12. Péndulo frente a línea recta

| Juego | Columpio | Por qué |
|---|---|---|
| Spider-Man | Sí, físico con trampas | Es su fantasía; aun así, truca el pivote para ir recto (GDC, **VERIFICADA**) |
| Bionic Commando (2009) | Sí, con habilidad y retícula manual, con «algo de margen» | Sin salto en el original; el columpio **es** el juego ([Engadget](https://www.engadget.com/2008-01-11-bionic-commando-swing-mechanics-explained.html), **VERIFICADA**) |
| Attack on Titan (Omega Force) | Curva añadida a una base lineal | Primero ignoraron la física y «no funcionó». Con física pura «perderíamos la comodidad». Por el anime añadieron «un columpio curvo a los movimientos lineales» y esquiva automática de obstáculos ([Inverse](https://www.inverse.com/article/20887-attack-on-titan-video-game-interview-controls), **VERIFICADA**) |
| AoT, juegos de fans (Swammy) | Ganchos físicos | Se elogia la sensación de peso; un comentario se queja de que el ancla se engancha a la espalda del titán (**SIN VERIFICAR**, resúmenes) |
| Sekiro, Arkham, Syndicate, Mark of the Ninja, Far Reach | **No**: trayecto dirigido a un punto | Llegar a un sitio concreto es lo que importa (sigilo y posición) |

**Conclusión.** Los columpios viven en juegos cuyo núcleo es moverse. Los juegos de sigilo y de posición usan trayectos dirigidos a un punto. El canon del Hierro, que tira en línea recta, apunta igual. Lo que sí sale de AoT y Spider-Man es esto: la **línea pura sin inercia se siente mal**. Hace falta conservar parte de la velocidad que trae el jugador, aunque no haya cuerda.

## 13. Thief (flecha de cuerda)

- En The Dark Project, la flecha de cuerda solo se clava en vigas con **cuerda blanca enrollada**, y la flecha se recupera. Thief II añade la flecha de enredadera, que también vale para rejas (**SIN VERIFICAR**: resúmenes de búsqueda de ludo.guide y de la wiki fandom).
- **Qué aprendemos.** El ancla se lee por su aspecto, igual que lo serían faroles, rejas y aleros con metal visible.

---

## Qué aprendemos para el Hierro (propuestas numéricas iniciales)

Todo son números **de partida** para medir en Godot, no valores cerrados. Cada propuesta indica el problema que ataca y el referente del que sale.

### A. Tirar hacia un ancla (H1)
1. **Duración por tiempo, no por fuerza** (God of War: tope de 1,5 s).
   - Fórmula: `t = clamp(0,35 + d / 45, 0,45, 1,05) s`.
   - Resultado: unos 0,7 s a 16 m, 0,88 s a 24 m y 1,05 s a 32 m, frente a los 0,9 / 1,2 / 1,5 s de hoy.
   - La velocidad pico pasa a ser variable, de unos 22 a 34 m/s. Tope recomendado: 30 m/s, que es la media de Spider-Man por streaming; aquí sirve como referencia de legibilidad.
2. **Perfil de velocidad.** Arranque de 0,1 s, como el meneo de GoW y su «arranque sin retraso percibido». Crucero después. Frenada en los últimos 2 m hasta ≤ 4 m/s para aterrizar **sin ruido**, porque el sigilo va primero. El trayecto se ve: es el coste de sigilo de Far Reach, así que no añadir otro.
3. **Llegada según el tipo de ancla**, no según la física (Sekiro: posarse o salir lanzado):
   - **Posadero** (farol, alero o reja con plataforma): sube encima y queda posado. Es el verbo gárgola de Arkham.
   - **Colgadero** (sin plataforma): cuelga a 1,4 m, como hoy. Soltar deja caer. Mantener 0,4 s más con el salto encima lo convierte en «subir» si hay geometría.
   - Con la tecla soltada antes de llegar se conserva la velocidad, que ya es una decisión del director.
4. **Coste en sigilo del posadero** (Arkham, gárgolas «OP»). Los guardias en búsqueda miran a los posaderos cercanos. Proponer que en alerta revisen 1 posadero cada 8–12 s, para medir. Las contramedidas de nivel (trampas o farol apagado) se dejan para después.

### B. Inercia y «péndulo» (H2)
5. **Sin columpio**, por canon (línea recta) y por referentes de sigilo.
6. **No destruir la velocidad tangencial.** Hoy baja de 11 a 6 m/s.
   - Aplicar la fuerza **solo a lo largo de la línea** y no restringir la tangencial. Resultado: una curva natural, no un péndulo.
   - Amortiguar la tangencial al 50 % solo en los últimos 3 m, para acertar en el ancla.
   - Es el mismo principio que el pivote trucado de Spider-Man: la física manda hasta que estorba la intención.
   - Métrica: la velocidad tangencial al 50 % del trayecto debe ser ≥ 9 m/s cuando se entra a 11 m/s.

### C. Ancla fuera de pantalla (H3)
7. **Elegibilidad.** Solo se puede **fijar** un ancla que esté en el frustum con un margen del 5 %, o en un cono de ±35° de la cámara. Ver el destino antes es la regla de Dishonored y Sekiro; «mejor ninguna línea que una mala» es la de Spider-Man.
8. **Tres estados del marcador**, como Sekiro: gris (fuera de alcance), color del metal (usable) y tachado (bloqueado).
9. Si un ancla ya fijada sale de la pantalla durante el tirón, **sigue tirando** y muestra una flecha en el borde. Si la tecla no tiene objetivo válido, **sonido de rechazo** de 0,15 s, como el `SPECIAL3` de HL2. Nunca «no hace nada» en silencio.

### D. Atraer objetos a la mano (H4)
10. **Radio de captura** (Half-Life 2).
    - Lejos, el objeto vuela.
    - Al entrar a **1,5 m** de la mano, deja la física y pasa a un controlador que lo lleva al **punto de mano** (0,5 m delante y a la altura de la cadera derecha).
    - Velocidad limitada en el controlador: ≤ 8 m/s en el último metro.
    - Captura con animación de 0 de transición (GoW).
11. **Tope de velocidad por masa**, no por fuerza. Monedas ≤ 25 m/s; lingote de 6 kg ≤ 14 m/s; arma ≤ 18 m/s. Tope de duración de 0,8 s: si no llega, se acelera, como en GoW.
12. **Nunca atraviesa.** Si la mano está ocupada, o el objeto supera 8 kg, se detiene a 1,2 m delante y cae al suelo. Eso hace **ruido**, y en sigilo es un riesgo útil.
13. **Trayectoria visible.** Una curva leve de 10–15° hacia la mano, nunca a la cara. Emisor de sonido en el objeto. Feedback en tres golpes: arranque, vuelo y captura (GoW).
14. **Daño o ruido en el camino** (GoW). Si el objeto golpea a un guardia al volar, lo aturde 1 s **y** genera ruido de impacto. Es combate, no sigilo, y debe notarse.

### E. Tirar de enemigos (H5)
15. **Desequilibrar, no arrastrar** (Arkham: «desequilibra temporalmente»; Jedi: clases de resistencia).
    - **Guardia sin coraza** (más ligero que tú, regla de 60 kg de `01_ACERO.md`): tambaleo de 0,8–1,2 m hacia ti y 1,0 s sin poder actuar. Solo **cae** (aturdimiento) si choca con algo o hay un borde, como la batgarra desde City.
    - **Guardia con coraza** (más pesado): se inclina 0,2–0,3 m. Sin aturdimiento. Si hay un borde a menos de 1 m detrás, cae, como el empujón de Jedi junto a un borde.
    - **Distancia mínima** tras el tirón: ≥ 2,5 m. Nunca 0,6 m.
16. **Pieza del equipo** («depende de qué parte se tira», decisión del director).
    - **Arma:** desarme. El arma vuela hacia ti con las reglas de D, como el Disarm Firearm de Arkham.
    - **Casco u hombrera ligera:** se arranca. El guardia queda alerta y sin aturdir.
    - **Coraza:** regla 15.
17. **Ruido y alerta.** Tirar de un guardia no es sigilo (Far Reach). Genera un radio de ruido de 6–8 m, para medir. Excepción: tirar de un guardia ya ciego o de espaldas hacia una sombra o un borde, el uso «predator» de Arkham.

### Métricas candidatas
- Objetivos no deseados: menos de 1 por minuto (métrica ya aceptada).
- Pulsaciones del Hierro sin efecto ni aviso: 0.
- Lingote: velocidad máxima ≤ 14 m/s y 0 cruces del cuerpo del jugador en 100 pruebas.
- Tirón a un ancla de 32 m: ≤ 1,05 s, con llegada a ≤ 4 m/s.
- Tirón a un guardia: distancia final ≥ 2,5 m y aturdimiento solo con choque o caída.

## Lo que no se pudo verificar o no existe
- **Sin cifras de alcance ni de velocidad en ninguna fuente leída:** Arkham, Sekiro, Syndicate, Far Reach (las del mod no cuentan), Jedi, Control y Mark of the Ninja.
- **403 o páginas vacías:** Valve Developer Wiki, StrategyWiki, Destructoid, GameSpot y Shacknews/PC Gamer (sin cuerpo). Las wikis de fandom no se leyeron, ni sus espejos.
- **Sin fuente:** un «desarme» con Fuerza en los juegos Jedi.
