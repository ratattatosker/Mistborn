# Acero frente a juegos de éxito: moverse asistido y elegir el ancla (apuntado)

Nota de método (léase antes de usar las fuentes): la primera versión de esta nota (2026-12-08) salió de
los fragmentos del buscador, porque la red bloqueaba las páginas. **Revisión del 2026-12-09:** se
descargaron las páginas completas y se comprobó cada dato importante. Cada dato lleva ahora una marca:
`[verificado: URL]` (la página leída lo dice), `[corregido: URL — qué cambia]` (la página dice otra cosa;
el texto ya está arreglado) o `[sin verificar: motivo]`. Webs que rechazan peticiones automáticas (403) y
no se intentaron esquivar: gamespot.com, destructoid.com, primagames.com, cheatcc.com, twinfinite.net,
magicgameworld.com, trustedreviews.com, stevivor.com, psu.com, techraptor.net, gamerevolution.com,
support.insomniac.games, schedule.gdconf.com, giantbomb.com, supercheats.com y fandom.com. Tampoco se
usaron espejos de páginas bloqueadas (breezewiki.discard.no es un espejo de Fandom; gopherproxy.meulie.net
lo es de GameFAQs): sus datos quedan sin verificar. Las etiquetas *(guía)*, *(wiki)*, *(foro)* y
*(reseña)* indican el tipo de fuente. Las referencias R01–R13 son las de `docs/BIBLIA/03_REFERENCIAS.md`.

## 1. Marvel's Spider-Man 1 y 2 (Insomniac): cómo elige el punto de anclaje, cómo lo enseña y cuánto asiste

### Takeaway
Spider-Man no apunta: el stick izquierdo da una dirección, el sistema la convierte en un «punto ideal»
(pendiente y longitud de cuerda ideales), puntúa muchos candidatos sobre volúmenes que envuelven los
edificios y elige el de mayor suma ponderada. Además hace trampas invisibles a favor del jugador (ancla
por encima del borde, pivote apartado de la pared, cuerda que se acorta para no chocar). Los saltos a
puntos concretos (posarse, *point launch*) se marcan con una mira blanca y comparten L2 + R2. En
Spider-Man 2 la asistencia del balanceo es un deslizador de 10 niveles que viene al máximo.

### Cited Findings
- Charla GDC 2019 «Concrete Jungle Gym: Building Traversal in Marvel's Spider-Man», de Doug Sheahan
  («uno de los programadores jefe de jugabilidad»); cubre cómo se construyó y evolucionó el balanceo, la
  cámara y las mecánicas añadidas — [GDC Vault](https://gdcvault.com/play/1026422/Concrete-Jungle-Gym-Building-Traversal)
  [verificado: https://gdcvault.com/play/1026422/Concrete-Jungle-Gym-Building-Traversal ; cargo en https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- Diapositivas de esa charla: la dirección de entrada del stick izquierdo es solo «un punto de partida»;
  se le aplica una «pendiente ideal» y una «longitud de cuerda ideal» para obtener una posición del mundo
  que representa el ancla ideal; el objetivo declarado es que el jugador piense «adónde quiere ir, no
  dónde se engancha» — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- Mismas diapositivas, puntuación: cada candidato recibe varias puntuaciones normalizadas y gana la mayor
  **suma ponderada**. Términos: (1) la normal de la cara del edificio frente a la entrada (se buscan normales
  **perpendiculares** a la dirección deseada, para poder balancearse a lo largo de la fachada); (2) el
  ángulo entre la entrada y la dirección hacia el ancla, con una curva ángulo→puntuación (mejor que el
  producto escalar porque controla la resolución en ángulos pequeños, clave con cuerdas largas); (3) la
  distancia frente a la longitud ideal, con caída al alejarse; (4) la pendiente frente a la ideal, con la
  misma caída. Las esquinas atraen el ancla y reciben un bonus al girar; al ir recto se prefieren cuerdas
  largas y al girar las cortas. La vista de depuración pinta la puntuación encima de cada candidato — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [corregido: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf — la nota decía «un término parte del ángulo»; hay cuatro términos y suma ponderada]
- Mismas diapositivas, ayudas extra a la selección: la pendiente cambia según la dirección de caída o la
  cercanía del suelo; la cuerda se alarga a gran velocidad para que el tiempo en ella sea constante; y se
  **descartan** los puntos que desviarían demasiado al jugador: «no tener cuerda era mejor que tener una
  mala», porque caer da más continuidad que un cambio brusco — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- Mismas diapositivas: primero probaron con rayos (*raycasts*): con cuerdas de más de 50 m dejaban huecos de
  20 m de lado a máximo alcance, no veían mástiles ni árboles sin colisión y encontraban mal las esquinas.
  Pasaron a **volúmenes de caja** que envuelven cada edificio, colocados de forma procedural con Houdini (y,
  para objetos sueltos, incluidos en sus *prefabs*); los puntos se calculan sobre cada cara con
  «resolución infinita» y solo se lanza un rayo final sobre el mejor punto — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [corregido: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf — antes se citaba un resumen IA (gist.ly) que decía lo mismo sin cifras; la fuente primaria es el PDF]
- Mismas diapositivas: había una altura mínima del ancla sobre el personaje, regla oculta que los jugadores
  no entendían; el equipo deja «en secreto» que el ancla simulada suba por encima del borde del edificio
  para engancharse antes. «La percepción del jugador fue casi nula» — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- Mismas diapositivas, otras asistencias «tan invisibles como sea posible» (si se alejaban mucho de la
  física real, los jugadores lo notaban y reaccionaban mal): el pivote simulado se aparta de la pared para
  poder ir recto por el centro de la calle y vuelve poco a poco o al girar; un cono de comprobaciones hacia
  delante empuja un poco a izquierda o derecha para esquivar obstáculos; comprobaciones laterales detectan
  huecos y amortiguan el giro para no sobrevirar; la cuerda se acorta sola para superar el edificio que
  viene y para no tocar el suelo — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- Mismas diapositivas, cifras: 4 iteraciones de física por fotograma (120 Hz); velocidad media por debajo
  de 30 m/s para no atascar la carga del mundo; giro en el aire muy aumentado y mucho «arrastre» al tirar
  del stick hacia atrás para frenar «de 60 a 0» y no orbitar el destino — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- Mismas diapositivas, controles: *zip* a posarse, *point launch* y *zip* a pared tenían combinaciones
  distintas y a los jugadores les parecían «la misma acción: ir a una cosa». Se unieron en L2 + R2; el
  *point launch* pasó a funcionar desde todos los bordes, y el *zip* a pared pasó a ser solo del modo
  apuntar «para que su selección de objetivo no chocara» con las otras — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- Mismas diapositivas: la posición del personaje en pantalla baja y luego sube durante el balanceo para
  que se sienta el arco; la distancia de cámara también se usa para dar impacto al *web zip* y al
  *point launch*; la entrada a correr por la pared añadió una influencia de la **cámara** porque los
  jugadores apuntaban la cámara adonde querían ir — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- Ryan Smith (director del juego): no hay puntos prefijados; la telaraña se pega en cualquier parte de la
  fachada (normalmente arriba); el código calcula el mejor punto según adónde intentas ir, hacia dónde
  diriges y cómo son los edificios de alrededor. Además: las calles son algo más estrechas que las reales
  (engancharse más alto da más control), hay una fuerza que aparta un poco de los edificios para ir por el
  centro de la calle, y una animación automática de «encogerse y bajar» cuando vas un poco por encima de
  un edificio te devuelve a la altura en que puedes engancharte — [The Ringer](https://www.theringer.com/2018/9/24/17895602/marvels-spider-man-swing-success)
  [verificado: https://www.theringer.com/2018/9/24/17895602/marvels-spider-man-swing-success]
- Mike Fitzgerald (director de *core* de Insomniac): «cada pieza de arquitectura de la ciudad está
  etiquetada con sitios donde se puede pegar la telaraña» y el sistema busca «los puntos perfectos para
  conservar tu impulso» — [Variety](https://variety.com/2018/gaming/news/spider-man-tech-insomniac-interview-1202930094/)
  [corregido: https://variety.com/2018/gaming/news/spider-man-tech-insomniac-interview-1202930094/ — se añade quién lo dice; la «tensión» con The Ringer se resuelve con las diapositivas: el etiquetado son volúmenes procedurales y los puntos se calculan sobre sus caras]
- Spider-Man puede posarse y lanzarse desde puntos concretos: Game Informer menciona una mejora que lo
  lanza «más rápido y más lejos desde una posición posada» — [Game Informer](https://gameinformer.com/feature/spider-man/the-hero-we-need)
  [corregido: https://gameinformer.com/feature/spider-man/the-hero-we-need — la página no dice «montones de puntos concretos de edificios y señales»; solo menciona la mejora desde una posición posada]
- Game Informer (reportaje de portada de 2018): mantener L3 hace un picado de cabeza para ganar impulso; X en cualquier
  momento del balanceo lanza un tirón (*zip*) que cambia la trayectoria rápido, útil para doblar esquinas;
  Ryan Smith: si estás demasiado por encima de los edificios, puedes lanzar una telaraña **hacia abajo**
  para no perder el ritmo — [Game Informer](https://gameinformer.com/feature/spider-man/the-hero-we-need)
  [verificado: https://gameinformer.com/feature/spider-man/the-hero-we-need]
- *(guía)* L2 + R2 lanza a Spider-Man a una cornisa, señal, farola o superficie; lo que admite *zip* se marca
  con un símbolo de mira blanco; al llegar se queda posado y puede saltar conservando la velocidad — [Screen Rant (guía)](https://screenrant.com/marvels-spider-man-web-slinging-basics-guide-upgrades/)
  [verificado: https://screenrant.com/marvels-spider-man-web-slinging-basics-guide-upgrades/] ·
  *(guía)* L2 + R2 en cualquier momento hace el aterrizaje en el punto o el *point launch*; saltar justo al
  tocar el punto — [Kakuchopurei (guía)](https://kakuchopurei.com/2018/09/marvels-spider-man-guide-how-to-do-whatever-a-spider-can-ps4)
  [verificado: https://kakuchopurei.com/2018/09/marvels-spider-man-guide-how-to-do-whatever-a-spider-can-ps4] ·
  el «círculo blanco» del punto de apoyo — [Red Bull (guía)](https://www.redbull.com/gb-en/spider-man-ps4-web-swinging-tips-guide)
  [sin verificar: la página de Red Bull solo carga su texto con JavaScript y no se pudo leer]
- *(guía)* La habilidad «Point Launch Boost» añade pulsar X al tocar el punto para aumentar mucho la
  distancia del lanzamiento — [Fandom (guía)](https://www.fandom.com/articles/spider-man-ps4-skills-guide)
  [sin verificar: Fandom rechaza peticiones automáticas; Game Informer confirma que existe una mejora así, sin dar el botón]
- Spider-Man 2: James Stevenson (director de comunidad y marketing de Insomniac), en un tuit del 1 de
  octubre de 2023: «hay 10 niveles de Swing Assistance en ese deslizador. El juego empieza en el nivel 10
  (el de los juegos anteriores). Lo dejamos bajar para tener menos asistencia». GamesRadar lo parafrasea
  como que no es una opción de accesibilidad, porque viene al máximo, sino una forma de hacerlo más
  difícil — [GamesRadar](https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces) ·
  [Push Square](https://www.pushsquare.com/news/2023/10/spider-man-2-ps5-will-empower-you-to-make-the-swinging-much-tougher)
  [corregido: https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces — la cita literal «es lo contrario» no aparece en las páginas leídas; GamingBolt no respondió (fallo de conexión). Push Square, en cambio, lo cuenta «entre las opciones de accesibilidad»]
- Spider-Man 2: qué hace el deslizador, según Family Gaming Database: «más asistencia facilita mantener una
  línea recta y evitar choques con el suelo y otros objetos» — [Family Gaming Database](https://www.familygamingdatabase.com/accessibility/Marvels+Spider-Man+2)
  [verificado: https://www.familygamingdatabase.com/accessibility/Marvels+Spider-Man+2] ·
  «Swing Steering Assistance» al máximo por defecto — [Destructoid](https://www.destructoid.com/psa-theres-a-swing-steering-assistance-slider-in-spider-man-2/) ·
  [Prima (guía)](https://primagames.com/tips/how-to-turn-off-swing-assistance-in-spider-man-2)
  [sin verificar: Destructoid y Prima rechazan peticiones automáticas; Spieltimes nombra «Swing Steering Assist» sin más detalle]
- *(foro, especulación)* Un usuario de Reddit citado: «si 10 es como los juegos anteriores, es básicamente
  "si estás cerca de algo lo bastante alto, Spider-Man se engancha solo"». El artículo dice que los ajustes
  concretos que cambia el deslizador «no se han revelado» — [Spieltimes](https://www.spieltimes.io/news/spider-man-2-web-swinging-assist/)
  [corregido: https://www.spieltimes.io/news/spider-man-2-web-swinging-assist/ — el artículo no dice «algo misterioso», dice «no se han revelado»]
- Charla GDC 2024 «Higher, Faster, Farther: Evolving Traversal in Marvel's Spider-Man 2» (Doug Sheahan,
  director sénior de programación): cómo ampliaron el sistema con mecánicas como las alas de telaraña y
  cómo adaptaron las existentes a las nuevas velocidades — [GDC Vault](https://gdcvault.com/play/1034327/Higher-Faster-Farther-Evolving-Traversal)
  [verificado: https://gdcvault.com/play/1034327/Higher-Faster-Farther-Evolving-Traversal ; cargo en https://gameinformer.com/preview/2023/09/15/weaving-a-stronger-web] ·
  [Programa GDC 2024](https://schedule.gdconf.com/session/higher-faster-farther-evolving-traversal-in-marvels-spider-man-2/900249)
  [sin verificar: schedule.gdconf.com rechaza peticiones automáticas]
- Alas de telaraña: la primera idea era desplegarlas «apretando los botones superiores (*shoulder
  buttons*) y pulsando Triángulo»; en las pruebas con jugadores fue «un auténtico lío»: no las usaban y
  decían que era torpe. Se lanzó con **solo tocar Triángulo** y el uso subió de inmediato. Sheahan: la meta
  es que los jugadores tengan «mejor sensación de control» y se sientan «mejores de lo que son» — [Game Developer](https://www.gamedeveloper.com/programming/how-spider-man-2-s-traversal-physics-sling-a-faster-superhero-fantasy)
  [corregido: https://www.gamedeveloper.com/programming/how-spider-man-2-s-traversal-physics-sling-a-faster-superhero-fantasy — «un lío» describe las pruebas con el control de despliegue, no el ajuste general; eran botones superiores, no gatillos] ·
  [Game Developer en X](https://x.com/gamedevdotcom/status/1770888356303421776)
  [sin verificar: no se abrió (x.com); el artículo enlazado basta]
- Game Informer (avance 2023): Triángulo despliega las alas entre balanceos; Sheahan: «el objetivo final es
  que [planear] sea una parte integrada del balanceo»; como al balancearse, para ir rápido hay que
  **perder altura**: se puede planear lejos, pero no es necesariamente más rápido — [Game Informer (avance 2023)](https://gameinformer.com/preview/2023/09/15/weaving-a-stronger-web)
  [verificado: https://gameinformer.com/preview/2023/09/15/weaving-a-stronger-web] ·
  la frase «de forma oportunista» — [Cheat Code Central](https://www.cheatcc.com/articles/how-insomniac-tuned-spider-man-s-swing-to-feel-so-fast/)
  [sin verificar: Cheat Code Central rechaza peticiones automáticas]
- Ryan Smith (director del juego): las alas se diseñaron para complementar el balanceo; con los túneles de
  viento se cruza el mapa «súper rápido» — [GameSpot](https://www.gamespot.com/articles/marvels-spider-man-2-new-gameplay-enhancements-turn-you-into-acrobatic-improvisers/1100-6516175/)
  [sin verificar: GameSpot rechaza peticiones automáticas]
- Spider-Man 2, opciones oficiales (Insomniac en el blog de PlayStation): «Velocidad del juego» al 70 %,
  50 % o 30 % asignable a atajos; «Chase Assist» baja la velocidad del objetivo, alarga los márgenes, **se
  engancha solo cuando el objetivo está a tiro** y recentra la cámara con R3, también con las alas; atajos
  en la cruceta para quien tiene problemas con pulsar varios botones a la vez; pulsaciones repetidas
  convertibles en mantener — [PlayStation Blog](https://blog.playstation.com/?p=384830)
  [verificado: https://blog.playstation.com/?p=384830]
- Spider-Man Remastered en PC: por defecto hay que **mantener Shift** para seguir balanceándose; hay una
  opción de **alternar** balanceo y parkour, con un icono fijo en pantalla; el coste es perder el control
  del momento de saltar desde la cuerda — [Can I Play That](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/)
  [verificado: https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/]

### Inferences
- R01 se confirma y se precisa: el «ancla asistida que sabe adónde querías ir» es literalmente un sistema
  de puntuación de candidatos contra un punto ideal derivado de la dirección de entrada, con cuatro
  términos y suma ponderada. Es el mismo principio que el modo «por intención» de Mistborn; la diferencia
  es que en Acero el punto ideal está **detrás** de la dirección deseada (empujas lejos del metal).
- La regla «mejor ninguna cuerda que una mala» es directamente aplicable a Acero: si ningún metal supera un
  umbral de puntuación, no empujar. Es la defensa más barata contra el objetivo no deseado.
- Spider-Man separa dos sistemas: (a) balanceo continuo, automático, sin marcador; (b) saltos a puntos
  discretos (*zip*, *point launch*, posarse) con marcador y un único botón (L2 + R2). Para un juego de
  sigilo, (b) es el más útil: el jugador ve el objetivo antes de comprometerse. Insomniac sacó el *zip* a
  pared del botón compartido justo para que su selección no chocara: precedente de separar categorías de
  objetivo por modo.
- Las trampas (ancla sobre el borde, pivote apartado, cuerda que se acorta) son el tipo de sacrificio de
  realismo que permite 00_DECISIONES («diversión por encima del realismo»), y la charla da el límite:
  invisibles, o los jugadores reaccionan mal.
- La vista de historial de depuración (entrada, cámara y velocidad en el instante de elegir) es una
  herramienta barata para medir objetivos no deseados en Mistborn.

### Gaps
- El PDF completo no da los pesos numéricos de la suma ponderada ni dice cómo se rompen los empates. No
  menciona histéresis (que el ancla elegida no salte entre candidatos).
- Qué cambia cada nivel del deslizador de Spider-Man 2: solo se sabe que más asistencia ayuda a ir recto y
  a evitar choques (Family Gaming Database). La lista oficial de Insomniac rechaza peticiones automáticas.
- Resuelto: la contradicción The Ringer / Variety (son volúmenes procedurales sobre los edificios, con
  puntos calculados en sus caras) y la ralentización al 30 % (es «Velocidad del juego», PlayStation Blog).
- No se pudieron leer las diapositivas de la charla de 2024.

## 2. Just Cause 3 y 4 (Avalanche): gancho, tirón automático y ataduras

### Takeaway
El gancho de Just Cause es de retícula pura: lo que apuntas es lo que enganchas. La complejidad está en las
ataduras entre dos objetos y, en Just Cause 4, en las modificaciones del gancho, no en elegir el ancla.
Casi todas las fuentes de controles de esta sección rechazan peticiones automáticas.

### Cited Findings
- *(wiki)* En Just Cause 3 el gancho tira solo de Rico hacia el objetivo (o del objetivo hacia Rico); ya
  no se puede recoger cable a mano — [Just Cause Wiki](https://justcause.fandom.com/wiki/Protec_Grappler_G3)
  [sin verificar: Fandom rechaza peticiones automáticas]
- *(guía)* Just Cause 4 en PC: clic derecho; pulsar = engancharse, mantener = atar; Ctrl cancela el
  tirón; X suelta las ataduras; F es la acción del gancho — [Magic Game World (guía)](https://www.magicgameworld.com/just-cause-4-pc-keyboard-controls/)
  [sin verificar: Magic Game World rechaza peticiones automáticas; la tabla de PC de Gamepressure (https://www.gamepressure.com/just-cause-4/controls/z2bb95) da las teclas como imagen]
- *(guía)* Mantener el botón (en lugar de pulsarlo) fija el gancho a un objeto y permite disparar un
  segundo gancho a otro objetivo — [Twinfinite (guía)](https://twinfinite.net/guides/just-cause-4-tether-release-tethers-how-to/)
  [sin verificar: Twinfinite rechaza peticiones automáticas]
- *(guía)* El gancho tiene «dos extremos con púas» que atan dos objetos entre sí; es la base de los trucos de
  atadura — [Ten Ton Hammer (guía)](https://www.tentonhammer.com/guides/just-cause-3-tethering-tips)
  [verificado: https://www.tentonhammer.com/guides/just-cause-3-tethering-tips]
- Just Cause 4: el gancho admite modificaciones: elevador aéreo (globos), propulsor (cohetes) y retractor;
  en el retractor se ajustan la velocidad, la longitud y la fuerza del choque — [PC Gamer](https://www.pcgamer.com/just-cause-4s-new-moddable-grappling-hook-makes-it-the-smartest-just-cause-yet)
  [verificado: https://www.pcgamer.com/just-cause-4s-new-moddable-grappling-hook-makes-it-the-smartest-just-cause-yet]
- R02 ya recoge: gancho + paracaídas + traje aéreo con transición fluida, «tirachinas», frenar se
  consideró menos divertido — [Stevivor](https://stevivor.com/features/interviews/interview-avalanche-studios-omar-shakir-on-just-cause-3)
  [sin verificar: Stevivor rechaza peticiones automáticas]

### Inferences
- Just Cause es el contraejemplo de «bastante asistido»: funciona porque el juego es de caos y no castiga
  fallar. En un juego de sigilo, la retícula pura sube el riesgo de objetivo no deseado.
- El esquema pulsar/mantener del mismo botón (pulsar = acción simple; mantener = acción de dos pasos)
  encaja con los controles contextuales de Mistborn, pero en esta revisión solo lo respaldan guías que no
  se pudieron leer.

### Gaps
- Sin fuente leída sobre el alcance del gancho, el aspecto de la retícula o si cambia de color dentro de
  alcance.
- Las teclas de PC de Just Cause 4 y el tirón automático de Just Cause 3 quedan sin verificar (403).

## 3. Titanfall 2 (Respawn): gancho en primera persona e impulso

### Takeaway
Retícula sin selección: el gancho «se pega a cualquier superficie del nivel». El impulso se gana con
técnica, no con asistencia. Los detalles finos (soltarse al perder la línea de visión, mirar abajo para
ganar velocidad) solo están en la wiki, que no se pudo leer.

### Cited Findings
- *(wiki)* El gancho se dispara contra paredes o cornisas; se suelta si el punto sale de la línea de
  visión; mirar hacia abajo da velocidad; saltar al conectar permite doble salto durante el tirón; atrae a
  pilotos enemigos, que no pueden disparar mientras los arrastras (sí golpear) — [Titanfall Wiki](https://titanfall.fandom.com/wiki/Grapple)
  [sin verificar: Fandom rechaza peticiones automáticas; solo el resumen del buscador lo repite]
- *(guía)* Se apunta al destino y se pulsa el botón; el gancho se pega a lo que encuentra en su camino — [Twinfinite (guía)](https://twinfinite.net/guides/titanfall-2-how-to-grapple/)
  [sin verificar: Twinfinite rechaza peticiones automáticas]
- En la demo de 2016, el gancho «se engancha a cualquier superficie del nivel» y sirve para subir a la
  espalda de un titán enemigo — [PC Gamer](https://pcgamer.com/titanfall-2-hands-on-grappling-hooks-laser-mechs-and-a-better-sequel)
  [verificado: https://pcgamer.com/titanfall-2-hands-on-grappling-hooks-laser-mechs-and-a-better-sequel] ·
  y para arrancarle una batería — [TechRadar](https://www.techradar.com/how-to/titanfall-2-multiplayer-tips-and-tricks)
  [verificado: https://www.techradar.com/how-to/titanfall-2-multiplayer-tips-and-tricks]

### Inferences
- R08 sigue apoyado sobre todo en prensa. La regla útil para Acero, la ruptura por línea de visión (un
  ancla que deja de verse se suelta sola), queda **pendiente de fuente leída**; AoT2 sí la tiene (sección 4).

### Gaps
- No se encontraron cifras de alcance ni de ayuda al apuntado del gancho.

## 4. Attack on Titan 2 / Wings of Freedom (Omega Force): fijar objetivo y elegir parte

### Takeaway
AoT combina fijación de objetivo con ciclo manual: fijas un titán, cambias de parte o de titán con el stick
derecho y el anclaje y el acercamiento son automáticos. El cable se pierde si algo se interpone. Se alaba
la sensación de vuelo y se critica la cámara y la dificultad de fijar el titán correcto cuando hay varios.
Attack on Titan 3 (demo de 2026) añade un «Focus Mode» que casi para el tiempo para apuntar a una parte.

### Cited Findings
- *(guía)* RB/R1 entra en modo combate e Y/Triángulo lanza un ancla al cuerpo del titán; el stick derecho
  cambia de parte y Y/Triángulo ancla al instante; con varios titanes, el stick derecho cambia de uno a
  otro — [GamerTweak (guía)](https://gamertweak.com/how-to-kill-a-titan-in-attack-of-the-titan-2-final-battle)
  [verificado: https://gamertweak.com/how-to-kill-a-titan-in-attack-of-the-titan-2-final-battle]
- *(guía)* R1 fija un titán; el stick derecho alterna entre las cuatro extremidades y la nuca; Cuadrado
  ancla a esa parte (si cambias de parte, hay que volver a pulsar Cuadrado); Triángulo golpea; X acelera
  hacia el ancla. **Si un objeto u otro titán se interpone, pierdes el cable**, y demasiado impulso o giro
  debilita el agarre — [Player.One (guía)](https://www.player.one/attack-titan-combat-guide-how-subjugate-titans-ease-553150)
  [corregido: https://www.player.one/attack-titan-combat-guide-how-subjugate-titans-ease-553150 — la guía no dice «el stick derecho cambia de titán»; cambia de parte. Sus botones (Cuadrado ancla, Triángulo golpea) contradicen a GamerTweak (Y/Triángulo ancla)]
- *(guía)* En PC: fijar titán con Shift izquierdo, Tab cambia de objetivo y la rueda del ratón cambia la
  parte del cuerpo — [Magic Game World (guía)](https://www.magicgameworld.com/attack-on-titan-2-pc-keyboard-controls/)
  [sin verificar: Magic Game World rechaza peticiones automáticas]
- AoT2: Final Battle: con armas de fuego también se fija y se ancla al titán (disparo a una mano); cambiar a
  otra parte del cuerpo o girar rápido hace aparecer un anillo de «break shot» que, acertado, vuelve
  críticos todos los golpes; el disparo a dos manos, sin anclarse, hace más daño pero acierta peor la parte
  apuntada — [Nintendo Everything (avance)](https://nintendoeverything.com/aot2-final-battle-producer-demos-new-features-secrets-more-our-hands-on-impressions/)
  [corregido: https://nintendoeverything.com/aot2-final-battle-producer-demos-new-features-secrets-more-our-hands-on-impressions/ — las armas no «sirven para apuntar a otra parte»; cambiar de parte activa el anillo de *break shot*]
- Página oficial del sistema (Wings of Freedom): «movilidad omnidireccional × destrucción de partes»; romper
  brazos o piernas facilita atacar la nuca; el equipo gasta gas y las hojas se desgastan — [Koei Tecmo Europe](https://koeitecmoeurope.com/attackontitan/system.html)
  [verificado: https://koeitecmoeurope.com/attackontitan/system.html]
- *(reseñas)* Cámara «un poco tosca» en los espacios cerrados de la ciudad y cuesta pillarle el ritmo al
  equipo de maniobras — [CinemaBlend](https://cinemablend.com/games/2398521/attack-on-titan-2-review)
  [verificado: https://cinemablend.com/games/2398521/attack-on-titan-2-review];
  «ángulos de cámara incómodos en interiores» — [Windows Central](https://www.windowscentral.com/attack-titan-2-xbox-one-review-step-over-original)
  [verificado: https://www.windowscentral.com/attack-titan-2-xbox-one-review-step-over-original];
  el equipo cuesta al principio; con dos o tres titanes, **fijar uno concreto «se vuelve una tarea»** y la
  cámara se queda detrás de edificios y árboles — [We Got This Covered](https://wegotthiscovered.com/gaming/attack-titan-2-review/)
  [verificado: https://wegotthiscovered.com/gaming/attack-titan-2-review/];
  que te enganchas en el terreno o en partes del titán — [GameSpot](https://gamespot.com/reviews/attack-on-titan-2-review-colossal-action/1900-6416878/)
  [sin verificar: GameSpot rechaza peticiones automáticas; no aparece en las otras reseñas leídas]
- AoT2 tenía un ataque por sorpresa de francotirador con R2 — [RPG Site](https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode)
  [corregido: https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode — la nota lo atribuía a «las mismas reseñas», que no lo dicen]
- Attack on Titan 3 (demo del Tokyo Game Show 2026): ese ataque con R2 pasa a llamarse **Focus Mode** y es
  el método principal de ataque de precisión; funciona en el aire y **ralentiza el tiempo casi hasta
  pararlo** para apuntar a una parte concreta; para moverse con anclas se mantiene L2 en vez de pulsar
  Cuadrado — [RPG Site](https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode)
  [verificado: https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode]

### Inferences
- R06 se confirma y se amplía: el modelo útil para Mistborn es «fijar + ciclo manual + recorrido
  automático», más la ruptura del cable si algo se interpone (regla que Titanfall no pudo confirmarse).
- AoT3 da el precedente más cercano al Foco de Mistborn como **modo de precisión**: tiempo casi parado y
  apuntado a una pieza concreta.
- La crítica de cámara es directa para Acero: cuando el sistema mueve al personaje solo, la cámara debe
  priorizar ver el destino y el ancla (R18/R19). La de «fijar uno concreto entre varios» apoya enseñar el
  objetivo elegido y dejar corregirlo.

### Gaps
- No se encontró el manual oficial de AoT2. Las dos guías leídas no coinciden en los botones.
- Las teclas de PC (Shift, Tab, rueda) quedan sin verificar.

## 5. Gravity Rush 2 (Sony Japan Studio): apuntar sin fijación real

### Takeaway
Gravity Rush 2 mejora la fijación respecto al primero, pero la prensa sigue viendo el apuntado de combate
poco fiable: es fácil perder el objetivo y salir disparado al vacío, y la cámara empeora las batallas
grandes. El lanzamiento de objetos con estasis sí tiene un cursor de autoapuntado generoso.

### Cited Findings
- *(reseñas)* La patada lanza hacia lo marcado al pulsar, no se puede elegir un objetivo entre muchos y
  acertar en el punto débil de un enemigo móvil es «casi imposible» — [Kotaku](https://kotaku.com/gravity-rush-2-the-kotaku-review-1790999758) ·
  [GameSpot](https://Gamespot.com/reviews/gravity-rush-2-review/1900-6416601/)
  [corregido: https://kotaku.com/gravity-rush-2-the-kotaku-review-1790999758 — Kotaku no describe la patada ni dice «casi imposible»; dice que en batallas llenas cuesta leer el campo, que la cámara «se vuelve loca» o se atasca tras paredes y que cuesta recolocar a Kat. GameSpot rechaza peticiones automáticas: lo demás queda sin verificar]
- Para cambiar la gravedad: R1 para flotar, apuntar la retícula adonde quieres ir y R1 otra vez para
  «caer» en esa dirección; un medidor de energía se gasta mientras flotas — [AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque)
  [verificado: https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque]
- AV Club: la patada deslizante va a un objeto o enemigo fijado, pero es «absurdamente fácil perder la
  fijación y salir disparado al vacío»; «el apuntado es poco fiable y convierte cada encuentro en un
  desastre frenético» — [AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque)
  [verificado: https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque]
- Game Informer: lanzar objetos con estasis funciona mejor que en el primero gracias a un cursor de
  autoapuntado «generoso»; aun así pide una fijación de cámara real, porque el cursor exige centrar la
  cámara en el enemigo y los rápidos salen de cuadro — [Game Informer](https://gameinformer.com/games/gravity_rush_2/b/playstation4/archive/2017/01/20/gravity-rush-2-review.aspx)
  [corregido: https://gameinformer.com/games/gravity_rush_2/b/playstation4/archive/2017/01/20/gravity-rush-2-review.aspx — el autoapuntado que alaba es el de la estasis, no el del combate en general]
- Push Square: mejoras en el funcionamiento de la fijación, pero patear enemigos sigue pidiendo
  paciencia — [Push Square](https://pushsquare.com/reviews/ps4/gravity_rush_2)
  [verificado: https://pushsquare.com/reviews/ps4/gravity_rush_2]; PSU, mejor apuntado y cámara pero los
  mismos problemas en batallas grandes — [PSU](https://www.psu.com/review/31919/gravity-rush-2-review-)
  [sin verificar: PSU rechaza peticiones automáticas]

### Inferences
- R04 (Gravity Rush 1) se amplía con la secuela: perder la fijación a mitad de lanzamiento es la causa
  directa del «objetivo no deseado». Para Acero: si el sistema elige, el jugador tiene que ver qué eligió
  antes de usarlo y poder corregirlo, y la elección no debe perderse a mitad de movimiento.

### Gaps
- No se encontraron detalles técnicos del sistema de apuntado.

## 6. inFAMOUS Second Son (Sucker Punch): poderes de movimiento en ciudad

### Takeaway
Second Son simplificó el movimiento (menos trepar, más poderes rápidos) y la prensa lo alabó. La crítica
de diseño (si el movimiento sirve en casi cualquier edificio, la ciudad se cuida menos) no se pudo
comprobar porque su fuente rechaza peticiones.

### Cited Findings
- *(reseña)* Refina el movimiento y quita gran parte del trepar tedioso de los anteriores; un poder deja
  viajar por conductos de ventilación del suelo al tejado «en un instante» — [Engadget](https://www.engadget.com/2014-03-20-infamous-second-son-review-thank-you-for-smoking.html)
  [verificado: https://www.engadget.com/2014-03-20-infamous-second-son-review-thank-you-for-smoking.html]
- Cambiar de poder a mitad de movimiento multiplica las opciones — [Kotaku](https://kotaku.com/1547941892)
  [sin verificar: la URL devuelve «página no encontrada» (404)]
- El humo trepa con un parkour «bastante lento»; el neón cubre la ciudad muy rápido, incluso corriendo por
  las fachadas — [Digital Trends](https://www.digitaltrends.com/gaming/infamous-second-son-review/)
  [verificado: https://www.digitaltrends.com/gaming/infamous-second-son-review/]
- El movimiento es lo mejor del juego — [GameRevolution](https://www.gamerevolution.com/?p=63407)
  [sin verificar: GameRevolution rechaza peticiones automáticas]
- Crítica: como el movimiento nuevo sirve en casi cualquier edificio, la ciudad está menos cuidada que la
  de inFAMOUS 1 — [TechRaptor](https://techraptor.net/gaming/review/infamous-second-son-review)
  [sin verificar: TechRaptor rechaza peticiones automáticas]

### Inferences
- Aviso para la densidad de metal en Mistborn (con la reserva de que la crítica de TechRaptor no se pudo
  leer): si hay anclas en todas partes, la ciudad deja de dirigir al jugador. Es un argumento a favor de
  colocar el metal (tapas de alcantarilla, farolas) con intención. PC Gamer dice algo parecido del
  lanzacuerdas de Syndicate (sección 10).

### Gaps
- No se encontró información sobre ayuda al apuntado ni sobre cómo se elige el destino del dash.

## 7. Batman Arkham (Rocksteady): puntos de gancho, impulso y planeo

### Takeaway
Batman se engancha a superficies concretas («ciertas superficies» en Asylum). Arkham City añadió el
impulso del gancho (doble toque y mantener: pasa por encima del borde y entra en planeo) y el picado que
convierte caída en velocidad. El icono de HUD y el botón que busca el punto más cercano quedan sin fuente
leída.

### Cited Findings
- *(guía)* Arkham Asylum: los puntos de gancho se marcan en el HUD con el icono del gancho — [Gamepressure (guía)](https://www.gamepressure.com/batmanarkhamasylum/arkham-island-3/z01f72)
  [corregido: https://www.gamepressure.com/batmanarkhamasylum/arkham-island-3/z01f72 — la página es un recorrido de misión; solo dice «usa el gancho para subir» a torres, balcones y tejados; no menciona el icono]
- *(FAQ de jugador)* El gancho solo funciona si hay una cornisa — [FAQ Arkham Asylum](https://gopherproxy.meulie.net/tilde.pink/0/~bencollver/gamefaqs/text/pc/batman-arkham-asylum/batman-arkham-asylum-faqs-57675.txt)
  [sin verificar: la fuente es un espejo de GameFAQs, que rechaza peticiones automáticas]
- *(guía)* Arkham Knight: el *Grapnel Boost* acelera en distancias medias y largas; mantener arriba en la
  cruceta localiza el punto de gancho más cercano — [Prima (guía)](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-movement)
  [sin verificar: Prima rechaza peticiones automáticas]
- Arkham City: en Asylum el gancho iba «a ciertas superficies»; en City, **tocar A dos veces y mantenerlo**
  lanza a Batman por encima de la cornisa y entra directamente en planeo; mantener el gatillo derecho en
  planeo hace un picado; al soltarlo y tirar del stick hacia atrás, la velocidad lo eleva. Un desarrollador:
  los buenos jugadores pueden viajar sin tocar el suelo — [Game Informer](https://gameinformer.com/games/batman_arkham_city/b/ps3/archive/2011/06/09/batman-39-s-new-moves-make-traveling-around-arkham-city-a-breeze.aspx)
  [verificado: https://gameinformer.com/games/batman_arkham_city/b/ps3/archive/2011/06/09/batman-39-s-new-moves-make-traveling-around-arkham-city-a-breeze.aspx]
- *(guía)* Arkham Knight: desde el planeo, doble clic y mantener para el impulso; la versión mejorada pide
  triple clic — [Trusted Reviews (guía)](https://www.trustedreviews.com/opinions/batman-arkham-knight-guide-tips-tricks-and-secrets)
  [sin verificar: Trusted Reviews rechaza peticiones automáticas; el doble toque y mantener está verificado para Arkham City (Game Informer)]

### Inferences
- R03 se amplía: el impulso del gancho es un «pulsar dos veces y mantener» sobre el mismo botón, que
  encadena gancho y planeo sin otro botón. El modelo de puntos discretos sigue siendo el más cercano a lo
  que pide el director, pero el icono y la búsqueda del más cercano necesitan fuente leída.

### Gaps
- No se encontró fuente leída sobre el icono del HUD, si exige línea de visión ni cómo se elige entre dos
  puntos en pantalla.

## 8. Sekiro (FromSoftware): estados del indicador de gancho

### Takeaway
Sekiro solo deja engancharse a puntos colocados a mano y marcados con un círculo. El círculo es gris lejos
y verde al alcance (fuente oficial). El estado «verde tachado» y la dependencia de la cámara solo los dicen
guías que no se pudieron leer.

### Cited Findings
- Página de soporte oficial: verás «marcadores circulares» en los puntos de gancho; cuando uno queda al
  alcance, el símbolo se vuelve verde — [Activision (oficial)](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice)
  [verificado: https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice]
- *(guías)* Al acercarte el icono es gris; se puede usar cuando se vuelve verde — [Gamepressure (guía)](https://www.gamepressure.com/sekiro-shadows-die-twice/grappling-hook/zfc075)
  [verificado: https://www.gamepressure.com/sekiro-shadows-die-twice/grappling-hook/zfc075];
  L2/LT por defecto; algunos puntos usan otro marcador y lanzan a Sekiro **hacia delante** en la dirección
  en que mira, en vez de dejarlo posado — [Fextralife (wiki)](https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook)
  [verificado: https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook]
- *(guía)* En PC el gancho va en F por defecto — [EzzyGameStats (guía)](https://ezzygamestats.com/games/digital-games/2019-games/sekiro-shadows-die-twice/guides/sekiro-controls-guide.html)
  [verificado: https://ezzygamestats.com/games/digital-games/2019-games/sekiro-shadows-die-twice/guides/sekiro-controls-guide.html]
- *(guía)* Verde tachado = bloqueado por un obstáculo o mal ángulo aunque estés al alcance; algunos puntos
  solo enseñan el icono si la cámara está bien orientada — [Twinfinite (guía)](https://twinfinite.net/guides/sekiro-grappling-hook-how-use/)
  [sin verificar: Twinfinite y Supercheats rechazan peticiones automáticas; solo el resumen del buscador lo dice]

### Inferences
- R10 se confirma en lo básico (gris → verde). El estado «tachado» sigue siendo el que más falta hace en
  Acero («el metal está, pero empujar ahora no te lleva adonde quieres»), aunque su fuente queda pendiente.
- Los dos tipos de marcador (posarse frente a lanzarse) son un precedente de enseñar **qué hará** el punto,
  no solo si está disponible.

### Gaps
- No se pudo confirmar el estado tachado ni la dependencia de la cámara con una página leída.

## 9. Dishonored 1 y 2 (Arkane): marcador de Blink y Far Reach

### Takeaway
Blink se apunta con un icono mientras se mantiene el **clic derecho** y se ejecuta al soltarlo; apuntar a
cornisas sirve para subir. El origen de Blink es un consejo de Doug Church; la decisión de última hora fue
de Raf Colantonio: darlo gratis a todos los jugadores. Far Reach (Emily, Dishonored 2) es un tirón físico
durante el que los enemigos pueden verte.

### Cited Findings
- Manual oficial (PC): «Mantén el botón derecho del ratón para activar el icono de Blink, apúntalo con el
  ratón y suelta el botón derecho para hacer Blink. Apunta el icono a cornisas para llegar más alto»; el
  nivel dos da más alcance — [Manual de Dishonored en Steam (oficial)](https://store.steampowered.com/manual/205100)
  [verificado: https://store.steampowered.com/manual/205100]
- *(wiki)* Se teletransporta al soltar el botón izquierdo o R2 — [Dishonored Wiki](https://breezewiki.discard.no/dishonored/wiki/Blink)
  [corregido: https://store.steampowered.com/manual/205100 — en PC es el **botón derecho**; la fuente citada es un espejo de Fandom y no se usó]
- *(wiki)* Si el marcador se convierte en una flecha hacia arriba, el personaje trepa solo tras el Blink;
  usar Blink para subir a una cornisa anula el daño por caída; el alcance es una esfera achatada, mayor en
  horizontal — [Dishonored Wiki](https://breezewiki.discard.no/dishonored/wiki/Blink)
  [sin verificar: la fuente es un espejo de Fandom, que rechaza peticiones automáticas; el manual solo dice «apunta a cornisas para subir»]
- Dishonored 2, Blink: una rama de mejora permite congelar el tiempo mientras no te mueves (como el Daud
  de The Knife of Dunwall); otras usan el impulso del Blink para una patada o permiten asesinar a través de
  ventanas o por encima de cornisas. Far Reach no es teletransporte: Emily tira de sí misma hacia algo
  que agarra y los enemigos pueden verla durante el trayecto; mejorado, atrae objetos y enemigos — [Game Informer](https://gameinformer.com/b/features/archive/2016/05/09/breaking-down-the-new-and-enhanced-powers-of-dishonored-2.aspx)
  [corregido: https://gameinformer.com/b/features/archive/2016/05/09/breaking-down-the-new-and-enhanced-powers-of-dishonored-2.aspx — la página no habla de atravesar cristales ni de una mejora que corrija el destino hacia una cornisa]
- Blink nace de un consejo de Doug Church («premiábamos ir despacio en Thief; yo lo invertiría»). Cerca del
  final del proyecto, Raf Colantonio propuso dar Blink gratis a todos: antes, en las pruebas, «ocho de cada
  diez» jugaban como en un shooter; después, el juego «se transformó» (Harvey Smith en Edge) — [GamesRadar](https://www.gamesradar.com/dishonoreds-defining-power-was-last-minute-call)
  [corregido: https://www.gamesradar.com/dishonoreds-defining-power-was-last-minute-call — la decisión de última hora fue de Colantonio (darlo gratis); la idea es de Church]
- Dishonored 2 añadió en una actualización más de 20 deslizadores de dificultad personalizada, por ejemplo
  lo eficaz que es asomarse tras una barrera o lo rápido que actúan los dardos de sueño — [Bethesda](https://bethesda.net/en-US/news/dishonored-2-update-custom-difficulty-and-mission-select)
  [verificado: https://bethesda.net/en-US/news/dishonored-2-update-custom-difficulty-and-mission-select]

### Inferences
- R05 se amplía: Dishonored es el mejor modelo de «apuntar y ver antes»: mantener = ver dónde acabas,
  soltar = ejecutar. Para Acero sirve como modo de precisión (con el Foco), no como modo por defecto. La
  flecha que anuncia el trepar automático queda pendiente de fuente leída.
- La historia de GamesRadar es útil para el director: el poder de movimiento solo cambió cómo se jugaba
  cuando se dio a todos desde el principio.

### Gaps
- No se encontró ningún ajuste de ayuda a Blink ni de trepar automático en las opciones de Dishonored 2.
- El alcance achatado y la flecha de trepar quedan sin fuente leída.

## 10. Assassin's Creed (Ubisoft): parkour asistido por intención

### Takeaway
Assassin's Creed Unity resolvió el «salto al sitio equivocado» con dos modificadores de intención sobre el
perfil alto: mantener RT + A sube, RT + B baja. Syndicate añadió un lanzacuerdas que PC Gamer ve torpe y
limitado, y cuya novedad se agota antes que el juego.

### Cited Findings
- Unity: con «parkour arriba» Arno apunta a la viga más alta y la más baja solo con «abajo» — [GameSpot](https://www.gamespot.com/articles/assassins-creed-unity-completely-rebuilds-the-seri/1100-6421616/)
  [sin verificar: GameSpot rechaza peticiones automáticas]
- Unity: «ya no te meterás sin querer en una pared» al correr con el gatillo derecho; mantener gatillo
  derecho + A sube y gatillo derecho + B baja (Alex Amancio, director creativo, en vídeos de Ubisoft y Game
  Informer) — [Inquisitr](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/)
  [verificado: https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/] ·
  mantener R2/RT entra en perfil alto; R2 + Círculo / RT + B baja rápido desde cualquier sitio — [GamerGuides (guía)](https://gamerguides.com/assassins-creed-unity/guide/gameplay/game-features/movement-navigation)
  [verificado: https://gamerguides.com/assassins-creed-unity/guide/gameplay/game-features/movement-navigation] ·
  [Stevivor](https://stevivor.com/features/in-depth/depth-e3-assassins-creed-unity/)
  [sin verificar: Stevivor rechaza peticiones automáticas]
- Amancio: «Ahora puedes hacer parkour hacia arriba y hacia abajo» — [Trusted Reviews](https://www.trustedreviews.com/news/assassin-s-creed-unity-interview-with-game-s-creative-director)
  [sin verificar: Trusted Reviews rechaza peticiones automáticas]
- El equipo de Mirage (Ubisoft Bordeaux) se inspiró en el parkour de Unity — [PCGamesN](https://www.pcgamesn.com/assassins-creed-mirage/parkour)
  [verificado: https://www.pcgamesn.com/assassins-creed-mirage/parkour];
  *(opinión)* los juegos posteriores lo redujeron a un simple «subir y bajar» — [GFinity](https://www.gfinityesports.com/article/why-assassins-creed-parkour-peaked-with-unity-and-hasnt-been-the-same-since)
  [verificado: https://www.gfinityesports.com/article/why-assassins-creed-parkour-peaked-with-unity-and-hasnt-been-the-same-since]
- Syndicate: el lanzacuerdas se pega a cualquier superficie de los edificios — [GameSpot (avance)](https://www.gamespot.com/articles/assassin-s-creed-syndicate-s-new-rope-launcher-add/1100-6427218/)
  [sin verificar: GameSpot rechaza peticiones automáticas]; PC Gamer lo ve «bastante torpe y algo
  limitado»: el reseñista se pregunta a menudo por qué no puede lanzarse a un tejado cercano cuando sí llega
  a chimeneas el doble de lejos; y la novedad «se acaba horas antes que el juego» — [PC Gamer](https://www.pcgamer.com/assassins-creed-syndicate-review/)
  [corregido: https://www.pcgamer.com/assassins-creed-syndicate-review/ — PC Gamer contradice que se pegue a cualquier superficie en la práctica: los puntos válidos son limitados y poco previsibles];
  el reseñista de GameSpot apenas usó el viaje rápido — [GameSpot (reseña)](https://gamespot.com/reviews/assassins-creed-syndicate-review/1900-6416291/)
  [sin verificar: GameSpot rechaza peticiones automáticas];
  útil pero decepcionante pese a su utilidad — [Game Developer (blog)](https://www.gamedeveloper.com/business/-ac-syndicate-the-unfulfilled-potential-of-the-rope-launcher)
  [verificado: https://www.gamedeveloper.com/business/-ac-syndicate-the-unfulfilled-potential-of-the-rope-launcher]

### Inferences
- Unity es la prueba de que el modo «por intención» funciona en un juego de sigilo: el jugador no apunta,
  expresa una intención (arriba o abajo) y el sistema elige. Para Acero, una intención explícita («arriba»
  o «lejos») se puede leer de la cámara y del movimiento, como en el modo por intención actual.
- Syndicate avisa de lo contrario: si el jugador no sabe qué puntos valen, el «se pega a todo» del
  marketing se convierte en frustración. Refuerza enseñar el ancla elegida.

### Gaps
- No se encontró una charla ni un postmortem de Ubisoft sobre la asistencia del parkour. La cita del
  diseñador sobre «la viga más alta / la más baja» depende de GameSpot (403).

## 11. Ghostrunner (One More Level): precisión pura

### Takeaway
Ghostrunner exige apuntar con exactitud al punto de gancho, y las guías lo señalan como causa de muertes.
Su modo de asistencia no toca el gancho: ralentiza el juego, acorta las recargas y da un golpe extra.

### Cited Findings
- *(guía)* Muchas caídas por no tener el cursor exactamente sobre el punto de gancho; «si fallas por unos
  pocos clics, el gancho no responde» — [Kakuchopurei (guía)](https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around)
  [verificado: https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around]
- Modo de asistencia (31 de agosto de 2021, gratis): recargas de habilidades más cortas, juego más lento en
  dos grados («lento» o «más lento») y aguantar un golpe extra antes de morir; las tres opciones se activan
  por separado — [Game Informer](https://gameinformer.com/2021/08/31/ghostrunner-gets-flashy-neon-pack-assist-options-and-roguelike-wave-mode)
  [verificado: https://gameinformer.com/2021/08/31/ghostrunner-gets-flashy-neon-pack-assist-options-and-roguelike-wave-mode] ·
  [Engadget](https://www.engadget.com/ghostrunner-assist-mode-dlc-183350979.html)
  [verificado: https://www.engadget.com/ghostrunner-assist-mode-dlc-183350979.html]
- Ghostrunner 2 (reseña del 25 de octubre de 2023): el modo de asistencia aún no había llegado; «el único
  modificador real» era una ayuda al apuntado — [Engadget](https://www.engadget.com/ghostrunner-2-is-brutally-punishing-but-it-feels-too-good-to-give-up-on-160456973.html)
  [verificado: https://www.engadget.com/ghostrunner-2-is-brutally-punishing-but-it-feels-too-good-to-give-up-on-160456973.html]

### Inferences
- Ghostrunner es el polo opuesto a lo que pide el director. Su lección: la ralentización es la asistencia
  que más se valora en movimiento de precisión. Mistborn ya tiene el Foco (tiempo bala), que cumple ese
  papel.

### Gaps
- No se encontró documentación oficial sobre un indicador de alcance o una ayuda al apuntado del gancho.

## 12. Moverse dentro de juegos de sigilo frente a juegos de moverse

### Takeaway
Los juegos de sigilo (Dishonored, Sekiro, Assassin's Creed y, con menos fuente, Batman) usan destinos
discretos o visibles antes de usarlos, con un solo botón y ayuda automática al llegar. Los juegos de
moverse (Spider-Man, Just Cause, Titanfall, Ghostrunner) permiten anclas en casi cualquier sitio y premian
la técnica o el caos.

### Cited Findings
- Sekiro: solo puntos con marcador circular que se vuelve verde al alcance — [Activision (oficial)](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice)
  [verificado: https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice]
- Batman: gancho a «ciertas superficies» y, en City, impulso con doble toque y mantener — [Game Informer](https://gameinformer.com/games/batman_arkham_city/b/ps3/archive/2011/06/09/batman-39-s-new-moves-make-traveling-around-arkham-city-a-breeze.aspx)
  [verificado: https://gameinformer.com/games/batman_arkham_city/b/ps3/archive/2011/06/09/batman-39-s-new-moves-make-traveling-around-arkham-city-a-breeze.aspx];
  icono en el HUD y botón para buscar el más cercano [sin verificar: Prima rechaza peticiones automáticas]
- Dishonored: icono visible mientras se mantiene el clic derecho; ejecutar al soltar — [Manual de Dishonored (oficial)](https://store.steampowered.com/manual/205100)
  [verificado: https://store.steampowered.com/manual/205100]
- Assassin's Creed Unity: intención arriba (RT + A) o abajo (RT + B) — [Inquisitr](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/)
  [verificado: https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/]
- Spider-Man: balanceo sin marcador, ancla elegida por puntuación; puntos de *zip* con mira blanca — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf ; mira blanca en https://screenrant.com/marvels-spider-man-web-slinging-basics-guide-upgrades/]
- Just Cause: se engancha lo que apuntas; tirón automático — [Just Cause Wiki](https://justcause.fandom.com/wiki/Protec_Grappler_G3)
  [sin verificar: Fandom rechaza peticiones automáticas]

### Inferences
- Para «bastante asistido, porque es de sigilo», lo que respaldan los referentes es: **el sistema elige
  (como Spider-Man o AC Unity), pero enseña su elección antes de usarla (como Sekiro y Dishonored)**. Esa
  combinación no aparece entera en ningún juego; es la síntesis propuesta.
- «Siempre algo que hacer en el aire» (P02) lo cubren los juegos de moverse con encadenado: *point
  launch* y *web zip* (Spider-Man), impulso del gancho y picado (Batman). Ninguno exige apuntar fino en el
  aire.

### Gaps
- No se encontraron declaraciones de desarrolladores que comparen la asistencia del movimiento en juegos
  de sigilo y en juegos de moverse; la comparación es inferencia sobre los datos anteriores.

## 13. Opciones de asistencia y accesibilidad

### Takeaway
La asistencia de movimiento rara vez es solo accesibilidad: Spider-Man 2 la trae al máximo y deja bajarla
como reto. Las opciones de accesibilidad son ralentizar el juego (Spider-Man 2 hasta el 30 %), ayudas de
persecución, atajos para combinaciones de botones, alternar en vez de mantener y dificultad personalizada.

### Cited Findings
- Spider-Man 2: deslizador de 10 niveles que empieza en 10 (Stevenson) — [GamesRadar](https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces)
  [verificado: https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces] ·
  [Destructoid](https://www.destructoid.com/psa-theres-a-swing-steering-assistance-slider-in-spider-man-2/)
  [sin verificar: Destructoid rechaza peticiones automáticas]
- Spider-Man 2: 41 opciones de accesibilidad catalogadas: muchas acciones mantenidas pasan a alternar
  (otras no, como elegir destino de viaje rápido); combinaciones de botones asignables a la cruceta; cámara
  que se ajusta sola al correr o balancearse; velocidad del juego hasta un mínimo del 30 %; remapeo del
  mando previsto para diciembre de 2023 — [Family Gaming Database](https://www.familygamingdatabase.com/accessibility/Marvels+Spider-Man+2)
  [verificado: https://www.familygamingdatabase.com/accessibility/Marvels+Spider-Man+2];
  lista oficial — [Insomniac](https://support.insomniac.games/hc/en-us/articles/46730041467027-What-Accessibility-options-does-Marvel-s-Spider-Man-2-feature)
  [sin verificar: support.insomniac.games rechaza peticiones automáticas] ·
  [PlayStation Blog](https://blog.playstation.com/?p=384830)
  [verificado: https://blog.playstation.com/?p=384830 — Velocidad del juego 70/50/30 %, Chase Assist con enganche automático, atajos]
- Ghostrunner: modo de asistencia con juego más lento, recargas cortas y golpe extra — [Game Informer](https://gameinformer.com/2021/08/31/ghostrunner-gets-flashy-neon-pack-assist-options-and-roguelike-wave-mode)
  [verificado: https://gameinformer.com/2021/08/31/ghostrunner-gets-flashy-neon-pack-assist-options-and-roguelike-wave-mode]
- Dishonored 2: más de 20 deslizadores de dificultad — [Bethesda](https://bethesda.net/en-US/news/dishonored-2-update-custom-difficulty-and-mission-select)
  [verificado: https://bethesda.net/en-US/news/dishonored-2-update-custom-difficulty-and-mission-select];
  Dishonored: 23 opciones de accesibilidad catalogadas; Dishonored 2 deja alternar correr y asomarse en vez
  de mantener y asignar dos teclas a una acción — [Family Gaming Database](https://www.familygamingdatabase.com/accessibility/Dishonored)
  [corregido: https://www.familygamingdatabase.com/accessibility/Dishonored — son 23 funciones, no 22]
- Pulsar o mantener en el diseño: Just Cause 4 (pulsar = gancho, mantener = atar) — [Magic Game World (guía)](https://www.magicgameworld.com/just-cause-4-pc-keyboard-controls/)
  [sin verificar: Magic Game World rechaza peticiones automáticas];
  Dishonored (mantener clic derecho = apuntar, soltar = Blink) — [Manual de Dishonored (oficial)](https://store.steampowered.com/manual/205100)
  [corregido: https://store.steampowered.com/manual/205100 — fuente cambiada del espejo de la wiki al manual oficial];
  alas de Spider-Man 2: de botones superiores + Triángulo a **tocar** Triángulo — [Game Developer](https://www.gamedeveloper.com/programming/how-spider-man-2-s-traversal-physics-sling-a-faster-superhero-fantasy)
  [corregido: https://www.gamedeveloper.com/programming/how-spider-man-2-s-traversal-physics-sling-a-faster-superhero-fantasy — la fuente primaria dice «tocar Triángulo»; no dice que sea un botón que activa y desactiva]
- Spider-Man Remastered en PC: alternar balanceo y parkour, con icono en pantalla — [Can I Play That](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/)
  [verificado: https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/]

### Inferences
- Para Mistborn: asistencia de Acero al máximo por defecto, con un deslizador o selector de modo para
  bajarla (retícula = modo «reto», como el deslizador de Spider-Man 2). Accesibilidad aparte: el Foco
  como ralentización, una velocidad global del juego (70/50/30 % como Insomniac) y la opción de mantener o
  alternar, enseñando el modo activo con un icono (Spider-Man Remastered).

### Gaps
- No se pudo leer la lista oficial de Insomniac (403). La de Arkane no se buscó.

## 14. Métricas con las que se ajusta el apuntado

### Takeaway
No se encontró ninguna cifra publicada por estudios sobre tasa de objetivo equivocado, tiempo en el aire o
encadenado. La práctica documentada es registrar los candidatos, sus puntuaciones y las entradas en cada
decisión, y usar pruebas con jugadores que paran cuando algo «se siente raro».

### Cited Findings
- Insomniac pintaba la puntuación de cada candidato y guardaba un historial de balanceos con la trayectoria,
  los anclajes y flechas de entrada, cámara y velocidad en el instante de elegir; en pruebas de usabilidad,
  los jugadores se paraban cuando una cuerda «se sentía rara» y el equipo revisaba ese historial — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]
- *(blog de proveedor)* Un informe de «objetivo equivocado» solo se puede diagnosticar si se guardó la
  lista de candidatos y sus puntuaciones de ese fotograma — [Bugnet](https://bugnet.io/blog/bug-reporting-for-games-with-aim-assist)
  [sin verificar: la página solo carga su texto con JavaScript]
- *(blog de proveedor)* Registrar distancia, ángulo, visibilidad y puntuación de cada candidato; tratar la
  fijación como una máquina de estados reproducible — [Bugnet](https://bugnet.io/blog/bug-reporting-for-games-with-auto-aim-and-lock-on)
  [sin verificar: la página solo carga su texto con JavaScript]
- Un estudio de un shooter de robots pasó de zonas fijas a un sistema de **utilidad** con coeficientes que
  los diseñadores ajustan en tablas. El sistema anterior dividía la pantalla en 5 franjas verticales (2
  rojas, 2 amarillas, 1 verde): el objetivo se elegía solo en la verde (el más cercano); se mantenía
  mientras siguiera en verde o amarilla y no hubiera otro prioritario en la verde, y se soltaba al entrar en
  una roja — [Game Developer](https://gamedeveloper.com/design/how-to-create-a-fair-auto-aiming-system-in-a-robot-shooter-)
  [corregido: https://gamedeveloper.com/design/how-to-create-a-fair-auto-aiming-system-in-a-robot-shooter- — se añaden las zonas, que son un ejemplo publicado de histéresis (elegir en una zona estrecha, soltar solo en una más ancha)]
- *(blog de proveedor)* Más ayuda para objetivos lejanos o pequeños, menos para cercanos o grandes, y que la
  entrada del jugador siempre mande — [Bugnet](https://bugnet.io/blog/how-to-fix-aim-assist-over-or-under-correcting)
  [verificado: https://bugnet.io/blog/how-to-fix-aim-assist-over-or-under-correcting]
- *(foro)* Queja de un jugador (enero de 2022): un gancho que «elige adónde quiere ir, no adónde apunto» — [Foros de Blizzard](https://us.forums.blizzard.com/en/overwatch/t/widow-hook-chooses-where-it-wants-to-go-not-where-i-aim/649224)
  [verificado: https://us.forums.blizzard.com/en/overwatch/t/widow-hook-chooses-where-it-wants-to-go-not-where-i-aim/649224 — solo el título y la fecha; el cuerpo del hilo no cargó]

### Inferences
- Métricas candidatas para Acero, derivadas de lo anterior (no son cifras de ningún estudio):
  1. **Objetivos no deseados por minuto** (fija, < 1): empuje que el jugador corrige o cancela en menos
     de ~1 s, o que lo aleja de la mirada más de un umbral.
  2. **Cambios del ancla elegida por segundo** antes de usarla (parpadeo del marcador). Las zonas del
     shooter de robots sugieren la cura: elegir con un criterio estrecho y soltar con uno más ancho.
  3. **Tiempo en el aire por salto y saltos encadenados** sin tocar el suelo (P02).
  4. **Tiempo hasta el primer ancla válida** al pulsar en zonas con metal.
  5. **Empujes rechazados por puntuación baja** («mejor nada que un mal empuje», Insomniac).

### Gaps
- No se encontró ninguna métrica publicada por Insomniac, Avalanche, Rocksteady, Arkane ni Ubisoft.

## 15. Tabla comparativa de modos de apuntado y elección de objetivo

### Takeaway
Ningún referente usa un solo modo: los mejores combinan elección automática con marcador visible y un
botón aparte para precisión. El modo híbrido (intención + marcador + corrección manual) es el que mejor
cubre «bastante asistido» y «menos de 1 objetivo no deseado por minuto».

### Cited Findings

| Modo | Cómo funciona | A favor | En contra | Juegos (fuente) |
|---|---|---|---|---|
| Retícula | Se engancha lo que hay bajo la mira | Previsible; control total | Exige precisión; en el aire falla; muertes por «casi» | Titanfall 2 ([PC Gamer](https://pcgamer.com/titanfall-2-hands-on-grappling-hooks-laser-mechs-and-a-better-sequel)), Ghostrunner ([guía](https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around)), Just Cause ([guía, sin verificar](https://www.magicgameworld.com/just-cause-4-pc-keyboard-controls/)) |
| Fijación blanda | El juego marca un candidato y se usa al pulsar | Menos precisión necesaria | Poco fiable; la fijación se pierde | Gravity Rush 2 ([AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque), [Game Informer](https://gameinformer.com/games/gravity_rush_2/b/playstation4/archive/2017/01/20/gravity-rush-2-review.aspx)) |
| Punto marcado (con icono de estado) | Puntos discretos con icono que dice si están disponibles | Claro antes de usar; muy pocos fallos | Solo puntos colocados a mano | Sekiro ([Activision](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice)), puntos de *zip* de Spider-Man ([guía](https://screenrant.com/marvels-spider-man-web-slinging-basics-guide-upgrades/)) |
| Intención / selección automática | El jugador da una dirección o intención y el sistema puntúa candidatos | Fluido; sin apuntar; muy asistido | Sin marcador, el jugador no sabe qué eligió; necesita buena puntuación | Balanceo de Spider-Man ([diapositivas](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)), AC Unity ([Inquisitr](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/)) |
| Ciclo manual | Se fija un objetivo y se cambia de parte o de objetivo con el stick | Corrige al instante | Lento en el aire; difícil con varios objetivos | AoT2 ([GamerTweak](https://gamertweak.com/how-to-kill-a-titan-in-attack-of-the-titan-2-final-battle), [We Got This Covered](https://wegotthiscovered.com/gaming/attack-titan-2-review/)) |
| Precisión con tiempo lento | Un modo casi para el tiempo y se apunta a una parte | Precisión sin prisa | Interrumpe el ritmo | AoT3 Focus Mode ([RPG Site](https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode)) |
| Híbrido | Elección automática + marcador + corrección | Lo mejor de ambos; aguanta sigilo y aire | Más complejo de ajustar y de enseñar | Spider-Man (balanceo automático + puntos marcados), Dishonored (icono al mantener + ejecutar al soltar, [manual](https://store.steampowered.com/manual/205100)), AoT2 (fijar + ciclo + anclaje automático) |

Verificación de la tabla: todas las fuentes enlazadas se leyeron salvo la de Just Cause [sin verificar:
Magic Game World rechaza peticiones automáticas]. Se quitaron de la tabla la wiki de Titanfall y la guía
de Batman de Prima (no leídas) y la guía de PC de AoT2 (no leída). Se añadió la fila de precisión con
tiempo lento [verificado: https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode].

### Inferences
- Propuesta para el informe (inferencia): **híbrido por defecto** = modo por intención actual + marcador
  visible del ancla elegida con estados tipo Sekiro (disponible / lejos / no te lleva adonde miras) +
  rueda del ratón o Tab para ciclar (AoT2, teclas pendientes de verificar) + modo de precisión con el Foco
  (Dishonored, AoT3). Retícula pura como opción de «reto» (deslizador de Spider-Man 2).
- Los modos «intención» e «híbrido» son los únicos que permiten elegir un metal **detrás** del jugador
  (empujar para ir hacia delante), que es lo que necesita Acero y ningún gancho de referencia hace.

### Gaps
- No hay datos públicos que comparen modos con métricas; las ventajas y desventajas salen de reseñas y
  guías.

## 16. Cambios propuestos a R01–R13 de la biblia

### Takeaway
R01, R05, R06 y R10 se confirman y se precisan; R04 se amplía; R03 se amplía con el impulso del gancho de
Arkham City; R02 y R08 quedan con datos de controles sin verificar. Se proponen dos referencias nuevas.

### Cited Findings
- **R01 (Spider-Man)**: añadir el algoritmo (punto ideal desde el stick, volúmenes procedurales, cuatro
  términos con suma ponderada, descartar malas cuerdas, ancla sobre el borde), las asistencias invisibles,
  los puntos marcados en L2 + R2 y el deslizador de 10 niveles al máximo en Spider-Man 2 — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
  [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf] ·
  [GamesRadar](https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces)
  [verificado: https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces]
- **R02 (Just Cause)**: tirón automático y pulsar/mantener en el mismo botón [sin verificar: Fandom y Magic
  Game World rechazan peticiones automáticas]; modificaciones del gancho en JC4 — [PC Gamer](https://www.pcgamer.com/just-cause-4s-new-moddable-grappling-hook-makes-it-the-smartest-just-cause-yet)
  [verificado: https://www.pcgamer.com/just-cause-4s-new-moddable-grappling-hook-makes-it-the-smartest-just-cause-yet]
- **R03 (Batman)**: añadir el impulso del gancho (doble toque y mantener) y el picado — [Game Informer](https://gameinformer.com/games/batman_arkham_city/b/ps3/archive/2011/06/09/batman-39-s-new-moves-make-traveling-around-arkham-city-a-breeze.aspx)
  [verificado: https://gameinformer.com/games/batman_arkham_city/b/ps3/archive/2011/06/09/batman-39-s-new-moves-make-traveling-around-arkham-city-a-breeze.aspx];
  icono y búsqueda del más cercano [sin verificar: Prima rechaza peticiones automáticas]
- **R04 (Gravity Rush)**: añadir la crítica de apuntado de la secuela — [AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque)
  [verificado: https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque]
- **R05 (Dishonored)**: mantener clic derecho = icono, soltar = Blink, apuntar a cornisas para subir — [Manual (oficial)](https://store.steampowered.com/manual/205100)
  [verificado: https://store.steampowered.com/manual/205100]; flecha de trepar y alcance achatado [sin verificar: solo en un espejo de Fandom]
- **R06 (AoT)**: añadir ciclo de parte con el stick derecho, ruptura del cable si algo se interpone y el
  Focus Mode de AoT3 — [Player.One (guía)](https://www.player.one/attack-titan-combat-guide-how-subjugate-titans-ease-553150)
  [verificado: https://www.player.one/attack-titan-combat-guide-how-subjugate-titans-ease-553150] ·
  [RPG Site](https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode)
  [verificado: https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode];
  Tab y rueda en PC [sin verificar: Magic Game World rechaza peticiones automáticas]
- **R08 (Titanfall 2)**: «se engancha a cualquier superficie» — [PC Gamer](https://pcgamer.com/titanfall-2-hands-on-grappling-hooks-laser-mechs-and-a-better-sequel)
  [verificado: https://pcgamer.com/titanfall-2-hands-on-grappling-hooks-laser-mechs-and-a-better-sequel];
  ruptura por línea de visión [sin verificar: Fandom rechaza peticiones automáticas]
- **R10 (Sekiro)**: confirmado gris → verde con fuente oficial; añadir los puntos que lanzan hacia delante — [Activision (oficial)](https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice)
  [verificado: https://support.activision.com/sekiro/articles/using-the-shinobi-prosthetic-in-sekiro-shadows-die-twice] ·
  [Fextralife](https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook)
  [verificado: https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook];
  verde tachado y dependencia de la cámara [sin verificar: Twinfinite rechaza peticiones automáticas]
- Nuevas candidatas: **AC Unity, parkour arriba/abajo** (intención en un juego de sigilo) — [Inquisitr](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/)
  [verificado: https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/];
  **Ghostrunner** (contraejemplo de precisión pura) — [Kakuchopurei (guía)](https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around)
  [verificado: https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around]

### Inferences
- R14–R16 están reservadas en la biblia para Mirror's Edge, Dying Light, Ghostrunner, Zelda TOTK,
  inFAMOUS Second Son y Star Wars Jedi; AC Unity no está en esa lista, así que necesitaría un código
  propio.

### Gaps
- R07, R09, R11, R12 y R13 no se investigaron en esta tanda (fuera del alcance del apuntado).
- Datos borrados o rebajados en la revisión del 2026-12-09 porque las fuentes leídas los contradicen:
  «montones de puntos concretos» (Game Informer no lo dice); «un lío de ajustar» (era el control de
  despliegue); Blink con clic izquierdo (es el derecho); Blink atraviesa cristales y mejora para corregir
  hacia cornisas (Game Informer no lo dice); 22 opciones de Dishonored (son 23); armas de AoT2 «para apuntar
  a otra parte» (activan el *break shot*); icono del HUD en la página de Gamepressure de Batman (no lo
  menciona); lanzacuerdas de Syndicate «a cualquier superficie» (PC Gamer dice que es limitado).
