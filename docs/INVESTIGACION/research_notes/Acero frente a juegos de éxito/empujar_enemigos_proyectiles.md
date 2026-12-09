# Acero en combate: empujar/tirar de enemigos y proyectiles pequeños con daño por zona

Nota de método (2026-12-08): en esta sesión no se pudo leer ninguna página completa. WebFetch falló al resolver
gamedeveloper.com, starwarsjedifallenorder.fandom.com, game8.co, kotaku.com y pcgamer.com: esos dominios no están
permitidos en la red de la sesión. Todo lo de abajo sale de los extractos que devolvió el buscador, con la URL
que el buscador asoció a cada dato. Si un extracto no dejaba claro de qué página venía, se dice. Etiquetas:
(desarrollador) = entrevista o charla oficial; (reseña); (guía); (wiki) = editable por fans; (foro) = un solo hilo,
**sin consenso** salvo que se diga lo contrario. Se amplía R07 (Control), R09 (Psi-Ops) y S-AC-07 de la biblia;
no se repite lo que ya está en `03_REFERENCIAS.md` ni en `04_ACERO_HIERRO.md`.

## 1. Star Wars Jedi: Fallen Order y Survivor (Empujar/Tirar/Golpe por tipo de enemigo, cornisas, tirar hacia el sable, desarmar)

### Takeaway
En los Jedi, el resultado de Empujar depende de una **clase de resistencia** por tipo de enemigo, no de una masa
física continua. Al soldado normal se le tumba o se le tira por un borde. El pesado o el de élite (Rocket Trooper,
Purge Trooper de bastón eléctrico) resiste, y solo una mejora concreta le afecta (Unrelenting Pull, Howling Push).
Tirar sirve para traer al enemigo al alcance del sable. No se encontró ninguna fuente que documente un desarme con
Tirar.

### Cited Findings
- **Base técnica:** Respawn usó «animación física». Unos motores en las articulaciones del ragdoll llevan el cuerpo
  hacia la pose animada, de modo que el empujón produce choques creíbles contra cajas y paredes. La charla
  (GDC Summer 2020, Bartlomiej Waszak) trata la muerte de los soldados de asalto y usa Unreal Engine 4 + PhysX —
  [GDC Vault (desarrollador)](https://www.gdcvault.com/play/1026848/Physical-Animation-in-Star-Wars);
  [Game Developer (desarrollador, resumen)](https://www.gamedeveloper.com/programming/leveraging-physical-animation-to-sell-force-powers-in-i-jedi-fallen-order-i-);
  [80.lv](https://origin.80.lv/articles/gdc-2020-talk-on-physical-animation-in-star-wars-jedi-fallen-order/)
- **Cornisas:** empujar a cualquier enemigo que esté cerca de un borde lo saca del combate. La guía añade que, con
  esta táctica, los Purge Troopers dejan de preocupar —
  [TechRadar (guía)](https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master).
  Un foro dice lo mismo: Empujar puede matar a un Purge Trooper tirándolo por un borde, pero no sirve para matar
  jefes — [Steam (foro)](https://steamcommunity.com/app/1172380/discussions/0/1657817111845971378)
- **Enemigos que resisten (Fallen Order):**
  - Los Rocket Troopers «por su complexión robusta resisten también los poderes de la Fuerza».
  - Los Heavy Stormtroopers llevan un escudo de energía frontal que bloquea los disparos desviados.
  - El Purge Trooper de bastón eléctrico (*electrostaff*) resiste la Fuerza y contraataca bien.
  - El de porra eléctrica (*electrobaton*) resiste menos, así que se le puede empujar contra peligros.
  - El de martillo eléctrico (*electrohammer*) también resiste.
  Fuente de la lista: [Android Central (guía)](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order)
- Un jugador informa de que Empujar nunca funciona contra los Tomb Guardians (un caso, sin confirmar) —
  [EA Forums (foro)](https://forums.ea.com/discussions/-/-/10508535)
- **Coste (Fallen Order):** la barra de Fuerza se gasta al usar poderes y se recupera atacando a los enemigos —
  [Manual de texto de EA (oficial)](https://ea.com/able/resources/star-wars/jedi-fallen-order/ps4/text-manual).
  Según una guía, se pierde un trozo de barra si te interrumpen o si fallas el poder. La guía exacta no se pudo
  confirmar; lo más probable es
  [Twinfinite (guía)](https://twinfinite.net/guides/jedi-fallen-order-how-to-recharge-force/)
- **Tirar en Survivor:** atrae al enemigo hacia ti y lo deja vulnerable al sable —
  [WePC (guía)](https://www.wepc.com/gaming/how-to-use-force-push-and-pull-in-jedi-survivor/);
  [VideoGamer (guía)](https://www.videogamer.com/guides/star-wars-jedi-survivor-force-powers)
- **Mejoras para los pesados en Survivor:**
  - **Twin Pull:** sujetas a un enemigo y atraes a un segundo.
  - **Unrelenting Pull:** se activa manteniendo Tirar y afecta «a los enemigos más grandes y resistentes a la
    Fuerza». Cuesta 3 SP y exige antes Wrenching Pull (1 SP) y Twin Pull (2 SP).
  - Tirar de una criatura grande la aturde y la deja abierta varios segundos.
  Extractos de guías; la página exacta no se pudo confirmar:
  [PCGamesN (guía)](https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers);
  [Game8 (guía)](https://game8.co/games/Star-Wars-Jedi-Survivor/archives/412927)
- **Empujar en Survivor:**
  - El Empujar básico hace trastabillar o tira por precipicios.
  - **Radial Push** (1 SP) hace trastabillar a varios enemigos en un área amplia.
  - **Howling Push** (2 SP): las fuentes no coinciden. Una dice que tumba a los enemigos grandes; Game8 dice que
    solo les hace trastabillar.
  [Game8 (guía)](https://game8.co/games/Star-Wars-Jedi-Survivor/archives/411784);
  [mp1st (lista de habilidades)](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed)
- **Redirected Strength:** el enemigo atraído dispara su bláster contra sus aliados. Es lo más parecido a un
  desarme que se encontró —
  [mp1st (lista de habilidades)](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed)
- **Parry Push:** pulsar Empujar justo antes del ataque enemigo lo manda volando —
  [TheGamer (guía)](https://www.thegamer.com/star-wars-jedi-survivor-skills-best/)
- En Survivor, un hilo dice que a los Purge Troopers se les puede tirar sin problema, pero que el truco mental solo
  les afecta tras una habilidad del árbol de Confusión —
  [EA Forums (foro)](https://forums.ea.com/discussions/star-wars-jedi-survivor-en/purge-trooper-question/10681542)
- **Reseñas, a favor:**
  - Combinar los poderes de la Fuerza es «una de las grandes alegrías» del combate —
    [GamesRadar (reseña)](https://gamesradar.com/star-wars-jedi-fallen-order-review)
  - Empujar también abre caminos (escombros, piedras hacia cornisas) —
    [PCGamesN (reseña)](https://www.pcgamesn.com/star-wars-jedi-fallen-order/review)
- **Reseñas, en contra:**
  - «La Fuerza a menudo se siente contenida, casi tímida» —
    [G2A (reseña)](https://www.g2a.com/news/reviews/star-wars-jedi-fallen-order-a-review-sort-of/)
  - El combate es una molestia al principio, hasta que llegan más poderes —
    [GameSpot (vídeo-reseña)](https://gamespot.com/videos/star-wars-jedi-fallen-order-video-review/2300-6451587/)
  - Menos variedad de poderes que Jedi Outcast —
    [bit-tech (reseña)](https://bit-tech.net/reviews/gaming/pc/star-wars-jedi-fallen-order-review/1/)

### Inferences
- El modelo Jedi que encaja con la decisión del director («más pesado que tú = no pasa nada») tiene **tres
  resultados**:
  1. Ligero: cae o vuela.
  2. Igual: trastabilla.
  3. Pesado: nada.
  Encima va un **multiplicador de entorno**: cerca de un borde o de un peligro, incluso un empujón pequeño
  decide el combate.
- La mejora que vence la resistencia (Unrelenting Pull) es el patrón de «desbloqueable» que el director pide anotar.
  En Mistborn sería, por ejemplo, empujar el **casco o la porra** de un guardia pesado aunque no puedas con su
  cuerpo. Encaja con la decisión de que «depende de qué parte empujas».
- La crítica «Fuerza tímida» avisa: si al pesado no le pasa nada, el jugador necesita otra cosa útil que hacer con
  él (su equipo, el entorno). Si no la tiene, el poder se siente roto.

### Gaps
- No hay números de fuerza, distancia ni coste por poder (barras de Fuerza). La charla de GDC no se pudo leer;
  gamedeveloper.com está bloqueado.
- No se confirmó si Tirar desarma en Fallen Order o en Survivor. Ninguna fuente lo menciona.
- No se encontró cómo comunica el juego el «no le afecta» (animación, sonido, icono). Hace falta mirar vídeo.

## 2. Star Wars: The Force Unleashed 1/2 (empujar y agarrar según el peso del enemigo)

### Takeaway
The Force Unleashed vendió el peso con Euphoria (NaturalMotion) y DMM (Pixelux): los soldados agarrados se
retuercen, se agarran a objetos y entre ellos. Al enemigo «demasiado pesado» se le da una **razón dentro del mundo**:
el Purge Trooper tiene cuerpo pesado y botas magnetizadas, así que la telequinesis no le hace nada, pero sí el rayo.

### Cited Findings
- **Purge Trooper (TFU 2008):** variante de Dark Trooper. Su cuerpo pesado y sus botas magnetizadas hacen ineficaz
  la telequinesis. Al ser droide, es vulnerable al Rayo de la Fuerza —
  [The Force Unleashed Wiki (wiki)](https://theforceunleashed.fandom.com/wiki/Purge_trooper)
- **Antes del lanzamiento (puede no coincidir con el juego final):** Euphoria «modelará cuánto pesa el soldado y,
  como en la vida real, no puedes sostener a un tipo pesado para siempre» —
  [GamesRadar (avance)](https://www.gamesradar.com/the-force-unleashed-updated-impressions/3)
- Incluso con toda la Fuerza, los objetos pesados no son fáciles de mover y hay sensación de inercia —
  [PC Invasion (reseña)](https://www.pcinvasion.com/?p=11615)
- **Soldados agarrados:** se retuercen, se protegen la cabeza o se agarran a objetos al ser lanzados. La destrucción
  usa DMM (Pixelux) —
  [PlayStation Blog (oficial)](https://blog.playstation.com/2008/09/09/star-wars-the-force-unleashed-on-playstation-platforms-next-week/)
- **Agarrarse unos a otros:** en una demo técnica, los soldados se agarraban entre ellos para no caer —
  [Tom's Hardware](https://www.tomshardware.com/uk/picturestory/361-star-wars-the-force-unleashed.html).
  En GDC 2007, LucasArts planteó: «¿cuántos soldados podemos hacer que se agarren unos a otros sobre un foso?» —
  [Slashdot, crónica de GDC 2007](https://slashdot.org/story/07/03/08/187225/gdc-lucasarts-and-the-force-unleashed)
- **IA rebajada a propósito:** los soldados manejaban tan bien los peligros que el equipo tuvo que «atontar» su IA
  para que el juego fuera jugable —
  [CGW (artículo técnico, 2008)](https://www.cgw.com/Publications/CGW/2008/Volume-31-Issue-9-Sept-2008-/Force-To-Be-Reckoned-With.aspx)
- **TFU2:** las mejoras de Agarre suben cuántos objetivos sostienes a la vez (Rango II = dos objetos o enemigos) —
  [Prima (guía oficial TFU2)](https://primagames.com/eguides/star-wars-the-force-unleashed-2-eguide/essentials/a-fresh-start/force-powers);
  [Gamepressure (guía)](https://www.gamepressure.com/starwarstheforceunleashedii/powers/zc272a)

### Inferences
- «Botas magnetizadas» es el equivalente exacto, en otra saga, de un guardia **anclado** en Mistborn: dentro de la
  física de la biblia (S-AC-01), si el guardia está anclado o pesa más, te mueves tú. La frase «no puedo con él»
  puede ir acompañada de una lectura visual: el guardia planta los pies y tu personaje recula. Esto ya lo prevé
  S-AC-01.
- La IA de TFU tuvo que «atontarse»: unos enemigos que se agarran demasiado bien anulan el poder. Si los guardias
  de Mistborn reaccionan al empujón (agarrarse a una barandilla), debe pasar **pocas veces** y ser legible.
- El cuerpo que se protege la cabeza o se agarra al ser lanzado es el «tacto» que pide S-AC-08. TFU lo hacía con
  Euphoria; en Godot se haría con un ragdoll con motores (ver la sección 1).

### Gaps
- No se encontraron números de masa ni una lista oficial de qué enemigos de TFU resisten el Agarre o el Empujar.
- Las afirmaciones sobre Euphoria son de antes del lanzamiento. No se verificó cómo quedó en el juego final.

## 3. Control (Lanzar, Dominar, escudos enemigos; entrevistas de Remedy)

### Takeaway
Control mide la «pesadez» por **vida**, no por masa. Lanzar arroja objetos desde el principio, pero solo levanta
**enemigos debilitados** tras dos mejoras: una para los básicos y otra para los grandes. Dominar también exige vida
baja. Algunos enemigos se escudan con escombros, y Lanzar sirve para romper ese escudo. El director del juego
cuenta que el prototipo «encajó» cuando apareció Lanzar.

### Cited Findings
- **Lanzar:** recoge objetos del entorno y los arroja; con el tiempo, también enemigos —
  [Game Informer](https://gameinformer.com/2019/03/08/a-look-at-every-supernatural-ability-in-remedys-control)
- **Launch Enemies I:** lanza enemigos básicos cuando tienen poca vida. Exige Launch Explosives y cuesta 2 puntos.
  **Launch Enemies II:** lanza enemigos grandes con poca vida, exige el nivel I y cuesta 2 puntos —
  [Control Wiki (wiki)](https://control.fandom.com/wiki/Launch);
  [PC Gamer (guía)](https://pcgamer.com/control-abilities-mods-skill-tree-levitate)
- **Dominar (Seize):** convierte a un Hiss con poca vida en aliado temporal, que muere al acabar el efecto. Una
  mejora opcional permite dominar a Hiss grandes con poca vida —
  [PC Gamer (guía)](https://pcgamer.com/control-abilities-mods-skill-tree-levitate)
- **Escudos:** algunos enemigos se escudan con material cercano y devuelven objetos —
  [Control Wiki, Enemigos (wiki)](https://control.fandom.com/wiki/Enemies).
  En el combate contra Salvador, una guía aconseja lanzar objetos seguidos hasta quitarle el escudo y luego
  disparar — [guía de jefes (copia de un artículo de TheGamer; fiabilidad baja)](https://currentcover.pages.dev/posts/ranking-every-boss-fight-in-control-how-to-beat-them-1871305)
- **Desarrollador (Mikael Kasurinen):**
  - Lanzar fue el momento en que el prototipo se sintió bien —
    [GamesRadar (desarrollador)](https://www.gamesradar.com/we-created-something-exceptional-remedy-reflects-on-control-our-2019-game-of-the-year)
  - Llevaron la destrucción dinámica y la física tan lejos como pudieron —
    [GameSpot (desarrollador)](https://www.gamespot.com/articles/remedys-sam-lake-opens-up-about-having-the-freedom/1100-6459988/)
  - Buscaban un combate físico y volátil, apoyado en la física y en la destrucción —
    [Red Bull (desarrollador)](https://www.redbull.com/au-en/control-interview)
  - Querían situaciones en las que el jugador elige cómo luchar, no combates lineales —
    [Game Informer (desarrollador)](https://www.gameinformer.com/index.php/2019/03/11/how-controls-gameplay-differs-from-past-remedy-games)

### Inferences
- Control enseña un **segundo eje** además de la masa: «el pesado se puede mover cuando está debilitado». En
  Mistborn podría ser: el guardia pesado no se mueve, pero si está **aturdido** (por una moneda en el casco, o tras
  un golpe de Peltre) sí cae. No contradice la decisión del director («más pesado = nada»), siempre que el estado
  aturdido se vea con claridad. Es una propuesta y la decide el director.
- Romper un escudo con impactos repetidos equivale a **empujar el escudo de metal** en Mistborn: el escudo sale
  volando y el guardia queda abierto. Esto completa el pendiente de S-AC-07 («abrir guardia de un escudo»).

### Gaps
- No se encontraron números de daño de Lanzar por tamaño de objeto ni la regla exacta de «poca vida» (porcentaje).
- No hay entrevista que hable de cómo equilibraron Lanzar frente a las armas. Solo hay la cita de que «encajó».

## 4. Half-Life 2, Psi-Ops, Prey (2017), BioShock, inFAMOUS Second Son

### Takeaway
Los juegos de telequinesis limitan el poder con **topes duros**: Half-Life 2 solo deja coger objetos de hasta
250 kg; en Psi-Ops los enemigos más fuertes resisten. También lo hacen con **alcance y daño fijos**: el Kinetic
Blast de Prey es un área de unos 5 m. Varios juegos premian **devolver los proyectiles** del enemigo (granadas en
BioShock). inFAMOUS Second Son es el ejemplo más claro de **zona de impacto = moral**: un punto débil concreto
reduce al enemigo y otro lo ejecuta.

### Cited Findings
- **Half-Life 2:**
  - El parámetro `physcannon_maxmass` vale 250 por defecto: es la masa máxima que puede coger la pistola de
    gravedad — [Valve Developer Community (wiki técnica)](https://developer.valvesoftware.com/wiki/Weapon_physcannon)
  - La pistola coge hasta 250 kg; el jugador con +USE coge hasta 35 kg —
    [Valve Developer Community, Mass (wiki técnica)](https://developer.valvesoftware.com/wiki/Mass)
  - El daño del objeto lanzado escala con su masa, así que las cajas ligeras son malos proyectiles; un golpe da la
    vuelta a una hormiga león y deja expuesta su parte débil —
    [blog de fans (fiabilidad baja)](https://gamertagmythras.com/blog/half-life-2/half-life-2-gravity-gun-guide)
- **Psi-Ops:**
  - La telequinesis coge cajas, barriles y personas; es el poder más versátil —
    [GameSpot (reseña)](https://www.gamespot.com/reviews/psi-ops-the-mindgate-conspiracy-review/1900-6100653/)
  - Los enemigos más fuertes resisten la telequinesis, y un jefe (Edgar Barrett) es su contrapoder. El extracto no
    deja claro si esto viene de la reseña de GameSpot o de
    [Wikipedia](https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy)
- **Prey (2017), Kinetic Blast (las cifras no coinciden entre fuentes):**
  - Guía oficial: «hasta 70 de daño y empuja todo lo que esté a 5 m del punto objetivo» —
    [Bethesda (oficial)](https://bethesda.net/en-AU/news/prey-powers-guide-and-video)
  - Wiki: 50/75/100 de daño con 5/6/7 m según el nivel —
    [Prey Wiki (wiki)](https://prey.fandom.com/wiki/Kinetic_Blast)
  - PCGamesN: 50 de daño y 5 m —
    [PCGamesN (guía)](https://www.pcgamesn.com/prey/prey-powers-weapons-aliens)
  - Sirve para acercar objetos, alejar peligros del entorno o simplemente dañar —
    [Game Informer](https://gameinformer.com/b/features/archive/2016/12/16/the-powers-in-prey-are-out-of-this-world)
  - PC Gamer lo describe como una explosión de área que hace bastante daño y aparta objetos, pero la reseña critica
    un combate flojo y enemigos molestos — [PC Gamer (reseña)](https://www.pcgamer.com/prey-review/)
- **BioShock, Telequinesis:**
  - Se usa como la pistola de gravedad de Half-Life 2 y además atrapa granadas en el aire para devolverlas —
    [Giant Bomb](https://giantbomb.com/plasmid/3055-24/);
    [BioShock Wiki (wiki)](https://bioshock.fandom.com/wiki/Telekinesis);
    [GamesRadar (guía)](https://www.gamesradar.com/bioshock-plasmid-guide)
  - En BioShock 2, contra el Rumbler: agarrar sus cohetes y devolvérselos —
    [GameRevolution (trucos)](https://www.gamerevolution.com/?p=45323)
- **inFAMOUS Second Son:**
  - Un Disparo de Humo bien apuntado reduce al instante a algunos enemigos y da Karma Bueno. Puntos débiles
    **azules = reducir** (Bueno) y **rojos = ejecutar** (Malo) —
    [GameRevolution (guía de poderes)](https://www.gamerevolution.com/?p=65656)
  - Con Neón (Laser Focus), disparar a las piernas reduce al enemigo y da Karma Bueno —
    [GamerGuides (guía de trofeos)](https://gamerguides.com/infamous-second-son/guide/extras/trophies/trophy-guide-part-2)
  - Con el enemigo congelado en estasis: punto débil = Bueno, cabeza = Malo —
    [GameSkinny (guía)](https://www.gameskinny.com/tips/infamous-second-son-good-karma-or-evil-karma/)

### Inferences
- El tope de 250 kg de Half-Life 2 es un **umbral duro y explícito**. Es el mismo tipo de regla que «más pesado que
  tú = nada», pero relativo al protagonista. Un umbral claro se aprende antes que una curva continua.
- Devolver proyectiles (BioShock) encaja de forma natural con Acero: **empujar flechas, virotes o monedas
  enemigas**. Es combate defensivo sin solaparse con Hierro.
- inFAMOUS demuestra que la **zona de impacto puede codificar la elección letal o no letal**. Para Mistborn, con
  la moneda: cabeza = muerte (cadáver = alarma), piernas = derribo o inmovilizar, brazo o mano = desarme. Así el
  sigilo decide cuándo matar, como pide el director.

### Gaps
- No hay valores oficiales de daño de Half-Life 2 por masa o velocidad (la página `Physics impact force` no daba
  cifras útiles).
- Las cifras de Prey se contradicen; no se verificó qué versión es la actual.
- inFAMOUS Second Son: no se encontró nada sobre empujar enemigos con poderes ni sobre reglas de peso.

## 5. Proyectiles pequeños con daño por zona en juegos de sigilo y acción

### Takeaway
El patrón dominante en sigilo es: **cabeza = derribo instantáneo** (letal o no según el arma), **cuerpo = efecto
retardado o daño parcial**, y **los cascos anulan o reducen el tiro a la cabeza**. El casco a veces salta y hace
falta un segundo tiro, y en MGSV el ejército se adapta: más cascos si abusas de los tiros a la cabeza. El objeto
lanzado se clasifica por **tipo** (afilado = letal, romo = deja inconsciente; la moneda solo distrae). Un cuerpo
encontrado, muerto o inconsciente, sube la alerta.

### Cited Findings
- **Dishonored 2:**
  - Un tiro a la cabeza con ballesta probablemente mata al instante; el herido queda aturdido un momento —
    [Prima (guía oficial)](https://primagames.com/eguides/dishonored-2-eguide/weapons-gadgets-and-bonecharms)
  - Los Veteranos con casco necesitan un primer tiro que se lo quite y un segundo que remate —
    [Prima (guía oficial)](https://primagames.com/eguides/dishonored-2-eguide/enemies-of-the-crown)
  - Las máscaras de los Supervisores desvían el virote si les disparas de frente a la cabeza. Los dardos
    somníferos nunca matan, por muchos que se disparen, y no funcionan con los perros de caza (Gravehounds) —
    [Dishonored Wiki, Crossbow (wiki)](https://dishonored.fandom.com/wiki/Crossbow)
  - El sueño instantáneo con dardo viene de la mejora «Combat Sleep Dart» —
    [Steam D2 (foro)](https://steamcommunity.com/app/403640/discussions/0/152391246766599943)
  - En Dishonored 1, un dardo somnífero en la cabeza tenía una probabilidad de matar —
    [Steam D1 (foro)](https://steamcommunity.com/app/205100/discussions/0/133262738418551375)
- **Metal Gear Solid V:**
  - Un dardo tranquilizante en una cabeza sin protección garantiza el derribo inmediato —
    [Gamepressure (guía)](https://www.gamepressure.com/mgs5thephantompain/ways-to-silently-eliminate-the-enemies/z37b19)
  - **Ground Zeroes, según un solo usuario:** en el cuerpo tarda unos 30 s; con 2 dardos, unos 10 s; con 3, unos
    2 s; con 4, inmediato. Un segundo dardo en la cabeza de un dormido reinicia el temporizador —
    [Steam GZ (foro, un usuario)](https://steamcommunity.com/app/311340/discussions/0/610573009256893832).
    Otro hilo de Phantom Pain solo dice que en el cuerpo hacen falta varios dardos; no hay consenso numérico —
    [Steam TPP (foro)](https://steamcommunity.com/app/287700/discussions/0/366298942108603900)
  - Con casco, solo la cara admite el dardo, que no perfora y rebota —
    [Steam TPP (foro)](https://steamcommunity.com/app/287700/discussions/0/2595630410174549993)
  - **Respuesta del enemigo:** si abusas de los tiros a la cabeza, los soldados se equipan con cascos: algunos en
    niveles bajos y casi todos en niveles altos —
    [SegmentNext (guía)](https://segmentnext.com/mgsv-phantom-pain-enemies-response-system-defense-vehicles-guide/)
- **Batman Arkham:**
  - En Arkham City, un batarang lanzado desde bastante distancia puede tirar a un enemigo por un borde. No funciona
    con enemigos con armadura —
    [StrategyWiki (wiki)](https://StrategyWiki.org/wiki/Batman:_Arkham_City/Gadgets_and_Batsuit)
  - La Batgarra tira a los matones de las cornisas — [Arkham Wiki (wiki)](https://arkhamcity.fandom.com/wiki/Batclaw)
  - La Carga Eléctrica Remota da una descarga no letal y es especialmente eficaz contra los blindados —
    [Prima (guía oficial Knight)](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-combat)
  - Crítica: el «no letal» de la saga es discutible (cajas eléctricas, lámparas) —
    [GamesRadar](https://gamesradar.com/how-non-lethal-batman-really-doctor-weighs-arkham-knight)
- **Hitman:**
  - Los objetos afilados (tijeras, espadas, hachas, destornilladores) matan al lanzarlos. Los romos (periódicos,
    latas, llaves inglesas) dejan inconsciente —
    [Attack of the Fanboy (guía Hitman 2)](https://attackofthefanboy.com/guides/hitman-2-how-to-throw-weapons/)
  - La moneda no se puede fijar sobre un objetivo: es un señuelo. Matar con una moneda es un fallo del fijado:
    fijas un objeto letal y cambias rápido a la moneda —
    [Hitman Forum (foro)](https://www.hitmanforum.com/t/custom-contracts-new-elimination-methods/12898);
    titular: [Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113)
  - Un cuerpo descubierto afecta a la puntuación, a la alerta y a la tensión. Un NPC inconsciente despierta a
    menudo por sí solo o al ser descubierto — [Hitman Wiki, NPC (wiki)](https://hitman.fandom.com/wiki/NPC).
    Un foro de Hitman 2 lo contradice: no despiertan solos, pero si los encuentran los despiertan y además cuenta
    como «cuerpo encontrado» — [Steam H2 (foro)](https://steamcommunity.com/app/863550/discussions/0/1640919737477498910)
  - En Hitman 3 caben como máximo dos cuerpos por armario —
    [Gamepressure (guía)](https://www.gamepressure.com/hitman-iii/bodies-how-to-get-rid-of-them/zee225)
- **Assassin's Creed:**
  - AC1: un solo cuchillo arrojadizo certero mataba a cualquiera salvo a los templarios principales —
    [Access the Animus (wiki)](https://assassinscreedwiki.accesstheanimus.com/wiki/Throwing_Knife)
  - Mirage: el cuchillo en la cabeza a corta distancia suele matar al instante; en el cuerpo hace mucho menos. La
    mejora de alcance permite matar de un tiro a la cabeza desde más lejos —
    [GameRiv (guía)](https://gameriv.com/assassins-creed-mirage-throwing-knife-guide/)
  - Shadows: el kunai puede matar de un golpe si se apunta con precisión. Si no se ve la cabeza, sale un tiro al
    cuerpo y no hay muerte garantizada —
    [Steam AC Shadows (foro)](https://steamcommunity.com/app/3159330/discussions/1/800059664762977372)
- **Assassin's Creed IV: Black Flag** (combate de referencia del director):
  - La cerbatana es silenciosa. Los dardos somníferos duermen al enemigo un rato; los de furia hacen que ataque a
    cualquiera; el dardo de cuerda arrastra o cuelga enemigos —
    [Prima (guía oficial)](https://primagames.com/eguides/assassins-creed-iv-black-flag-eguide/reference-analysis/tools)
  - Las mejoras Sleep Dart I y II alargan el sueño 20 y 40 s. Los dardos se fabrican con huesos de caza —
    [GamerGuides (guía)](https://www.gamerguides.com/assassins-creed-iv-black-flag/guide/miscellaneous-side-activities/crafting-and-upgrades/crafting-equipment-upgrades)
- **Ghost of Tsushima, kunai:**
  - La primera mejora (Hidden Blade) añade un kunai más por lanzamiento. La segunda (Serrated Blades) dobla el daño.
  - Su función principal es **hacer trastabillar** para abrir al enemigo; con probabilidad de matar a los débiles.
  - El Amuleto de Ventaja da +20 % de daño a las armas fantasma.
  [Fextralife (wiki)](https://ghostoftsushima.wiki.fextralife.com/Kunai);
  [Fextralife, Serrated Blades (wiki)](https://ghostoftsushima.wiki.fextralife.com/Serrated+Blades);
  [HyperX (guía)](https://blog.hyperx.com/article/10567/all-ghost-weapons-and-upgrades-in-ghost-of-tsushima)
- **Sniper Elite 4:** el tiro a la cabeza es el que más puntúa y siempre derriba al instante. Un arma sin potencia
  para perforar el casco aturde y lo hace saltar — [TV Tropes (wiki)](https://tvtropes.org/pmwiki/pmwiki.php/Videogame/SniperElite4)
- **Multiplicadores típicos por zona (shooters, como referencia numérica):**
  - CS:GO: cabeza ×4, estómago ×1,25, pecho y brazos ×1, piernas ×0,75; la armadura cambia el resultado —
    [GamersDecide (guía)](https://gamersdecide.com/articles/csgo-weapons-damage-chart)
  - Call of Duty: cabeza o casco ×1,5 en muchas armas, el torso por debajo y los miembros menos aún (varía por arma
    y por juego) — [Call of Duty Wiki (wiki)](https://callofduty.fandom.com/wiki/Damage_Multiplier)

### Inferences
- **Propuesta inicial para la moneda de Mistborn.** Sintetiza los referentes; ningún juego la usa así, y el director
  decide.
  - **Cabeza sin casco = muerte** (como AC, Dishonored, Sniper Elite).
  - **Cabeza con casco de metal = el casco salta y el guardia queda aturdido**, sin muerte (Dishonored Veteranos,
    Sniper Elite). Una segunda moneda sí mata.
  - **Torso = daño y trastabillar** (Ghost of Tsushima). Se necesitan varias monedas: el ×1 de CS y el «mucho menos
    daño» de Mirage.
  - **Piernas = cae al suelo** (inFAMOUS). **Mano o brazo armado = suelta el arma** (cierra el desarme pendiente de
    S-AC-07).
- **Coherencia con Acero.** El casco de metal es a la vez armadura contra la moneda y **objetivo de Empujar**. Las
  dos mecánicas se refuerzan sin solaparse: si empujas el casco antes, la moneda queda libre para la cabeza.
- **Respuesta del enemigo al estilo MGSV.** Si el jugador mata mucho con monedas a la cabeza, aparecen más guardias
  con casco. Es un contrapeso diegético, coherente con el sigilo.
- **Tipos de lanzamiento.** Hitman separa «objeto que distrae» de «objeto que hiere» por tipo. En Mistborn la misma
  moneda hace las dos cosas según el gesto: **lanzar suave** (distraer y hacer ruido) frente a **Shift + clic
  izquierdo** (disparo con Acero). Hay que comprobar que la distracción no choca con otro control (ver
  `05_CONTROLES.md`).
- **Cuerpos y alarma.** Los referentes coinciden en que un cuerpo encontrado sube la alerta. La regla del director
  (un cadáver encontrado da la alarma) es estándar. Falta decidir si un **inconsciente** encontrado también la da
  (Hitman dice que sí).
- **Lámparas.** Ningún referente consultado documenta una regla de daño para romper luces con proyectiles. Ver Gaps.

### Gaps
- No se encontraron multiplicadores numéricos oficiales para Dishonored, MGSV, Assassin's Creed ni Sniper Elite.
  Solo hay reglas cualitativas («cabeza = instantáneo»).
- Los tiempos de los tranquilizantes de MGSV vienen de un único usuario de foro; no hay consenso.
- Batman: no se encontró si el batarang aturde más o menos según dónde impacta.
- No se buscaron fuentes sobre romper lámparas con proyectiles (Splinter Cell, Thief, Mark of the Ninja); queda
  pendiente para la sección de sigilo.

## 6. Cómo hacer que empujar sea útil sin dominar el combate

### Takeaway
Todos los referentes combinan cuatro frenos:
1. **Coste o recurso:** barra de Fuerza que se recupera atacando; munición de monedas.
2. **Clases resistentes con razón visible:** botas magnetizadas, armadura, «complexión robusta».
3. **Puertas por estado o mejora:** solo con poca vida (Control); solo tras Unrelenting Pull (Survivor).
4. **Contadores del enemigo:** escudos, cascos, máscaras, más cascos si abusas.
El entorno (bordes, peligros) multiplica el valor del empujón sin que haga falta subir su fuerza.

### Cited Findings
- **Coste que se recupera luchando:** la barra de Fuerza se gasta con los poderes y se recupera atacando —
  [Manual de EA (oficial)](https://ea.com/able/resources/star-wars/jedi-fallen-order/ps4/text-manual)
- **Clases resistentes:**
  - Rocket Troopers y Purge Troopers en Fallen Order —
    [Android Central (guía)](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order)
  - Purge Trooper con botas magnetizadas en TFU —
    [TFU Wiki (wiki)](https://theforceunleashed.fandom.com/wiki/Purge_trooper)
  - Enemigos fuertes que resisten la telequinesis en Psi-Ops —
    [GameSpot (reseña)](https://www.gamespot.com/reviews/psi-ops-the-mindgate-conspiracy-review/1900-6100653/)
  - El batarang no afecta a los blindados —
    [StrategyWiki (wiki)](https://StrategyWiki.org/wiki/Batman:_Arkham_City/Gadgets_and_Batsuit)
- **Puertas por estado o mejora:**
  - Lanzar y Dominar enemigos solo con poca vida — [Control Wiki (wiki)](https://control.fandom.com/wiki/Launch)
  - Unrelenting Pull para los grandes —
    [PCGamesN (guía)](https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers)
  - Tope de 250 kg de la pistola de gravedad —
    [Valve Developer Community (wiki técnica)](https://developer.valvesoftware.com/wiki/Weapon_physcannon)
- **Contadores del enemigo:**
  - Escudo de energía frontal del Heavy Stormtrooper —
    [Android Central (guía)](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order)
  - Escudos de escombros en Control —
    [Control Wiki, Enemigos (wiki)](https://control.fandom.com/wiki/Enemies)
  - Máscaras de los Supervisores y cascos de los Veteranos en Dishonored —
    [Dishonored Wiki (wiki)](https://dishonored.fandom.com/wiki/Crossbow);
    [Prima (guía)](https://primagames.com/eguides/dishonored-2-eguide/enemies-of-the-crown)
  - Más cascos si abusas de los tiros a la cabeza en MGSV —
    [SegmentNext (guía)](https://segmentnext.com/mgsv-phantom-pain-enemies-response-system-defense-vehicles-guide/)
- **El entorno multiplica:**
  - Empujar por un borde saca a cualquiera del combate en Fallen Order —
    [TechRadar (guía)](https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master)
  - El batarang tira por bordes a distancia —
    [StrategyWiki (wiki)](https://StrategyWiki.org/wiki/Batman:_Arkham_City/Gadgets_and_Batsuit)
  - La Batgarra tira de las cornisas — [Arkham Wiki (wiki)](https://arkhamcity.fandom.com/wiki/Batclaw)
- **Riesgo inverso (poder demasiado tímido):** «la Fuerza a menudo se siente contenida, casi tímida» —
  [G2A (reseña)](https://www.g2a.com/news/reviews/star-wars-jedi-fallen-order-a-review-sort-of/).
  Y al revés: TFU tuvo que rebajar la IA de los soldados porque anulaban los poderes —
  [CGW](https://www.cgw.com/Publications/CGW/2008/Volume-31-Issue-9-Sept-2008-/Force-To-Be-Reckoned-With.aspx)

### Inferences
- **Para Mistborn, con las decisiones del director:**
  - **Coste:** las monedas son finitas (100) y se recuperan al tocarlas. Es el freno de recurso; no hace falta una
    barra aparte para Acero.
  - **Clase resistente:** la masa relativa decide. Si el guardia pesa más, el empujón al cuerpo no hace nada y te
    mueve a ti si estás suelto (S-AC-01). Ese guardia sigue siendo vulnerable por **piezas** (casco, porra,
    escudo) y por el **entorno** (bordes, canales, lámparas).
  - **Contadores:** cascos que protegen la cabeza de la moneda, más cascos si abusas, y escudos que se abren
    empujándolos.
  - **Desbloqueables** (sin diseñar la progresión): «empujar a un igual en peso hace más que trastabillar»; «las
    monedas atraviesan el casco».
- **Comunicar «demasiado pesado».** El patrón común es que el pesado **planta los pies y no se mueve**, con una
  razón visible: botas, armadura, complexión. Lo coherente con S-AC-02 es mostrar el estado **antes** de pulsar
  (la flecha «te moverás tú»). Así nunca parece un fallo. La frase «no puedo con él» llega después, como refuerzo.

### Tabla resumen por juego

| Juego | Reglas del empujón/tirón sobre enemigos | Regla del enemigo pesado | Modelo de daño del proyectil | Elogios / críticas de reseñas |
|---|---|---|---|---|
| Jedi: Fallen Order | Soldado normal: tumbado o tirado por un borde; ragdoll con motores contra cajas y paredes ([GDC](https://www.gdcvault.com/play/1026848/Physical-Animation-in-Star-Wars), [TechRadar](https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master)) | Rocket Trooper y Purge Trooper (bastón, martillo) resisten; Heavy con escudo frontal ([Android Central, guía](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order)) | Disparos desviados con parada; sin zonas documentadas | + combinar poderes ([GamesRadar](https://gamesradar.com/star-wars-jedi-fallen-order-review)); − «Fuerza tímida» ([G2A](https://www.g2a.com/news/reviews/star-wars-jedi-fallen-order-a-review-sort-of/)), combate pesado al inicio ([GameSpot](https://gamespot.com/videos/star-wars-jedi-fallen-order-video-review/2300-6451587/)) |
| Jedi: Survivor | Tirar trae al enemigo al sable; Twin Pull; Parry Push; Redirected Strength hace disparar al enemigo contra sus aliados (guías: [PCGamesN](https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers), [mp1st](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed)) | Unrelenting Pull (3 SP) afecta a los grandes y resistentes; Howling Push los tumba o les hace trastabillar (las fuentes no coinciden) | No documentado | Sin datos de reseñas en esta búsqueda |
| The Force Unleashed 1/2 | Euphoria: soldados que se retuercen, se agarran a objetos y entre ellos ([PS Blog](https://blog.playstation.com/2008/09/09/star-wars-the-force-unleashed-on-playstation-platforms-next-week/)); TFU2: agarre a 2 objetivos en Rango II | Purge Trooper: cuerpo pesado + botas magnetizadas = inmune a la telequinesis, vulnerable al rayo ([wiki](https://theforceunleashed.fandom.com/wiki/Purge_trooper)) | No aplica | + inercia del objeto pesado ([PC Invasion](https://www.pcinvasion.com/?p=11615)); IA rebajada por ser demasiado hábil ([CGW](https://www.cgw.com/Publications/CGW/2008/Volume-31-Issue-9-Sept-2008-/Force-To-Be-Reckoned-With.aspx)) |
| Control | Lanzar objetos; enemigos solo con poca vida tras mejora ([wiki](https://control.fandom.com/wiki/Launch)); Dominar con poca vida | Grandes: solo con Launch Enemies II y poca vida | El daño lo hace el objeto lanzado; romper escudos con Lanzar | + Lanzar «hizo encajar» el prototipo ([GamesRadar, desarrollador](https://www.gamesradar.com/we-created-something-exceptional-remedy-reflects-on-control-our-2019-game-of-the-year)) |
| Half-Life 2 | Coger y lanzar objetos | Tope duro de 250 kg (`physcannon_maxmass`) ([VDC](https://developer.valvesoftware.com/wiki/Weapon_physcannon)) | El daño escala con la masa del objeto ([blog, fiabilidad baja](https://gamertagmythras.com/blog/half-life-2/half-life-2-gravity-gun-guide)) | No se buscaron reseñas |
| Psi-Ops | Telequinesis sobre cajas, barriles y personas ([GameSpot](https://www.gamespot.com/reviews/psi-ops-the-mindgate-conspiracy-review/1900-6100653/)) | Enemigos fuertes resisten (fuente exacta sin confirmar) | Objeto o enemigo lanzado | + versatilidad; − controles algo flojos |
| Prey (2017) | Kinetic Blast: área que daña y empuja | Sin regla de peso documentada | 50–100 o «hasta 70» de daño en ~5–7 m (cifras en conflicto: [Bethesda](https://bethesda.net/en-AU/news/prey-powers-guide-and-video), [wiki](https://prey.fandom.com/wiki/Kinetic_Blast)) | − combate flojo ([PC Gamer](https://www.pcgamer.com/prey-review/)) |
| BioShock | Telequinesis; atrapar granadas y cohetes y devolverlos ([Giant Bomb](https://giantbomb.com/plasmid/3055-24/)) | Sin regla documentada | Objeto lanzado o explosivo devuelto | Sin datos de reseñas |
| inFAMOUS Second Son | Sin datos sobre empujar | — | Punto débil azul = reducir (Bueno), rojo = ejecutar (Malo); piernas = reducir ([GameRevolution](https://www.gamerevolution.com/?p=65656)) | Sin datos de reseñas |
| Dishonored 1/2 | — | Veterano con casco: primer tiro quita el casco; Supervisor: la máscara desvía | Cabeza con ballesta ≈ muerte; dardo = sueño, nunca mata ([Prima](https://primagames.com/eguides/dishonored-2-eguide/weapons-gadgets-and-bonecharms), [wiki](https://dishonored.fandom.com/wiki/Crossbow)) | Sin datos de reseñas |
| MGSV | — | Casco: solo la cara admite el dardo; más cascos si abusas ([SegmentNext](https://segmentnext.com/mgsv-phantom-pain-enemies-response-system-defense-vehicles-guide/)) | Cabeza = sueño instantáneo; cuerpo = retardado (~30 s según un foro) | Sin datos de reseñas |
| Batman Arkham | Batarang a distancia tira por bordes; Batgarra tira de las cornisas | El batarang no afecta a los blindados ([StrategyWiki](https://StrategyWiki.org/wiki/Batman:_Arkham_City/Gadgets_and_Batsuit)) | Aturdir, no matar | − el «no letal» es discutible ([GamesRadar](https://gamesradar.com/how-non-lethal-batman-really-doctor-weighs-arkham-knight)) |
| Hitman | — | — | Afilado = letal, romo = inconsciente, moneda = señuelo ([guía](https://attackofthefanboy.com/guides/hitman-2-how-to-throw-weapons/)); cuerpo encontrado = alerta | Sin datos de reseñas |
| Assassin's Creed (1, IV, Mirage, Shadows) | Dardo de cuerda arrastra o cuelga (IV) | Templarios principales inmunes al cuchillo (AC1) | Cabeza = muerte, cuerpo = mucho menos (Mirage); dardos de sueño y furia (IV) | Sin datos de reseñas |
| Ghost of Tsushima | — | — | Kunai = hacer trastabillar; ×2 daño con mejora; puede matar a los débiles ([Fextralife](https://ghostoftsushima.wiki.fextralife.com/Kunai)) | Sin datos de reseñas |
| Sniper Elite 4 | — | El casco hace saltar la bala y aturde si el arma no tiene potencia | Cabeza = derribo garantizado ([TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Videogame/SniperElite4)) | Sin datos de reseñas |
| CS:GO / CoD (solo números) | — | La armadura reduce | Cabeza ×4, estómago ×1,25, pecho ×1, piernas ×0,75 (CS:GO); cabeza ×1,5 (CoD, varía) | — |

### Gaps
- No se encontraron cooldowns numéricos de Empujar en ningún referente, solo costes de barra sin cifras.
- No hay entrevistas que hablen de equilibrar el empujón frente al combate cuerpo a cuerpo. Solo se encontró la de
  Control sobre Lanzar, y sin números.
- Para confirmar o ampliar esta nota hay que leer las páginas completas, y eso exige permitir en la red de la
  sesión al menos gamedeveloper.com (charla de Respawn), game8.co, pcgamer.com, kotaku.com y
  starwarsjedifallenorder.fandom.com.
