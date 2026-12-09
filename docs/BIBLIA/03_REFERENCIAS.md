# Referencias (R01–R44)

Formato: **qué hace bien → regla que tomamos → qué evitar**. Las fuentes son
entrevistas, charlas GDC, reseñas y guías; se indica cuando la regla viene solo de
reseñas o guías. No se copia ningún contenido. Las entradas marcadas con fecha 2026-12-09 salen de
`docs/INVESTIGACION/01_ACERO.md`, donde consta qué fuente se leyó entera y qué queda sin verificar.

## A. Acero / Hierro (moverse con fuerza contra el mundo)

**R01 — Marvel's Spider-Man (Insomniac).** Tres años para dar con el balanceo;
cámara diseñada para aumentar velocidad y poder; «no queríamos detener el impulso
del jugador»; la transferencia de impulso entre balanceos fue el gran avance.
→ P03, P04, P05. Ancla asistida que «sabe» dónde querías ir.
✗ Evitar: telaraña al cielo; en Mistborn el ancla es metal real del mundo.
[GDC 2019](https://gdcvault.com/play/1026422/Concrete-Jungle-Gym-Building-Traversal) ·
[GDC 2024](https://gdcvault.com/play/1034327/Higher-Faster-Farther-Evolving-Traversal) ·
[GamesRadar](https://www.gamesradar.com/it-took-three-whole-years-for-insomniac-to-get-marvels-spider-mans-web-swinging-just-right) ·
[Game Informer](https://www.gameinformer.com/b/features/archive/2018/04/06/how-web-swinging-works-in-spider-man.aspx)
Algoritmo (diapositivas GDC 2019): la entrada da un ancla ideal; los candidatos se puntúan con una suma
ponderada de cuatro términos; «no tener cuerda era mejor que tener una mala»; trampas invisibles (ancla sobre
el borde); historial de depuración con entrada, cámara y velocidad. Spider-Man 2: deslizador de asistencia de
10 niveles que empieza al máximo (GamesRadar). → S-AC-02 (umbral, anillo de destino, registro). Insomniac
sacó el *zip* a pared del botón compartido (L2 + R2) para que su selección no chocara con la de los otros
puntos; el balanceo tiene su propia entrada (Shift en PC, Can I Play That). → S-AC-09 (una lista por entrada).
[PDF GDC 2019](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf) ·
[GamesRadar](https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces) ·
[Can I Play That](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/)

**R02 — Just Cause 3 (Avalanche).** Gancho + paracaídas + traje aéreo con transición
fluida; «tirachinas»; mantenerse en el aire indefinidamente; frenar se consideró
menos divertido.
→ P02, P03. El tirón de Hierro en el aire es un tirachinas (no hay capa de bruma: no se planea).
[Red Bull](https://redbull.com/sg-en/just-cause-3-how-to-wingsuit-like-a-boss) ·
[Stevivor](https://stevivor.com/features/interviews/interview-avalanche-studios-omar-shakir-on-just-cause-3) ·
[GamesRadar](https://www.gamesradar.com/just-cause-3-grappling-hook-wingsuit-details-info) ·
[AV Club](https://www.avclub.com/all-things-tend-toward-chaos-just-cause-devs-answer-1798280840)

**R03 — Batman Arkham City/Knight (Rocksteady).** Ciudad vertical; picado que
convierte altura en velocidad; impulso del gancho; cruzar la ciudad sin tocar suelo;
el picado también es ataque.
→ P02, P11. **Picado de Hierro** (tirar de un metal bajo y por delante) para ganar velocidad.
Gárgolas: verbo central del Predator, «a little bit overpowered» (blog sobre Asylum); Knight pone minas en
ellas cuando te buscan. → S-HI-02, S-HI-06.
[Game Informer](https://gameinformer.com/games/batman_arkham_city/b/ps3/archive/2011/06/09/batman-39-s-new-moves-make-traveling-around-arkham-city-a-breeze) ·
[Prima (Knight)](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-movement) ·
[PC Gamer](https://www.pcgamer.com/why-movement-is-so-important-in-superhero-games)
Arkham Knight: el gancho para moverse y la batgarra que tira de enemigos son artilugios distintos en entradas
distintas (batgarra rápida = LT + Y; batarang = toque de LT; GottaBeMobile). La tecla del gancho de movimiento
y que la batgarra tire matones de las cornisas quedan sin verificar (wiki). → S-AC-09: «tirar de mí» y «tirar
de él» no comparten entrada. [GottaBeMobile](https://www.gottabemobile.com/every-batman-arkham-knight-gadget-how-to-use-it/)

**R04 — Gravity Rush (Sony Japan Studio).** «Caer con estilo»; la cámara elige hacia
dónde caes. Críticas: cámara que no sigue, viajar caótico bajo presión de tiempo.
→ Sensación de caída (viento, temblor que escala con velocidad).
✗ Evitar: dirección decidida por la cámara (contrario a P01).
[Game Informer](https://gameinformer.com/games/gravity_rush/b/playstation_vita/archive/2012/04/06/falling-down-never-felt-so-exciting) ·
[GameSpot](https://www.gamespot.com/reviews/gravity-rush-review/1900-6382346/) ·
[Destructoid](https://www.destructoid.com/reviews/review-gravity-rush/) ·
[Gravity shift design](https://sites.google.com/view/davide-pelino/gravity-shift-game-design)
Gravity Rush 2: «absurdamente fácil perder la fijación y salir disparado al vacío» (AV Club). ✗ Evitar que
el objetivo elegido se pierda a mitad de movimiento. [AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque)

**R05 — Dishonored 2: Far Reach (Arkane), primera persona.** Tirón físico (no teletransporte)
que **conserva el impulso**; atrae objetos y enemigos. Crítica: rebotas contra
paredes al apuntar a cornisas pequeñas. Contraste: Blink (Dishonored 1) = precisión.
→ Hierro = Far Reach; añadir «aterrizaje suave» en cornisas para evitar el rebote. → S-HI-01 (llegada con
frenada) y S-HI-05.
Dishonored también enseña: la primera persona da precisión en cornisas; considerar una
**cámara de apuntado cercana** (sobre el hombro) solo al mantener el foco.
[Game Informer](https://gameinformer.com/b/features/archive/2016/05/09/breaking-down-the-new-and-enhanced-powers-of-dishonored-2.aspx) ·
[Wiki Far Reach](https://breezewiki.discard.no/dishonored/wiki/Far_Reach) ·
[Twinfinite](https://twinfinite.net/?p=235485)
Blink: mantener el **clic derecho** muestra el icono; soltar ejecuta (manual oficial). Regla: ver el destino
antes de comprometerse → modo «Al soltar» (S-AC-02). Caos de D1: matar a menos del 20 % de los personajes de
una misión lo mantiene bajo (post oficial); D2 pesó distinto a cada personaje. Clic izq. = arma de la mano
derecha; clic der. = poder de la mano izquierda (Blink u otro, que se cambian con la rueda o 1-0): separa
por mano, no por intención. → S-AC-09.
[Manual](https://store.steampowered.com/manual/205100) ·
[PC Gamer, Caos](https://www.pcgamer.com/dishonored-chaos-guide-stealth-no-detection-explanation/)

**R06 — Attack on Titan: Wings of Freedom (Omega Force).** Fijas objetivo y el
personaje se recoge solo; impulso justo antes del golpe; gas y hojas limitados.
Críticas: fijar la parte equivocada, cámara en combate. AoT 3 añade selección manual
de partes y entradas tolerantes al timing.
→ P04, P08, P11. Recoger cable automáticamente = Hierro mantenido hacia el ancla fijada.
[Koei Tecmo](https://koeitecmoamerica.com/attackontitan/system.html) ·
[Inverse](https://www.inverse.com/article/20887-attack-on-titan-video-game-interview-controls) ·
[GamesRadar](https://www.gamesradar.com/why-i-love-attack-on-titan-ps4-gameplay)
AoT2: fijar + el stick derecho cambia de parte; si algo se interpone, pierdes el cable (Player.One). AoT3:
«Focus Mode» casi para el tiempo para apuntar a una parte (RPG Site) → el Foco como modo precisión.
[Player.One](https://www.player.one/attack-titan-combat-guide-how-subjugate-titans-ease-553150) ·
[RPG Site](https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode)

**R07 — Control (Remedy).** Levitación limitada en el tiempo; dash aéreo en cualquier
dirección horizontal o hacia abajo; Lanzar objetos; poderes que abren zonas.
→ P02. (El empujón lateral de Acero que inspiraba se retiró de S-AC-06: lo cubren la intención y la física.)
[PC Gamer](https://www.pcgamer.com/hands-on-with-control-remedys-most-ambitious-game-yet) ·
[Game Informer](https://gameinformer.com/2019/03/08/a-deep-dive-on-jesses-supernatural-abilities-in-control)
Lanzar no exige puntería de pistola (PC Gamer); los enemigos solo se lanzan debilitados y tras mejoras
(Gamepressure) → clase resistente con puerta por estado. Lanzar va en su propia tecla (E; RB mantenido)
y esquivar en otra (Ctrl; B); escudo, lanzar y apuntar se pueden alternar (GameAccess). → S-AC-09.
[GameAccess](https://gameaccess.info/control-controls-walkthrough-video/) · [PC Gamer](https://www.pcgamer.com/control-gameplay-telekinesis/) ·
[Gamepressure](https://www.gamepressure.com/control/character-development/z0c607)

**R08 — Titanfall 2 (Respawn), primera persona.** Gancho para conservar impulso entre
carreras por pared y dobles saltos; todo encadena. *Solo reseñas/foros.*
→ P03.
[Game Informer](https://gameinformer.com/games/titanfall_2/b/playstation4/archive/2016/06/20/whats-the-same-whats-different-in-titanfall-2-multiplayer) ·
[GamesRadar](https://gamesradar.com/how-titanfall-2s-secret-high-level-game-blesses-a-modern-shooter-with-long-lost-old-school-purity)

**R09 — Psi-Ops (Midway).** Telequinesis versátil; «surfear» encima de un objeto
levitado; drenar energía de enemigos.
→ Montarse sobre un objeto metálico empujado (canon: Vin sobre monedas/placas).
[Wikipedia](https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy) · [GameSpot](https://www.gamespot.com/reviews/psi-ops-the-mindgate-conspiracy-review/1900-6100653/)

**R10 — Sekiro (FromSoftware).** Marcadores circulares en los puntos de gancho; el símbolo se vuelve verde
al alcance (soporte oficial). El estado «tachado» y la dependencia de la cámara solo los dan guías, sin
verificar. → P04. Estados del objetivo de Acero/Hierro.
[Activision](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice) ·
[Fextralife](https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook)

**R11 — Hulk: Ultimate Destruction / Prototype (Radical).** Salto cargado, correr por
paredes, atravesar en vez de esquivar, parkour automático.
→ Peltre (ver R22) y salto cargado de Peltre + Acero.
[Kotaku](https://kotaku.com/prototype-review-alex-mercer-smash-5289807) ·
[Wikipedia](https://en.wikipedia.com/wiki/Incredible_Hulk:_Ultimate_Destruction)

**R12 — Sombra o marcador de aterrizaje (convención de plataformas 3D).** Marcador en
el suelo bajo el personaje en el aire. → S-CAM-06. *Convención de género, sin fuente.*

**R13 — Fan games de Mistborn.** *The Children of Preservation* (2D): «la mecánica más
importante de un juego de Mistborn»; tercera ley de Newton; líneas azules. *Mistborn: Ashes* (concepto AAA en Unreal), *Allomancy*, *Worldhopper*.
→ Líneas azules como lenguaje.
Crítica de jugadores del juego fan de **MightyJor** (no de *Children of Preservation*): el empuje se corta en
seco al límite del alcance y el vuelo va a tirones. «En los libros cae gradualmente» es opinión de un
jugador, no canon. → Caída suave por sensación de juego. Cosmere RPG (adaptación oficial): se mueve el más
pequeño; si el objeto choca con una superficie grande, sales tú; lo que se lleva o se sujeta usa el tamaño
combinado. [MightyJor](https://mightyjor.itch.io/mistborn-fan-game/comments) ·
[Cosmere RPG](https://app.demiplane.com/nexus/cosmererpg/powers/steel-allomancy)
[Devlog](https://dnxgaming.itch.io/the-children-of-preservation/devlog/285834/innovation-feature-steel-pushing-and-iron-pulling-game-mechanics) ·
[Prototipo](https://danox46.itch.io/the-children-of-preservation) ·
[Ashes](https://ashesproject.carrd.co/) · [Allomancy](https://defantazer.itch.io/allomancy) ·
[Worldhopper](https://jsevilla.itch.io/worldhopper-a-mistborn-gameplay-prototype)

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

## B. Cámara y sensación de velocidad

**R18 — «Six ingredients for a dynamic third person camera» (Epic).** Retraso de cámara
y *look-ahead* ajustables por diseño; rayos de línea de visión.
[Unreal Engine](https://www.unrealengine.com/tech-blog/six-ingredients-for-a-dynamic-third-person-camera)
**R19 — Problemas comunes de cámaras en tercera persona (Game Developer).**
[Artículo](https://www.gamedeveloper.com/design/third-person-camera-view-in-games-a-record-of-the-most-common-problems-in-modern-games-solutions-taken-from-new-and-retro-games)
Reglas prácticas de foros (anecdóticas): más FOV y cámara algo más cerca con la
velocidad; lente angular y cámara baja exageran velocidad; demasiado FOV distorsiona
la profundidad ([three.js](https://discourse.threejs.org/t/how-to-feel-faster/94266.md), [BeamNG](https://beamng.com/threads/light-camera-action.22700/page-3)).

## C. Peltre (fuerza, aguante, equilibrio)

**R20 — Death Stranding (Kojima Productions).** Equilibrio que depende de carga,
terreno, viento y aguante; gatillos para recuperar; el desgaste se ve.
→ Peltre **da** equilibrio; el arrastre de peltre es su reverso: al apagarlo tras abusar,
vuelven los tropiezos y el cansancio. *Guías y análisis.*
[Game Developer](https://www.gamedeveloper.com/design/a-design-discussion-on-death-stranding) ·
[GameSpot](https://gamespot.com/articles/death-stranding-guide-tips-on-how-to-walk-in-the-w/1100-6471246/)
**R21 — Batman Arkham (combate de flujo libre)** como base de combate cuerpo a cuerpo
reactivo (convención conocida; sin fuente en esta sesión).
Black Flag (2013): ventana de contraataque «absurdly long» (PC Gamer). Black Flag Resynced (2026): barra de defensa,
parada perfecta, cadena «up to four», 6 tipos; el Bruto y el Capitán cortan la cadena; el enemigo se adapta
(Ubisoft, 7-7-2026). → S-PE-04 (ventana corta, cadena de 2).
**R22 — Hulk UD / Prototype** (R11): salto cargado, atravesar obstáculos, cuerpo que comunica poder.
**R23 — Mirror's Edge**: rodar al aterrizar como habilidad en vez de daño automático
(convención conocida; sin fuente en esta sesión).

## D. Estaño (sentidos)

**R17 — Batman: modo detective.** Rocksteady admitió que era demasiado fuerte y que
los jugadores pasaban el juego con él activado; en las secuelas quisieron que fuera
más «realidad aumentada»; probaron un temporizador y se sentía mal.
→ P09: el Estaño debe tener riesgo **dentro del mundo** (luz, ruido), no un temporizador.
[Game Informer](https://www.gameinformer.com/b/news/archive/2010/07/14/rocksteady-to-tone-down-x-ray-vision-in-arkham-asylum-2.aspx) ·
[GameSpot](https://www.gamespot.com/news/6269025.html)
Hego (Game Informer, 2010): «[We'll] make it more like augmented reality next time». → S-ES-01, S-ES-02.
**R24 — Splinter Cell: visión nocturna.** Desde Pandora Tomorrow, las luces intensas
ciegan al jugador un momento; en Blacklist los rayos afectan a las gafas. *Wiki.*
→ Estaño encendido + farol/destello/grito = aturdimiento sensorial (canónico).
[Wiki](https://splintercell.fandom.com/wiki/Night_vision) ·
[TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Main/NightvisionGoggles)
Rainbow Six Siege: opciones de accesibilidad para suavizar destellos (destello oscuro) y el pitido. → S-ES-03.
[Ubisoft](https://news.ubisoft.com/en-us/article/r2MFilRathMnz0nZ3zosN/rainbow-six-siege-accessibility-spotlight)
Chaos Theory: los guardias notan luces disparadas o apagadas y encienden bengalas en la oscuridad; medidor
de ruido frente al ruido ambiente; el director avisa de que la iluminación moderna se lee peor. → S-AC-11, S-AC-14.
[Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) ·
[PC Gamer](https://www.pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read/)
**R25 — The Last of Us Part II: modo escucha** (ya documentado en el proyecto, P-06).
Ladrillo o botella: cerca distrae; lanzado al enemigo lo aturde unos segundos (Kotaku). Silbidos serafitas:
alarma en eco al encontrar a uno de los suyos muerto (A Sound Effect). → S-AC-10, S-AC-14.
[Kotaku](https://kotaku.com/tlou-last-of-us-2-no-return-roguelike-build-unlock-1851173824/9) ·
[A Sound Effect](https://www.asoundeffect.com/the-last-of-us-part-ii-sound/)
Escucha mejorada de accesibilidad: barrido de 10–30 m en 1–5 s, tono según la altura, mantener o alternar
(PlayStation). Grounded desactiva el modo escucha; modificador «Infinite Listen Mode Range» (Naughty Dog). → S-ES-02.
[PlayStation](https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/) ·
[Naughty Dog](https://www.naughtydog.com/blog/the_last_of_us_part_ii_grounded_update)
**R26 — Thief (2014).** La sombra no basta: la luz cambia si alguien enciende o pasa con antorcha, y los
enemigos reaccionan a las luces apagadas (GamePressure). Que los guardias reenciendan y la gema de luz de
tres colores: sin verificar (Prima, wiki). → S-AC-11 (reencendido).
[GamePressure](https://www.gamepressure.com/thief/the-basics-of-operating-in-shadows/zb5daa)
**R40 — Assassin's Creed: Visión de Águila (Ubisoft).** Unity: unos 8 s de efecto y 5 s de recarga; Black Flag:
hasta 10 marcas que persisten; Syndicate y Mirage la apagan al correr o pelear; Odyssey (Revelación): 30 m.
→ S-ES-02 (se corta al correr; lo marcado persiste; alcance corto).
[Ubisoft](https://news.ubisoft.com/en-us/article/QY8tzBhcLR3IxPf59F5rr/the-evolution-of-assassins-creeds-eagle-vision)

## E. Zinc / Latón (emociones)

**R27 — Shadow of War: Némesis (Monolith).** Miedos y debilidades rompen al enemigo;
asustar hace huir; avergonzar baja de nivel; romper antes de dominar; cada opción tiene
consecuencias. → Avivar miedo (zinc) hace huir; aplacar (latón) desescala. ✗ Evitar:
**dominación/control mental** (rompe P12).
[PC Gamer](https://pcgamer.com/middle-earth-shadow-of-war-review) ·
[Game Developer](https://www.gamedeveloper.com/design/core-system-analysis-of-middle-earth-shadow-of-war) ·
[RPG Site](https://www.rpgsite.net/feature/6192-shadow-of-war-domination-guide-the-nemesis-system-betrayal-death-threats-resurrection-and-more-orc-dominating-mechanics-explained)
**R28 — Deus Ex: Human Revolution, CASIE (Eidos-Montréal).** Leer la expresión y el
perfil del interlocutor para acertar en la conversación; activar feromonas en el
momento justo. Crítica: los combates de jefe; los «jefes sociales» funcionaron.
→ Conversaciones como duelo emocional: leer (con bronce/estaño fino) y empujar (zinc/latón).
[PC Gamer](https://www.pcgamer.com/deus-ex-human-revolution-diary-e28093-the-thinker/2) ·
[PC Gamer tráiler](https://www.pcgamer.com/deus-ex-human-revolution-trailer-gets-talky-unleashes-pheromones)
**R29 — Assassin's Creed Unity: multitudes (Ubisoft).** Equipo dedicado a la multitud;
círculo de camuflaje; asesinatos como cajas de arena estilo Hitman.
→ La multitud de los skaa es un sistema: zinc para provocar disturbios, latón para calmar
y pasar desapercibido.
[Kill Screen](https://www.killscreen.com/assassins-creed-unity-making-crowd-main-character) ·
[Game Developer](https://gamedeveloper.com/design/why-assassin-s-creed-series-isn-t-social-stealth-and-what-to-do-about-that-) ·
[GameSpot](https://www.gamespot.com/articles/how-the-assassinations-in-assassins-creed-unity-en/1100-6421677/)
**R30 — Hitman (IO): sigilo social** (paciencia, observar, mezclarse). [GameSpot](https://gamespot.com/articles/the-newfound-storytelling-potential-of-assassins-c/1100-6422714/)
La moneda es la distracción estándar; un guardaespaldas la recogió y volvió a su puesto (Kotaku). En Blood
Money, sin que te vean sostenerla, «muy rota» (PC Gamer). Hitman 3: incluso un cuerpo inconsciente provoca
búsqueda (DBLTAP). Hitman III: 2 cuerpos por contenedor; un cuerpo a la vista alerta a guardias, personal y civiles
(→ S-PE-05). → S-AC-14 (lanzamiento visto, recoger la moneda). Lanzar: mantener clic der. (arco
visible que se fija a la cabeza) + clic izq. (manual de Feral); en Mistborn el clic der. es del Hierro y
«ver antes de lanzar» lo da el Foco. [Manual de Feral](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/) ·
[Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113) ·
[PC Gamer](https://www.pcgamer.com/uk/hitman-blood-money-speedrun-devolves-into-hilarity-with-the-help-of-a-magic-coin/) ·
[DBLTAP](https://dbltap.com/posts/hitman-3-silent-assassin-requirements-01exd43krjht)

## F. Sigilo, combate y controles (investigación de Acero, 2026-12-09)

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
umbral claro se aprende antes que una curva. → S-AC-12. Radio de captura y punto de sostén delante del jugador
(24 + 2·radio u, tope 1000 u/s; se suelta si se desvía > 12 u). → S-HI-04.
[Código de Valve](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp)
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
**R41 — Estus de Dark Souls y Elden Ring (FromSoftware).** Frasco de curación con cargas que se rellenan en la
hoguera: DS1 de 5 a 20; DS3 15 en total repartidas entre vida y Ceniza (maná) en Andre; Elden Ring hasta 14,
repartidas en los lugares de gracia. → S-PE-06 (bolsa común de cargas; el de Peltre es el Estus).
**R42 — Xbox Accessibility Guidelines 107 y Game Accessibility Guidelines.** XAG 107: «remap all of the controls
within the game itself», también Esc; los avisos muestran la tecla nueva; evitar mantener mucho, pulsar dos
botones a la vez y pulsaciones rápidas; sensibilidad «a range of at least ± 50% of the default». GAG: reasignar es
nivel básico; ofrecer alternar en vez de mantener es intermedio («toggle is marginally slower»). → S-UI-08.
[XAG 107](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107) ·
[GAG](https://gameaccessibilityguidelines.com/)
**R43 — The Last of Us Part II: opciones de controles (Naughty Dog).** Más de 60 opciones; reasignación total;
mantener o alternar por verbo (apuntar, escuchar, correr); «every rapid press into a hold»; cámara lenta «While
Aiming / Toggle». → S-UI-08.
**R44 — Batman: Arkham Asylum, manual PC (Rocksteady).** El clic derecho es contraataque, derribo silencioso o
preparar gadget según el contexto, y el contraataque se marca con un icono sobre el enemigo; batarang: «Tap Q to
quickly throw... or hold the RMB to aim it and press the LMB to throw»; los botones laterales duplican F y Q.
→ S-UI-07 (una tecla, dos significados separados por algo que se ve; contraataque en el clic derecho pulsado).
