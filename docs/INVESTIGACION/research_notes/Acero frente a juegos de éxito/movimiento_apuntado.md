# Acero frente a juegos de éxito: moverse asistido y elegir el ancla (apuntado)

Nota de método (léase antes de usar las fuentes): en esta sesión la descarga directa de páginas estaba
bloqueada para gamesradar.com, theringer.com, support.insomniac.games, media.gdcvault.com y
gamedeveloper.com. Todo lo que sigue sale de los fragmentos que devuelve el buscador sobre esas
páginas, no de una lectura completa. Las etiquetas *(guía)*, *(wiki)*, *(foro)* y *(reseña)* indican
el tipo de fuente. Las referencias R01–R13 son las de `docs/BIBLIA/03_REFERENCIAS.md`.

## 1. Marvel's Spider-Man 1 y 2 (Insomniac): cómo elige el punto de anclaje, cómo lo enseña y cuánto asiste

### Takeaway
Spider-Man no apunta: convierte la dirección del stick en un «punto ideal» (pendiente y longitud de
cuerda ideales), puntúa candidatos contra ese ideal y elige el mejor; además hace trampas a favor del
jugador (deja que el ancla suba por encima del borde del edificio). Los saltos a puntos concretos
(posarse, *point launch*) sí se enseñan con un marcador blanco y se activan con un botón aparte. En
Spider-Man 2 la asistencia es un deslizador que viene al máximo y solo se baja para pedir más reto.

### Cited Findings
- Charla GDC 2019 «Concrete Jungle Gym: Building Traversal in Marvel's Spider-Man», de Doug Sheahan
  (programador jefe de jugabilidad); cubre cómo se construyó y evolucionó el balanceo — [GDC Vault](https://gdcvault.com/play/1026422/Concrete-Jungle-Gym-Building-Traversal)
- Diapositivas de esa charla: se parte de un punto de referencia y se transforma la dirección de entrada
  del jugador en una posición del mundo que representa el ancla ideal, aplicando una «pendiente ideal» y
  una «longitud de cuerda ideal» — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
- Mismas diapositivas: cada candidato recibe una puntuación; un término parte del ángulo entre la
  dirección de entrada y la dirección hacia el ancla; la vista de depuración pinta la puntuación encima
  de cada candidato — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
- Mismas diapositivas: había una altura mínima del ancla sobre el personaje, y el equipo deja
  «en secreto» que el ancla simulada suba por encima del borde del edificio para que el jugador pueda
  engancharse antes — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
- Mismas diapositivas: la posición del personaje en pantalla baja y luego sube durante el balanceo para
  que se sienta el arco; ideas parecidas se aplican al *web zip* y al *point launch* para dar impacto — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
- Resumen generado por IA del vídeo de la charla (no verificado): primero probaron con rayos
  (*raycasts*), con poca resolución y huecos; después puntuaron candidatos por alineación con la
  entrada, distancia y pendiente — [gist.ly (resumen IA)](https://gist.ly/youtube-summarizer/behind-the-scenes-spider-mans-realistic-swinging)
- El código calcula el mejor punto según adónde intentas ir, hacia dónde diriges y cómo son los
  edificios de alrededor; no hay puntos prefijados: la telaraña se pega en cualquier parte de la fachada
  (normalmente arriba) — [The Ringer](https://www.theringer.com/2018/9/24/17895602/marvels-spider-man-swing-success);
  en tensión con Insomniac en Variety: «cada pieza de arquitectura de la ciudad está etiquetada con
  sitios donde se puede pegar la telaraña» y el sistema busca «los puntos perfectos para conservar tu
  impulso» — [Variety](https://variety.com/2018/gaming/news/spider-man-tech-insomniac-interview-1202930094/)
- Además de balancearse, Spider-Man puede posarse en «montones de puntos concretos» de edificios y
  señales y usarlos como plataforma de lanzamiento — [Game Informer](https://gameinformer.com/feature/spider-man/the-hero-we-need)
- *(guías)* L2+R2 lanza a Spider-Man a un punto de apoyo marcado con un círculo blanco en la interfaz
  mientras te balanceas; lo que admite *zip* se marca con un símbolo de mira blanco; saltar justo antes
  de llegar hace el *point launch* (más impulso si se clava el momento); X sin telaraña es el *web zip*,
  un empujón corto hacia delante que, con el stick en una dirección, permite giros cerrados — [Red Bull (guía)](https://www.redbull.com/gb-en/spider-man-ps4-web-swinging-tips-guide) ·
  [Screen Rant (guía)](https://screenrant.com/marvels-spider-man-web-slinging-basics-guide-upgrades/) ·
  [Kakuchopurei (guía)](https://kakuchopurei.com/2018/09/marvels-spider-man-guide-how-to-do-whatever-a-spider-can-ps4)
- *(guía)* La habilidad «Point Launch Boost» añade pulsar X al tocar el punto para aumentar mucho la
  distancia del lanzamiento — [Fandom (guía)](https://www.fandom.com/articles/spider-man-ps4-skills-guide)
- Spider-Man 2: «Swing Assistance» viene a 10 por defecto y se puede bajar para exigir más precisión;
  James Stevenson (Insomniac): «no es un ajuste de accesibilidad, es lo contrario» — [GamingBolt](https://gamingbolt.com/marvels-spider-man-2-will-let-you-make-swinging-more-skill-based/amp) ·
  [Push Square](https://www.pushsquare.com/news/2023/10/spider-man-2-ps5-will-empower-you-to-make-the-swinging-much-tougher) ·
  [GamesRadar](https://www.gamesradar.com/marvels-spider-man-2-has-adjustable-swing-assist-as-well-as-fall-damage-so-you-can-really-put-peter-and-miles-through-their-paces)
- Spider-Man 2 también tiene «Swing Steering Assistance», al máximo por defecto; con asistencia sigues
  teniendo mucho control en el aire y cambias la trayectoria con facilidad — [Destructoid](https://www.destructoid.com/psa-theres-a-swing-steering-assistance-slider-in-spider-man-2/);
  las guías discrepan en el rango (1–10 o 0–10) y dicen que ayuda a ir en línea recta y evitar choques — [Prima (guía)](https://primagames.com/tips/how-to-turn-off-swing-assistance-in-spider-man-2)
- *(foro, especulación)* Un jugador supone que el nivel 10 equivale a los juegos anteriores: «si estás
  cerca de algo lo bastante alto, se engancha solo»; el propio artículo dice que el funcionamiento exacto
  sigue siendo «algo misterioso» — [Spieltimes](https://www.spieltimes.io/news/spider-man-2-web-swinging-assist/)
- Charla GDC 2024 «Higher, Faster, Farther: Evolving Traversal in Marvel's Spider-Man 2» (Doug Sheahan,
  director sénior de programación): cómo ampliaron el sistema con mecánicas como las alas de telaraña — [Programa GDC 2024](https://schedule.gdconf.com/session/higher-faster-farther-evolving-traversal-in-marvels-spider-man-2/900249) ·
  [GDC Vault](https://gdcvault.com/play/1034327/Higher-Faster-Farther-Evolving-Traversal)
- En esa charla las alas de telaraña se describen como «un lío» de ajustar — [Game Developer en X](https://x.com/gamedevdotcom/status/1770888356303421776) ·
  [Game Developer](https://www.gamedeveloper.com/programming/how-spider-man-2-s-traversal-physics-sling-a-faster-superhero-fantasy)
- *(secundaria, sin verificar)* Las alas se activaban al principio manteniendo los gatillos y pulsando
  Triángulo; en la versión final se simplificó; Sheahan quería que se usaran «de forma oportunista»,
  integradas en el resto del movimiento, no en exclusiva — [Cheat Code Central](https://www.cheatcc.com/articles/how-insomniac-tuned-spider-man-s-swing-to-feel-so-fast/) ·
  [Game Informer (avance 2023)](https://gameinformer.com/preview/2023/09/15/weaving-a-stronger-web)
- Ryan Smith (director del juego): las alas se diseñaron para complementar el balanceo; con los túneles
  de viento se cruza el mapa «súper rápido» — [GameSpot](https://www.gamespot.com/articles/marvels-spider-man-2-new-gameplay-enhancements-turn-you-into-acrobatic-improvisers/1100-6516175/)

### Inferences
- R01 se confirma y se precisa: el «ancla asistida que sabe adónde querías ir» es literalmente un
  sistema de puntuación de candidatos contra un punto ideal derivado de la dirección de entrada. Es el
  mismo principio que el modo «por intención» de Mistborn; la diferencia es que en Acero el punto ideal
  está **detrás** de la dirección deseada (empujas lejos del metal), no delante y arriba.
- Spider-Man separa dos sistemas: (a) balanceo continuo, totalmente automático, sin marcador; (b) saltos a
  puntos discretos (*zip*, *point launch*, posarse) con marcador visible y botón propio. Para un juego de
  sigilo, (b) es el más útil: el jugador ve el objetivo antes de comprometerse.
- La «trampa del borde» (dejar que el ancla quede más alta de lo físico) es el tipo de sacrificio de
  realismo que permite 00_DECISIONES («diversión por encima del realismo»).
- La pantalla de depuración con la puntuación de cada candidato es una herramienta barata y útil para
  medir objetivos no deseados en Mistborn.

### Gaps
- No se pudo leer el PDF completo: faltan los pesos exactos de la puntuación, cómo se rompen los empates
  y si hay histéresis (que el ancla elegida no salte entre candidatos).
- No se pudo confirmar qué cambia exactamente cada nivel del deslizador de asistencia en Spider-Man 2.
- Contradicción sin resolver: «sin puntos prefijados» (The Ringer) frente a «arquitectura etiquetada»
  (Variety). Lectura probable: geometría marcada como apta, sin puntos colocados a mano; no confirmado.
- Una nota de prensa habla de ralentizar el juego al 30 % en Spider-Man 2; no se localizó la fuente
  exacta.

## 2. Just Cause 3 y 4 (Avalanche): gancho, tirón automático y ataduras

### Takeaway
El gancho de Just Cause es de retícula pura: lo que apuntas es lo que enganchas. Desde Just Cause 3 el
tirón es automático (no se recoge cable a mano). La complejidad está en las ataduras entre dos objetos,
no en elegir el ancla. No se encontró ninguna fuente sobre un indicador de alcance en la retícula.

### Cited Findings
- *(wiki)* En Just Cause 3 el gancho tira solo de Rico hacia el objetivo (o del objetivo hacia Rico); ya
  no se puede recoger cable a mano — [Just Cause Wiki](https://justcause.fandom.com/wiki/Protec_Grappler_G3)
- *(guía)* Just Cause 4 en PC: clic derecho; pulsar = engancharse, mantener = atar; Ctrl cancela el
  tirón; X suelta las ataduras; F es la acción del gancho — [Magic Game World (guía)](https://www.magicgameworld.com/just-cause-4-pc-keyboard-controls/)
- *(guía)* Mantener el botón (en lugar de pulsarlo) fija el gancho a un objeto y permite disparar un
  segundo gancho a otro objetivo — [Twinfinite (guía)](https://twinfinite.net/guides/just-cause-4-tether-release-tethers-how-to/)
- *(guía)* El gancho puede atar dos objetos entre sí; es la base de casi todos los trucos de atadura — [Ten Ton Hammer (guía)](https://www.tentonhammer.com/guides/just-cause-3-tethering-tips)
- R02 ya recoge: gancho + paracaídas + traje aéreo con transición fluida, «tirachinas», frenar se
  consideró menos divertido — [Stevivor](https://stevivor.com/features/interviews/interview-avalanche-studios-omar-shakir-on-just-cause-3)

### Inferences
- Just Cause es el contraejemplo de «bastante asistido»: funciona porque el juego es de caos y no castiga
  fallar. En un juego de sigilo, la retícula pura sube el riesgo de objetivo no deseado.
- El esquema pulsar/mantener del mismo botón (pulsar = acción simple; mantener = acción de dos pasos) es
  una pauta probada en teclado y ratón que encaja con los controles contextuales de Mistborn.

### Gaps
- Sin fuente sobre el alcance del gancho, el aspecto de la retícula o si cambia de color dentro de
  alcance. Las marcas verdes y rojas que citan las guías son miras láser enemigas, no del gancho.

## 3. Titanfall 2 (Respawn): gancho en primera persona e impulso

### Takeaway
Retícula sin selección: el gancho sale hacia donde miras y se pega a lo primero que toca. Se suelta solo
si pierdes la línea de visión. El impulso se gana con técnica (mirar abajo, saltar al conectar), no con
asistencia.

### Cited Findings
- *(wiki)* El gancho se dispara contra paredes o cornisas y se recoge tirando del piloto; se suelta si el
  punto sale de la línea de visión; mirar hacia abajo hace que el piloto pendule hacia el suelo y gane
  velocidad; saltar en el momento de conectar permite doble salto durante el tirón; atrae a pilotos
  enemigos, que no pueden disparar mientras los arrastras (sí golpear) — [Titanfall Wiki](https://titanfall.fandom.com/wiki/Grapple)
- *(guía)* Se apunta al destino y se pulsa el botón; el gancho se pega a cualquier cosa que encuentre en
  su camino — [Twinfinite (guía)](https://twinfinite.net/guides/titanfall-2-how-to-grapple/)

### Inferences
- R08 se amplía: ya no es «solo reseñas/foros», hay datos de wiki y guías. La regla útil para Acero es
  la ruptura por línea de visión: un ancla que deja de verse se suelta sola, lo que evita empujes contra
  metal oculto (ruidoso en un juego de sigilo).

### Gaps
- No se encontraron cifras de alcance ni de ayuda al apuntado del gancho.

## 4. Attack on Titan 2 / Wings of Freedom (Omega Force): fijar objetivo y elegir parte

### Takeaway
AoT combina fijación de objetivo con ciclo manual: fijas un titán, cambias de titán o de parte con el
stick derecho (en PC, Tab y rueda del ratón) y el anclaje y el acercamiento son automáticos. Se alaba la
sensación de vuelo y se critica, sobre todo, la cámara.

### Cited Findings
- *(guía)* RB/R1 entra en modo combate e Y/Triángulo lanza un ancla al cuerpo del titán; el stick derecho
  cambia el foco y Y/Triángulo ancla al instante — [GamerTweak (guía)](https://gamertweak.com/how-to-kill-a-titan-in-attack-of-the-titan-2-final-battle)
- *(guía)* Con varios titanes, el stick derecho cambia de uno a otro — [Player.One (guía)](https://www.player.one/attack-titan-combat-guide-how-subjugate-titans-ease-553150)
- *(guía)* En PC: fijar titán con Shift izquierdo, Tab cambia de objetivo y la rueda del ratón cambia la
  parte del cuerpo — [Magic Game World (guía)](https://www.magicgameworld.com/attack-on-titan-2-pc-keyboard-controls/)
- AoT2: Final Battle: las armas de fuego sirven para apuntar a otra parte del cuerpo — [Nintendo Everything (avance)](https://nintendoeverything.com/aot2-final-battle-producer-demos-new-features-secrets-more-our-hands-on-impressions/)
- Página oficial del sistema (Wings of Freedom): «movilidad omnidireccional × destrucción de partes» — [Koei Tecmo Europe](https://koeitecmoeurope.com/attackontitan/system.html)
- *(reseñas)* Se alaba que el equipo de maniobras y el impulso permiten cruzar mapas enormes y capturan
  la emoción de moverse por los pueblos; se critica que la cámara se queda detrás de edificios y árboles,
  ángulos locos, problemas en combates intensos, que te enganchas en el terreno o en partes del titán, y
  que el sistema cuesta de dominar — [GameSpot](https://gamespot.com/reviews/attack-on-titan-2-review-colossal-action/1900-6416878/) ·
  [CinemaBlend](https://cinemablend.com/games/2398521/attack-on-titan-2-review) ·
  [Windows Central](https://www.windowscentral.com/attack-titan-2-xbox-one-review-step-over-original) ·
  [We Got This Covered](https://wegotthiscovered.com/gaming/attack-titan-2-review/)
- *(reseña)* Los ataques por sorpresa se hacen con R2 fijando el titán a través de una mira — mismas reseñas.

### Inferences
- R06 se confirma y se amplía: el modelo útil para Mistborn es «fijar + ciclo manual + recorrido
  automático». La rueda del ratón para ciclar partes es una correspondencia de teclado y ratón probada en
  un juego comercial.
- La crítica de cámara es directa para Acero: cuando el sistema mueve al personaje solo, la cámara debe
  priorizar ver el destino y el ancla (R18/R19).

### Gaps
- No se encontró el manual oficial de AoT2. Las guías no coinciden del todo en los botones.
- R06 menciona «AoT 3» con selección manual de partes; existe un avance de RPG Site sobre un «Focus
  Mode» ([RPG Site](https://www.rpgsite.net/preview/21460-attack-on-titan-3-revamps-its-combat-controls-with-focus-mode)),
  pero no se pudo leer su contenido.

## 5. Gravity Rush 2 (Sony Japan Studio): apuntar sin fijación real

### Takeaway
Gravity Rush 2 usa una fijación blanda: la patada te lanza hacia lo que estuviera marcado al pulsar, sin
poder fijar ni seguir un objetivo. La crítica es constante: mejoró respecto al primero, pero sigue siendo
poco fiable contra objetivos que se mueven y en combates grandes.

### Cited Findings
- *(reseñas)* No hay fijación completa: la patada te lanza hacia lo marcado al pulsar; no se puede hacer
  que la cámara siga a un objetivo ni elegir uno entre muchos; acertar en el punto débil de un enemigo
  que se mueve es «casi imposible»; tras fallar hay que recolocarlo con la cámara — [Kotaku](https://kotaku.com/gravity-rush-2-the-kotaku-review-1790999758) ·
  [GameSpot](https://Gamespot.com/reviews/gravity-rush-2-review/1900-6416601/)
- Mejora frente al primero: Push Square cita mejoras en la fijación; PSU, mejor apuntado y cámara, pero
  los mismos problemas en batallas grandes — [Push Square](https://pushsquare.com/reviews/ps4/gravity_rush_2) ·
  [PSU](https://www.psu.com/review/31919/gravity-rush-2-review-)
- AV Club: apuntado poco fiable que convierte cada encuentro en «un desastre frenético»; Game Informer:
  no tener que apuntar con precisión hace el combate menos pesado, pero echa en falta una fijación real — [AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque) ·
  [Game Informer](https://gameinformer.com/games/gravity_rush_2/b/playstation4/archive/2017/01/20/gravity-rush-2-review.aspx)

### Inferences
- R04 (Gravity Rush 1) se amplía con la secuela: la fijación blanda sin forma de confirmar ni corregir
  el objetivo es la causa directa del «objetivo no deseado». Para Acero: si el sistema elige, el jugador
  tiene que ver qué eligió antes de usarlo y poder corregirlo.

### Gaps
- No se encontraron detalles técnicos del sistema de apuntado ni críticas concretas al campo de estasis.

## 6. inFAMOUS Second Son (Sucker Punch): poderes de movimiento en ciudad

### Takeaway
Second Son simplificó el movimiento (menos trepar, más poderes rápidos) y la prensa lo alabó. La crítica
de diseño: si el movimiento sirve en casi cualquier edificio, la ciudad se diseña con menos cuidado.

### Cited Findings
- *(reseñas)* Refina el movimiento y quita gran parte del trepar tedioso de los anteriores — [Engadget](https://www.engadget.com/2014-03-20-infamous-second-son-review-thank-you-for-smoking.html)
- Cambiar de poder a mitad de movimiento multiplica las opciones — [Kotaku](https://kotaku.com/1547941892)
- El humo trepa despacio; el neón es muy rápido — [Digital Trends](https://www.digitaltrends.com/gaming/infamous-second-son-review/)
- El movimiento es lo mejor del juego — [GameRevolution](https://www.gamerevolution.com/?p=63407)
- Crítica: como el movimiento nuevo sirve en casi cualquier edificio, la ciudad está menos cuidada que la
  de inFAMOUS 1 — [TechRaptor](https://techraptor.net/gaming/review/infamous-second-son-review)

### Inferences
- Aviso para la densidad de metal en Mistborn: si hay anclas en todas partes, la ciudad deja de dirigir
  al jugador. Es un argumento a favor de colocar el metal (tapas de alcantarilla, farolas) con intención.

### Gaps
- No se encontró información sobre ayuda al apuntado ni sobre cómo se elige el destino del dash.

## 7. Batman Arkham (Rocksteady): puntos de gancho marcados, impulso y planeo

### Takeaway
Batman usa puntos de gancho discretos que el juego marca con un icono; un botón te lleva al punto
señalado y otro botón busca el más cercano. El impulso se gana con el *Grapnel Boost* y con el picado,
que convierte caída en velocidad horizontal.

### Cited Findings
- *(guía)* Arkham Asylum: los puntos de gancho se marcan en el HUD con el icono del gancho — [Gamepressure (guía)](https://www.gamepressure.com/batmanarkhamasylum/arkham-island-3/z01f72)
- *(FAQ de jugador)* El gancho solo funciona si hay una cornisa — [FAQ Arkham Asylum](https://gopherproxy.meulie.net/tilde.pink/0/~bencollver/gamefaqs/text/pc/batman-arkham-asylum/batman-arkham-asylum-faqs-57675.txt)
- *(guía)* Arkham Knight: el *Grapnel Boost* acelera el gancho en distancias medias y largas y te lanza
  por encima del punto; mantener arriba en la cruceta hace un análisis del entorno que localiza el punto
  de gancho más cercano mientras corres o planeas — [Prima (guía)](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-movement)
- *(guía)* Desde el planeo, con un punto por delante y por encima, el impulso se activa con doble clic y
  manteniendo el botón de planear; la versión mejorada pide triple clic — [Trusted Reviews (guía)](https://www.trustedreviews.com/opinions/batman-arkham-knight-guide-tips-tricks-and-secrets)
- R03 ya recoge: picado que convierte altura en velocidad — [Game Informer](https://gameinformer.com/games/batman_arkham_city/b/ps3/archive/2011/06/09/batman-39-s-new-moves-make-traveling-around-arkham-city-a-breeze.aspx)

### Inferences
- R03 se amplía: el modelo de Batman (puntos discretos, icono visible, un botón para ir y otro para
  buscar el más cercano) es el más cercano a lo que pide el director para un juego de sigilo. En
  Mistborn, las «gárgolas» de Hierro (00_DECISIONES) encajan con este modelo.

### Gaps
- No se encontró si el icono exige línea de visión ni cómo se elige entre dos puntos en pantalla.

## 8. Sekiro (FromSoftware): estados del indicador de gancho

### Takeaway
Sekiro solo deja engancharse a puntos colocados a mano. Un icono con estados dice si el punto está
lejos, disponible o bloqueado, y solo aparece si la cámara lo encuadra.

### Cited Findings
- *(guías)* Icono gris = demasiado lejos; verde = al alcance; verde tachado = bloqueado por un obstáculo o
  mal ángulo aunque estés al alcance; solo aparece si la cámara está bien orientada — [Twinfinite (guía)](https://twinfinite.net/guides/sekiro-grappling-hook-how-use/) ·
  [Fextralife (wiki)](https://sekiroshadowsdietwice.wiki.fextralife.com/Grappling+Hook) ·
  [Gamepressure (guía)](https://www.gamepressure.com/sekiro-shadows-die-twice/grappling-hook/zfc075)

### Inferences
- R10 se confirma. El estado «tachado» es el que más falta hace en Acero: decir «este metal está, pero
  empujar ahora no te lleva adonde quieres» evita el objetivo no deseado.

### Gaps
- Una guía describe el estado «fuera de alcance» como círculo blanco en vez de gris; no se pudo
  identificar con certeza cuál de los resultados lo dice.

## 9. Dishonored 1 y 2 (Arkane): marcador de Blink y Far Reach

### Takeaway
Blink se apunta con un marcador mientras se mantiene el botón y se ejecuta al soltar. El marcador cambia
a una flecha hacia arriba cuando el destino es una cornisa, y entonces el personaje trepa solo. El
alcance es más largo en horizontal que en vertical.

### Cited Findings
- *(wiki)* Si el marcador se convierte en una flecha hacia arriba, el personaje sube automáticamente
  encima del objeto tras el Blink; usar Blink para subir a una cornisa anula el daño por caída; el
  alcance es una esfera achatada, mucho mayor en horizontal que en vertical — [Dishonored Wiki](https://breezewiki.discard.no/dishonored/wiki/Blink)
- *(wiki)* Se apunta un marcador y se teletransporta al soltar el botón izquierdo o R2 — [Dishonored Wiki](https://breezewiki.discard.no/dishonored/wiki/Blink)
- Dishonored 2: Blink atraviesa cristales; Game Informer cuenta una mejora que facilita corregir el
  destino hacia una cornisa — [Game Informer](https://gameinformer.com/b/features/archive/2016/05/09/breaking-down-the-new-and-enhanced-powers-of-dishonored-2.aspx)
- Blink fue una decisión de última hora atribuida a Doug Church — [GamesRadar](https://www.gamesradar.com/dishonoreds-defining-power-was-last-minute-call)
- Dishonored 2 añadió en una actualización más de 20 deslizadores de dificultad personalizada — [Bethesda](https://bethesda.net/en-US/news/dishonored-2-update-custom-difficulty-and-mission-select)

### Inferences
- R05 se amplía: Dishonored es el mejor modelo de «apuntar y ver antes»: mantener = ver dónde acabas,
  soltar = ejecutar, y un cambio de icono anuncia la ayuda automática (trepar). Para Acero sirve como modo
  de precisión (con el Foco), no como modo por defecto.
- El alcance achatado (más horizontal que vertical) es una decisión de diseño que se podría copiar en
  Acero para que el sistema prefiera anclas que te lleven por los tejados.

### Gaps
- No se encontró ningún ajuste de ayuda a Blink ni de trepar automático en las opciones de Dishonored 2.
- No se pudo confirmar el nombre de la mejora de Blink que cita Game Informer.

## 10. Assassin's Creed (Ubisoft): parkour asistido por intención

### Takeaway
Assassin's Creed Unity resolvió el «salto al sitio equivocado» con dos botones de intención: «parkour
arriba» y «parkour abajo». El sistema elige la viga más alta o la más baja según el botón. Syndicate
añadió un lanzacuerdas a cualquier superficie, alabado al principio pero acusado de aburrir.

### Cited Findings
- Unity añade «parkour arriba» y «parkour abajo» para subir a los tejados o bajar al suelo; con arriba,
  Arno apunta a la viga más alta y la más baja solo con abajo; antes siempre saltaba a la más alta — [GameSpot](https://www.gamespot.com/articles/assassins-creed-unity-completely-rebuilds-the-seri/1100-6421616/)
- Mantener el gatillo derecho activa el modo parkour y A o B eligen subir o bajar — [Stevivor](https://stevivor.com/features/in-depth/depth-e3-assassins-creed-unity/)
- Alex Amancio (director creativo): «Ahora puedes hacer parkour hacia arriba y hacia abajo. Es mucho más
  dinámico» — [Trusted Reviews](https://www.trustedreviews.com/news/assassin-s-creed-unity-interview-with-game-s-creative-director)
- El equipo de Mirage se inspiró en el parkour de Unity — [PCGamesN](https://www.pcgamesn.com/assassins-creed-mirage/parkour);
  *(opinión)* los juegos posteriores lo redujeron a un simple subir y bajar — [GFinity](https://www.gfinityesports.com/article/why-assassins-creed-parkour-peaked-with-unity-and-hasnt-been-the-same-since)
- Syndicate: el lanzacuerdas se pega a cualquier superficie de los edificios — [GameSpot (avance)](https://www.gamespot.com/articles/assassin-s-creed-syndicate-s-new-rope-launcher-add/1100-6427218/);
  el reseñista apenas usó el viaje rápido — [GameSpot (reseña)](https://gamespot.com/reviews/assassins-creed-syndicate-review/1900-6416291/);
  la novedad se acaba horas antes que el juego — [PC Gamer](https://www.pcgamer.com/assassins-creed-syndicate-review/);
  útil pero mecánicamente poco interesante — [Game Developer (blog)](https://www.gamedeveloper.com/business/-ac-syndicate-the-unfulfilled-potential-of-the-rope-launcher)

### Inferences
- Unity es la prueba de que el modo «por intención» funciona en un juego de sigilo: el jugador no apunta,
  expresa una intención y el sistema elige. Para Acero, una intención explícita («arriba» o «lejos») se
  puede leer de la cámara y del movimiento, como en el modo por intención actual.
- La crítica a Syndicate avisa de que «se pega a todo» quita interés. Coincide con la crítica a inFAMOUS
  (sección 6).

### Gaps
- No se encontró una charla ni un postmortem de Ubisoft sobre la asistencia del parkour.

## 11. Ghostrunner (One More Level): precisión pura

### Takeaway
Ghostrunner exige apuntar con exactitud al punto de gancho, y las guías lo señalan como causa de muertes.
Su modo de asistencia no toca el gancho: ralentiza el juego, acorta los tiempos de recarga y da una vida
extra.

### Cited Findings
- *(guía)* Muchas caídas por no tener el cursor exactamente sobre el punto de gancho; si fallas por poco,
  el gancho no responde — [Kakuchopurei (guía)](https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around)
- Modo de asistencia (2021): recargas más cortas, juego más lento («lento» o «más lento») y una vida
  extra — [Game Informer](https://gameinformer.com/2021/08/31/ghostrunner-gets-flashy-neon-pack-assist-options-and-roguelike-wave-mode) ·
  [Engadget](https://www.engadget.com/ghostrunner-assist-mode-dlc-183350979.html)
- En Ghostrunner 2 el modo de asistencia no llegó; el único modificador era una ayuda al apuntado (fecha
  de la reseña sin confirmar) — [Engadget](https://www.engadget.com/ghostrunner-2-is-brutally-punishing-but-it-feels-too-good-to-give-up-on-160456973.html)

### Inferences
- Ghostrunner es el polo opuesto a lo que pide el director. Su lección: la ralentización es la asistencia
  que más se valora en movimiento de precisión. Mistborn ya tiene el Foco (tiempo bala), que cumple ese
  papel.

### Gaps
- No se encontró documentación oficial sobre un indicador de alcance o una ayuda al apuntado del gancho.

## 12. Moverse dentro de juegos de sigilo frente a juegos de moverse

### Takeaway
Los juegos de sigilo (Dishonored, Batman, Sekiro, Assassin's Creed) usan destinos discretos y visibles
antes de usarlos, con un solo botón y ayuda automática al llegar (trepar o posarse). Los juegos de moverse
(Spider-Man, Just Cause, Titanfall, Ghostrunner) permiten anclas en casi cualquier sitio y premian la
técnica o el caos.

### Cited Findings
- Sekiro: solo puntos fijos con icono de estado — [Twinfinite (guía)](https://twinfinite.net/guides/sekiro-grappling-hook-how-use/)
- Batman: puntos con icono en el HUD y botón para buscar el más cercano — [Prima (guía)](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-movement)
- Dishonored: marcador visible mientras se mantiene, trepar automático anunciado por el icono — [Dishonored Wiki](https://breezewiki.discard.no/dishonored/wiki/Blink)
- Assassin's Creed Unity: intención arriba o abajo, el sistema elige la viga — [GameSpot](https://www.gamespot.com/articles/assassins-creed-unity-completely-rebuilds-the-seri/1100-6421616/)
- Spider-Man: balanceo sin marcador, ancla elegida por puntuación — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
- Just Cause: se engancha lo que apuntas; tirón automático — [Just Cause Wiki](https://justcause.fandom.com/wiki/Protec_Grappler_G3)

### Inferences
- Para «bastante asistido, porque es de sigilo», lo que respaldan los referentes es: **el sistema elige
  (como Spider-Man o AC Unity), pero enseña su elección antes de usarla (como Sekiro, Batman y
  Dishonored)**. Esa combinación no aparece entera en ningún juego; es la síntesis propuesta.
- «Siempre algo que hacer en el aire» (P02) lo cubren los juegos de moverse con encadenado: *point
  launch* y *web zip* (Spider-Man), *Grapnel Boost* y picado (Batman), doble salto en el tirón
  (Titanfall). Ninguno exige apuntar fino en el aire.

### Gaps
- No se encontraron declaraciones de desarrolladores que comparen la asistencia del movimiento en juegos
  de sigilo y en juegos de moverse; la comparación es inferencia sobre los datos anteriores.

## 13. Opciones de asistencia y accesibilidad

### Takeaway
La asistencia de movimiento rara vez es una opción de accesibilidad: Spider-Man 2 la trae al máximo y deja
bajarla como reto. Las opciones de accesibilidad son ralentizar el juego, ayudas de control y
dificultad personalizada. Pulsar o mantener se resuelve en el diseño del control, no en un menú.

### Cited Findings
- Spider-Man 2: asistencia del balanceo y de la dirección al máximo por defecto; bajarla es «lo
  contrario» de accesibilidad (Stevenson) — [GamingBolt](https://gamingbolt.com/marvels-spider-man-2-will-let-you-make-swinging-more-skill-based/amp) ·
  [Destructoid](https://www.destructoid.com/psa-theres-a-swing-steering-assistance-slider-in-spider-man-2/)
- Spider-Man 2: 41 opciones de accesibilidad catalogadas, entre ellas ajustar la velocidad y ayudas de
  control — [Family Gaming Database](https://www.familygamingdatabase.com/accessibility/Marvels+Spider-Man+2);
  lista oficial — [Insomniac](https://support.insomniac.games/hc/en-us/articles/46730041467027-What-Accessibility-options-does-Marvel-s-Spider-Man-2-feature) ·
  [PlayStation Blog](https://blog.playstation.com/?p=384830)
- Ghostrunner: modo de asistencia con juego más lento, recargas cortas y vida extra — [Game Informer](https://gameinformer.com/2021/08/31/ghostrunner-gets-flashy-neon-pack-assist-options-and-roguelike-wave-mode)
- Dishonored 2: más de 20 deslizadores de dificultad — [Bethesda](https://bethesda.net/en-US/news/dishonored-2-update-custom-difficulty-and-mission-select);
  Dishonored 1: 22 opciones de accesibilidad catalogadas, entre ellas ayudas de control — [Family Gaming Database](https://www.familygamingdatabase.com/accessibility/Dishonored)
- Pulsar o mantener en el diseño: Just Cause 4 (pulsar = gancho, mantener = atar) — [Magic Game World (guía)](https://www.magicgameworld.com/just-cause-4-pc-keyboard-controls/);
  Dishonored (mantener = apuntar, soltar = Blink) — [Dishonored Wiki](https://breezewiki.discard.no/dishonored/wiki/Blink);
  alas de Spider-Man 2, de combinación mantenida a botón que activa y desactiva — [Cheat Code Central (secundaria)](https://www.cheatcc.com/articles/how-insomniac-tuned-spider-man-s-swing-to-feel-so-fast/)

### Inferences
- Para Mistborn: asistencia de Acero al máximo por defecto, con un deslizador o selector de modo para
  bajarla (retícula = modo «reto», como el deslizador de Spider-Man 2). Accesibilidad aparte: el Foco
  como ralentización y la opción de mantener o alternar.

### Gaps
- No se pudieron leer las listas completas de opciones de Insomniac ni de Arkane.

## 14. Métricas con las que se ajusta el apuntado

### Takeaway
No se encontró ninguna cifra publicada por estudios sobre tasa de objetivo equivocado, tiempo en el aire o
encadenado. La práctica documentada es registrar los candidatos y sus puntuaciones en cada decisión.

### Cited Findings
- Insomniac pintaba la puntuación de cada candidato en la vista de depuración — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)
- *(blog de proveedor)* Un informe de «objetivo equivocado» solo se puede diagnosticar si se guardó la
  lista de candidatos y sus puntuaciones de ese fotograma; guardar esas capturas como pruebas de regresión — [Bugnet](https://bugnet.io/blog/bug-reporting-for-games-with-aim-assist)
- *(blog de proveedor)* Registrar distancia, ángulo, visibilidad y puntuación de cada candidato; tratar
  la fijación como una máquina de estados que se puede reproducir — [Bugnet](https://bugnet.io/blog/bug-reporting-for-games-with-auto-aim-and-lock-on)
- Puntuación por utilidad con pesos explícitos para ver cómo cada peso cambia el objetivo elegido — [Game Developer](https://gamedeveloper.com/design/how-to-create-a-fair-auto-aiming-system-in-a-robot-shooter-)
- *(blog de proveedor)* Más ayuda para objetivos lejanos o pequeños, menos para cercanos o grandes — [Bugnet](https://bugnet.io/blog/how-to-fix-aim-assist-over-or-under-correcting)
- *(foro)* Queja de jugadores: un gancho que «elige adónde quiere ir, no adónde apunto» — [Foros de Blizzard](https://us.forums.blizzard.com/en/overwatch/t/widow-hook-chooses-where-it-wants-to-go-not-where-i-aim/649224)

### Inferences
- Métricas candidatas para Acero, derivadas de lo anterior (no son cifras de ningún estudio):
  1. **Objetivos no deseados por minuto** (fija, < 1): empuje que el jugador corrige o cancela en menos
     de ~1 s, o que lo aleja de la mirada más de un umbral.
  2. **Cambios del ancla elegida por segundo** antes de usarla (parpadeo del marcador).
  3. **Tiempo en el aire por salto y saltos encadenados** sin tocar el suelo (P02).
  4. **Tiempo hasta el primer ancla válida** al pulsar en zonas con metal.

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
| Retícula | Se engancha lo que hay bajo la mira | Previsible; control total | Exige precisión; en el aire falla; muertes por «casi» | Titanfall 2 ([wiki](https://titanfall.fandom.com/wiki/Grapple)), Ghostrunner ([guía](https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around)), Just Cause ([guía](https://www.magicgameworld.com/just-cause-4-pc-keyboard-controls/)) |
| Fijación blanda | El juego marca el candidato más cercano a la mira y se usa al pulsar | Menos precisión necesaria | Poco fiable con objetivos móviles; sin confirmación | Gravity Rush 2 ([Kotaku](https://kotaku.com/gravity-rush-2-the-kotaku-review-1790999758), [AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque)) |
| Punto marcado (fijación blanda con icono de estado) | Puntos discretos con icono que dice si están disponibles | Claro antes de usar; muy pocos fallos | Solo puntos colocados a mano; depende de la cámara | Sekiro ([guía](https://twinfinite.net/guides/sekiro-grappling-hook-how-use/)), Batman ([guía](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-movement)), puntos de Spider-Man ([guía](https://screenrant.com/marvels-spider-man-web-slinging-basics-guide-upgrades/)) |
| Intención / selección automática | El jugador da una dirección o intención y el sistema puntúa candidatos | Fluido; sin apuntar; muy asistido | Sin marcador, el jugador no sabe qué eligió; necesita buena puntuación | Balanceo de Spider-Man ([diapositivas](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf)), AC Unity ([GameSpot](https://www.gamespot.com/articles/assassins-creed-unity-completely-rebuilds-the-seri/1100-6421616/)) |
| Ciclo manual | Se fija un objetivo y se cambia con stick, Tab o rueda | Corrige al instante; bueno con teclado y ratón | Lento en el aire; carga de botones | AoT2 ([guía PC](https://www.magicgameworld.com/attack-on-titan-2-pc-keyboard-controls/)) |
| Híbrido | Elección automática + marcador + corrección (ciclo o retícula) | Lo mejor de ambos; aguanta sigilo y aire | Más complejo de ajustar y de enseñar | Spider-Man (balanceo automático + puntos marcados), Dishonored (marcador + trepar automático, [wiki](https://breezewiki.discard.no/dishonored/wiki/Blink)), AoT2 (fijar + ciclo + anclaje automático, [guía](https://gamertweak.com/how-to-kill-a-titan-in-attack-of-the-titan-2-final-battle)) |

### Inferences
- Propuesta para el informe (inferencia): **híbrido por defecto** = modo por intención actual + marcador
  visible del ancla elegida con estados tipo Sekiro (disponible / lejos / no te lleva adonde miras) +
  rueda del ratón o Tab para ciclar (AoT2) + retícula con el Foco para precisión (Dishonored). Retícula
  pura como opción de «reto» (deslizador de Spider-Man 2).
- Los modos «intención» e «híbrido» son los únicos que permiten elegir un metal **detrás** del jugador
  (empujar para ir hacia delante), que es lo que necesita Acero y ningún gancho de referencia hace.

### Gaps
- No hay datos públicos que comparen modos con métricas; las ventajas y desventajas salen de reseñas y
  guías.

## 16. Cambios propuestos a R01–R13 de la biblia

### Takeaway
R01, R05, R06 y R10 se confirman y se precisan; R03, R04 y R08 se amplían con datos nuevos; R02 se
amplía con controles. Se proponen dos referencias nuevas para el hueco R14–R16.

### Cited Findings
- **R01 (Spider-Man)**: añadir el algoritmo (punto ideal desde la entrada, pendiente y cuerda ideales,
  puntuación por ángulo, ancla que sube sobre el borde), los puntos marcados con botón propio y el
  deslizador de asistencia al máximo por defecto en Spider-Man 2 — [Diapositivas GDC 2019 (PDF)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf) ·
  [GamingBolt](https://gamingbolt.com/marvels-spider-man-2-will-let-you-make-swinging-more-skill-based/amp)
- **R02 (Just Cause)**: añadir tirón automático sin recoger cable y pulsar/mantener en el mismo botón — [Just Cause Wiki](https://justcause.fandom.com/wiki/Protec_Grappler_G3) ·
  [Magic Game World (guía)](https://www.magicgameworld.com/just-cause-4-pc-keyboard-controls/)
- **R03 (Batman)**: añadir icono de punto de gancho, búsqueda del punto más cercano y *Grapnel Boost* — [Prima (guía)](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-movement)
- **R04 (Gravity Rush)**: añadir la crítica de apuntado de la secuela — [AV Club](https://www.avclub.com/gravity-rush-2-is-enthralling-beautiful-and-freque)
- **R05 (Dishonored)**: añadir icono de flecha que anuncia el trepar automático y alcance achatado — [Dishonored Wiki](https://breezewiki.discard.no/dishonored/wiki/Blink)
- **R06 (AoT)**: añadir ciclo de objetivo y de parte con Tab y rueda en PC — [Magic Game World (guía)](https://www.magicgameworld.com/attack-on-titan-2-pc-keyboard-controls/)
- **R08 (Titanfall 2)**: ya no es «solo reseñas/foros»; añadir ruptura por línea de visión — [Titanfall Wiki](https://titanfall.fandom.com/wiki/Grapple)
- **R10 (Sekiro)**: confirmado; añadir que el icono depende del encuadre de la cámara — [Twinfinite (guía)](https://twinfinite.net/guides/sekiro-grappling-hook-how-use/)
- Nuevas candidatas: **AC Unity, parkour arriba/abajo** (intención en un juego de sigilo) — [GameSpot](https://www.gamespot.com/articles/assassins-creed-unity-completely-rebuilds-the-seri/1100-6421616/);
  **Ghostrunner** (contraejemplo de precisión pura) — [Kakuchopurei (guía)](https://kakuchopurei.com/2020/10/ghostrunner-guide-how-to-be-the-best-cyberpunk-ninja-around)

### Inferences
- R14–R16 están reservadas en la biblia para Mirror's Edge, Dying Light, Ghostrunner, Zelda TOTK,
  inFAMOUS Second Son y Star Wars Jedi; AC Unity no está en esa lista, así que necesitaría un código
  propio.

### Gaps
- R07, R09, R11, R12 y R13 no se investigaron en esta tanda (fuera del alcance del apuntado).
