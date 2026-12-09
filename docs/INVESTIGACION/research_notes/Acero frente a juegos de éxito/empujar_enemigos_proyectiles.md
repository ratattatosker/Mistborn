# Acero en combate: empujar/tirar de enemigos y proyectiles pequeños con daño por zona

Nota de método (2026-12-08): en esta sesión no se pudo leer ninguna página completa. WebFetch falló al resolver
gamedeveloper.com, starwarsjedifallenorder.fandom.com, game8.co, kotaku.com y pcgamer.com: esos dominios no están
permitidos en la red de la sesión. Todo lo de abajo sale de los extractos que devolvió el buscador, con la URL
que el buscador asoció a cada dato. Si un extracto no dejaba claro de qué página venía, se dice. Etiquetas:
(desarrollador) = entrevista o charla oficial; (reseña); (guía); (wiki) = editable por fans; (foro) = un solo hilo,
**sin consenso** salvo que se diga lo contrario. Se amplía R07 (Control), R09 (Psi-Ops) y S-AC-07 de la biblia;
no se repite lo que ya está en `03_REFERENCIAS.md` ni en `04_ACERO_HIERRO.md`.

**Verificación (2026-12-09).** Se abrieron las páginas completas citadas (con `curl` por el proxy de la sesión;
WebFetch seguía sin resolver los dominios) y se marcó cada dato importante:
- `[verificado: URL]`: la página completa dice lo mismo.
- `[corregido: URL — qué cambia]`: la página dice otra cosa o la fuente era otra; el texto ya está corregido.
- `[sin verificar: motivo]`: no se pudo leer o la página no lo dice.

Rechazan peticiones automáticas (403 o reto anti-bots) y no se intentó saltarlas: fandom.com (todas las wikis),
primagames.com, gamespot.com, twinfinite.net, gamerevolution.com, gameskinny.com, giantbomb.com, tvtropes.org,
strategywiki.org, attackofthefanboy.com, forums.ea.com, pcinvasion.com, cgw.com, g2a.com y
developer.valvesoftware.com (reto «Anubis»). game8.co devuelve 202 sin contenido. Páginas que ya no existen:
wepc.com (redirige a la portada), videogamer.com (404), segmentnext.com (404), redbull.com (404). blog.hyperx.com no
respondió.

## 1. Star Wars Jedi: Fallen Order y Survivor (Empujar/Tirar/Golpe por tipo de enemigo, cornisas, tirar hacia el sable, desarmar)

### Takeaway
En los Jedi, el resultado de Empujar depende de una **clase de resistencia** por tipo de enemigo, no de una masa
física continua. Al soldado normal se le tumba o se le tira por un borde. El pesado o el de élite (Purge Trooper de
bastón eléctrico o de martillo, Purge Trooper Commander) resiste, y en Survivor una mejora concreta lo vence
(Unrelenting Pull: «los enemigos más grandes y más resistentes a la Fuerza»). Tirar sirve para traer al enemigo al
alcance del sable. No se encontró ninguna fuente que documente un desarme con Tirar; lo más cercano es Redirected
Strength (Survivor), que obliga al enemigo atraído a disparar su arma.

### Cited Findings
- **Base técnica:** Respawn usó «animación física». El resumen de Game Developer cuenta tres formas de hacer que la
  física siga a la animación (motores, velocidades y restricciones); en Fallen Order usaron **motores** en las
  articulaciones del ragdoll, «útiles para choques creíbles entre enemigos y objetos como cajas y paredes». Para las
  muertes en pasillos estrechos crearon una restricción entre la cadera y la pose animada; si la cadera no llega a
  la pose dentro de un umbral (porque choca con una pared), el cuerpo pasa a **ragdoll en caída libre**, y así el
  soldado empujado con la Fuerza se desploma contra la pared sin atravesarla. La charla es de la GDC Summer 2020,
  de Bartlomiej Waszak (ingeniero de software sénior de Respawn), y la ficha de la GDC Vault menciona Unreal Engine 4
  + PhysX, las muertes de los soldados de asalto, el movimiento del héroe y BD-1 —
  [GDC Vault (desarrollador)](https://www.gdcvault.com/play/1026848/Physical-Animation-in-Star-Wars)
  [verificado: https://www.gdcvault.com/play/1026848/Physical-Animation-in-Star-Wars];
  [Game Developer (desarrollador, resumen)](https://www.gamedeveloper.com/programming/leveraging-physical-animation-to-sell-force-powers-in-i-jedi-fallen-order-i-)
  [corregido: https://www.gamedeveloper.com/programming/leveraging-physical-animation-to-sell-force-powers-in-i-jedi-fallen-order-i- — se añaden los tres métodos, el uso de motores y el paso a ragdoll en caída libre];
  [80.lv](https://origin.80.lv/articles/gdc-2020-talk-on-physical-animation-in-star-wars-jedi-fallen-order/)
  [sin verificar: no se abrió; las dos fuentes de arriba ya lo cubren]
- **Cornisas:** «Lanza un Empujón cuando cualquier enemigo esté cerca de un borde para quitártelo de encima sin
  tener que luchar. Los Purge Troopers dejarán de preocuparte si sigues esta táctica» —
  [TechRadar (guía)](https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master)
  [verificado: https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master].
  En un hilo de Steam, el autor se queja de que Empujar es demasiado fuerte: mata a un Purge Trooper y a la araña
  albina (minijefe) tirándolos por un borde. Una respuesta dice que no mata a los jefes de verdad, que como mucho
  quedan aturdidos «una fracción de segundo», y otra que la ocasión de tirar a un élite por un borde es rara —
  [Steam (foro, un hilo)](https://steamcommunity.com/app/1172380/discussions/0/1657817111845971378)
  [verificado: https://steamcommunity.com/app/1172380/discussions/0/1657817111845971378]
- **Enemigos que resisten (Fallen Order):**
  - Los Rocket Troopers prefieren los sitios altos; la guía aconseja frenar su cohete con Ralentizar y devolvérselo
    con Empujar. La guía **no** dice que resistan la Fuerza
    [corregido: https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order — la frase «por su complexión robusta resisten también los poderes de la Fuerza» es del Purge Trooper de martillo, no del Rocket Trooper].
  - Los Heavy Stormtroopers llevan un escudo de energía frontal que bloquea los disparos desviados
    [verificado: https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order].
  - El Purge Trooper de bastón eléctrico (*electrostaff*) resiste la Fuerza y contraataca bien
    [verificado: https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order].
  - El de porra eléctrica (*electrobaton*) resiste menos, así que se le puede ralentizar o empujar contra peligros del
    entorno [verificado: https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order].
  - El de martillo eléctrico (*electrohammer*) «por su complexión robusta, también resiste los poderes de la
    Fuerza» [verificado: https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order].
  - El Purge Trooper Commander (hombreras rojas, rifle) tiene «mucha resistencia a la Fuerza»
    [verificado: https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order].
  Fuente de la lista: [Android Central (guía)](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order)
- Un jugador informa de que Empujar nunca funciona contra los Tomb Guardians (un caso, sin confirmar) —
  [EA Forums (foro)](https://forums.ea.com/discussions/-/-/10508535)
  [sin verificar: la web rechaza peticiones automáticas]
- **Coste (Fallen Order):** la barra de Fuerza «se vacía al usar habilidades de la Fuerza, pero se recupera
  atacando a los enemigos». Descansar en un punto de meditación rellena vida, Fuerza y estimulantes, y hace
  reaparecer a todos los enemigos —
  [Manual de texto de EA (oficial)](https://ea.com/able/resources/star-wars/jedi-fallen-order/ps4/text-manual)
  [verificado: https://ea.com/able/resources/star-wars/jedi-fallen-order/ps4/text-manual].
  Según una guía, se pierde un trozo de barra si te interrumpen o si fallas el poder. La guía exacta no se pudo
  confirmar; lo más probable es
  [Twinfinite (guía)](https://twinfinite.net/guides/jedi-fallen-order-how-to-recharge-force/)
  [sin verificar: la web rechaza peticiones automáticas]
- **Empujar y Tirar en Survivor:** Empujar aparta al enemigo, «ya sea para ganar espacio o para tirarlo por un
  precipicio»; Tirar lo acerca para golpes rápidos cuerpo a cuerpo —
  [PCGamesN (guía)](https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers)
  [corregido: https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers — las dos guías citadas antes ya no sirven y esta lo confirma];
  [WePC (guía)](https://www.wepc.com/gaming/how-to-use-force-push-and-pull-in-jedi-survivor/)
  [sin verificar: la página redirige a la portada];
  [VideoGamer (guía)](https://www.videogamer.com/guides/star-wars-jedi-survivor-force-powers)
  [sin verificar: la página da 404]
- **Mejoras de Tirar en Survivor** (árbol de Telequinesis, todas gastan Fuerza):
  - **Wrenching Pull** (1 SP): acerca de golpe a grupos de enemigos cercanos.
  - **Twin Pull** (2 SP): mientras sujetas a un enemigo con Tirar, atraes y sujetas a un segundo.
  - **Unrelenting Pull** (3 SP): mantener Tirar «afecta a los enemigos más grandes y más resistentes a la Fuerza».
  [verificado: https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed]
  - Que Unrelenting Pull exija antes Wrenching Pull y Twin Pull
    [sin verificar: mp1st las lista en ese orden pero no dice que sean requisitos].
  - Tirar de una criatura grande la aturde y la deja abierta varios segundos
    [sin verificar: Game8 no devuelve contenido y las demás guías no lo dicen].
  Fuentes antes citadas: [PCGamesN (guía)](https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers)
  [corregido: https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers — no menciona estas mejoras ni sus costes; la fuente que sí lo hace es mp1st];
  [Game8 (guía)](https://game8.co/games/Star-Wars-Jedi-Survivor/archives/412927)
  [sin verificar: la web no devuelve contenido a peticiones automáticas]
- **Mejoras de Empujar en Survivor:**
  - El Empujar básico aparta al enemigo o lo tira por precipicios
    [verificado: https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers].
  - **Radial Push** (1 SP) empuja un área amplia y hace trastabillar a varios enemigos
    [verificado: https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed].
  - **Howling Push** (2 SP): mantener Empujar empuja «en un radio mucho mayor y con más efecto»
    [verificado: https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed].
    TheGamer lo describe como el nivel más alto del Empujar, con radio amplio y efecto máximo, útil para tirar
    grupos por los bordes
    [verificado: https://www.thegamer.com/star-wars-jedi-survivor-skills-best/].
    El desacuerdo anterior («tumba a los grandes» frente a «solo trastabillar») no se pudo resolver: ninguna fuente
    leída habla de su efecto sobre los enemigos grandes
    [sin verificar: Game8 no devuelve contenido a peticiones automáticas].
  [Game8 (guía)](https://game8.co/games/Star-Wars-Jedi-Survivor/archives/411784);
  [mp1st (lista de habilidades)](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed)
- **Redirected Strength** (2 SP, árbol de Confusión): mientras sujetas con Tirar a un enemigo, lo obligas a
  disparar su arma. Solo con humanoides. Es lo más parecido a un desarme que se encontró —
  [mp1st (lista de habilidades)](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed)
  [corregido: https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed — la lista dice «disparar su arma», no «contra sus aliados»; se añade que solo funciona con humanoides]
- **Parry Push** (2 SP): pulsar Empujar justo antes del ataque enemigo lo manda volando —
  [mp1st (lista de habilidades)](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed)
  [corregido: https://www.thegamer.com/star-wars-jedi-survivor-skills-best/ — TheGamer no menciona Parry Push; la fuente que lo dice es mp1st]
- En Survivor, un hilo dice que a los Purge Troopers se les puede tirar sin problema, pero que el truco mental solo
  les afecta tras una habilidad del árbol de Confusión —
  [EA Forums (foro)](https://forums.ea.com/discussions/star-wars-jedi-survivor-en/purge-trooper-question/10681542)
  [sin verificar: la web rechaza peticiones automáticas]. Lo que sí está confirmado: **Superior Confusion** (2 SP)
  confunde a humanoides «que de otro modo resisten» y **Confusion Mastery** (2 SP) incluso a «los más resistentes»
  [verificado: https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed]
- **Reseñas, a favor:**
  - Al descubrir poderes «empiezas a encontrar formas de combinarlos para hacer ataques que te sacan una sonrisa:
    parar un disparo de bláster y atraer a un enemigo hacia él es muy divertido, igual que devolver un cohete al
    soldado que lo disparó». La misma reseña dice que la barra de Fuerza mantiene los poderes a raya para que uses
    el combate con el sable «en vez de atraer cada cosa que ves hacia tu sable (aunque eso nunca cansa)» —
    [GamesRadar (reseña)](https://gamesradar.com/star-wars-jedi-fallen-order-review)
    [corregido: https://www.gamesradar.com/star-wars-jedi-fallen-order-review/ — la reseña no dice «una de las grandes alegrías»; se pone la cita real y se añade lo de la barra]
  - Empujar sirve fuera del combate: con él se apartan del camino las plantas explosivas (Skungus); en combate,
    «empujar a media docena de soldados a su perdición, atraerlos a la punta del sable» —
    [PCGamesN (reseña)](https://www.pcgamesn.com/star-wars-jedi-fallen-order/review)
    [corregido: https://www.pcgamesn.com/star-wars-jedi-fallen-order/review — no habla de escombros ni de piedras hacia cornisas, sino de los Skungus]
- **Reseñas, en contra:**
  - «La Fuerza a menudo se siente contenida, casi tímida» —
    [G2A (reseña)](https://www.g2a.com/news/reviews/star-wars-jedi-fallen-order-a-review-sort-of/)
    [sin verificar: la web rechaza peticiones automáticas]
  - El combate es una molestia al principio, hasta que llegan más poderes —
    [GameSpot (vídeo-reseña)](https://gamespot.com/videos/star-wars-jedi-fallen-order-video-review/2300-6451587/)
    [sin verificar: la web rechaza peticiones automáticas]
  - Le falta «la misma amplitud de poderes de la Fuerza» que Jedi Outcast y Jedi Academy —
    [bit-tech (reseña)](https://bit-tech.net/reviews/gaming/pc/star-wars-jedi-fallen-order-review/1/)
    [verificado: https://bit-tech.net/reviews/gaming/pc/star-wars-jedi-fallen-order-review/1/]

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
- La crítica «Fuerza tímida» (sin verificar) avisa: si al pesado no le pasa nada, el jugador necesita otra cosa útil
  que hacer con él (su equipo, el entorno). Si no la tiene, el poder se siente roto. La reseña de GamesRadar muestra
  el otro lado: la barra de Fuerza limita el poder a propósito para que el sable siga siendo el centro.
- El paso a ragdoll en caída libre cuando el cuerpo choca con algo es la técnica concreta para que un guardia
  empujado contra una pared o una barandilla no la atraviese. Coste en la HD 620 sin medir.

### Gaps
- No hay números de fuerza, distancia ni coste por poder (barras de Fuerza). El resumen de la charla de GDC se leyó
  entero y tampoco da cifras; el vídeo de la charla no se vio.
- No se confirmó si Tirar desarma en Fallen Order o en Survivor. Ninguna fuente lo menciona. Redirected Strength
  (disparar el arma del enemigo atraído) es lo más cercano.
- No se encontró cómo comunica el juego el «no le afecta» (animación, sonido, icono). Hace falta mirar vídeo.
- Sin resolver: qué hace Howling Push con los enemigos grandes, y si las mejoras de Tirar tienen requisitos. Game8,
  que era la fuente, no devuelve contenido a peticiones automáticas.
- Sin verificar por bloqueo (403): Tomb Guardians (EA Forums), pérdida de barra al fallar (Twinfinite), «Fuerza
  tímida» (G2A), vídeo-reseña de GameSpot.

## 2. Star Wars: The Force Unleashed 1/2 (empujar y agarrar según el peso del enemigo)

### Takeaway
The Force Unleashed vendió el peso con Euphoria (NaturalMotion) y DMM (Pixelux): los soldados agarrados se
retuercen, se protegen la cabeza o se agarran a objetos al ser lanzados, y en las demos técnicas se agarraban entre
ellos. Al enemigo «demasiado pesado» se le da una **razón dentro del mundo** (el Purge Trooper, según una wiki de
fans, con cuerpo pesado y botas magnetizadas), pero ese dato no se pudo verificar.

### Cited Findings
- **Purge Trooper (TFU 2008):** variante de Dark Trooper. Su cuerpo pesado y sus botas magnetizadas hacen ineficaz
  la telequinesis. Al ser droide, es vulnerable al Rayo de la Fuerza —
  [The Force Unleashed Wiki (wiki)](https://theforceunleashed.fandom.com/wiki/Purge_trooper)
  [sin verificar: la web rechaza peticiones automáticas]
- **Antes del lanzamiento (puede no coincidir con el juego final):** Euphoria «modelará cuánto pesa el soldado y,
  como en la vida real, no puedes sostener a un tipo pesado para siempre» —
  [Tom's Hardware](https://www.tomshardware.com/uk/picturestory/361-star-wars-the-force-unleashed.html)
  [corregido: https://www.gamesradar.com/the-force-unleashed-updated-impressions/3/ — la frase no está en el avance de GamesRadar; está en el reportaje de Tom's Hardware]
- Incluso con toda la Fuerza, los objetos pesados no son fáciles de mover y hay sensación de inercia —
  [PC Invasion (reseña)](https://www.pcinvasion.com/?p=11615)
  [sin verificar: la web rechaza peticiones automáticas]
- **Soldados agarrados:** «los soldados que levantas con la Fuerza se retuercen y agitan, y se protegen la cabeza o
  se agarran a objetos al ser lanzados». La destrucción usa DMM (Pixelux) junto con Havok —
  [PlayStation Blog (oficial)](https://blog.playstation.com/2008/09/09/star-wars-the-force-unleashed-on-playstation-platforms-next-week/)
  [verificado: https://blog.playstation.com/2008/09/09/star-wars-the-force-unleashed-on-playstation-platforms-next-week/]
- **Agarrarse unos a otros:** en una demo técnica, los soldados se agarraban entre ellos para no caer —
  [Tom's Hardware](https://www.tomshardware.com/uk/picturestory/361-star-wars-the-force-unleashed.html)
  [verificado: https://www.tomshardware.com/uk/picturestory/361-star-wars-the-force-unleashed.html].
  En GDC 2007, LucasArts planteó: «¿cuántos soldados podemos hacer que se agarren unos a otros sobre un foso?». La
  misma crónica describe la demo «GrabNGo»: un soldado resbala por una pendiente e intenta agarrarse al borde antes
  de caer — [Slashdot, crónica de GDC 2007](https://slashdot.org/story/07/03/08/187225/gdc-lucasarts-and-the-force-unleashed)
  [verificado: https://slashdot.org/story/07/03/08/187225/gdc-lucasarts-and-the-force-unleashed]
- **IA rebajada a propósito:** los soldados manejaban tan bien los peligros que el equipo tuvo que «atontar» su IA
  para que el juego fuera jugable —
  [CGW (artículo técnico, 2008)](https://www.cgw.com/Publications/CGW/2008/Volume-31-Issue-9-Sept-2008-/Force-To-Be-Reckoned-With.aspx)
  [sin verificar: la web rechaza peticiones automáticas]
- **TFU2:** las mejoras de Agarre suben cuántos objetivos sostienes a la vez: Rango II = dos objetos o enemigos;
  Rango III = tres —
  [Prima (guía oficial TFU2)](https://primagames.com/eguides/star-wars-the-force-unleashed-2-eguide/essentials/a-fresh-start/force-powers)
  [sin verificar: la web rechaza peticiones automáticas];
  [Gamepressure (guía)](https://www.gamepressure.com/starwarstheforceunleashedii/powers/zc272a)
  [verificado: https://www.gamepressure.com/starwarstheforceunleashedii/powers/zc272a — añade el Rango III]

### Inferences
- «Botas magnetizadas» es el equivalente exacto, en otra saga, de un guardia **anclado** en Mistborn: dentro de la
  física de la biblia (S-AC-01), si el guardia está anclado o pesa más, te mueves tú. La frase «no puedo con él»
  puede ir acompañada de una lectura visual: el guardia planta los pies y tu personaje recula. Esto ya lo prevé
  S-AC-01. (El dato de las botas sale de una wiki que no se pudo leer.)
- La IA de TFU tuvo que «atontarse» (sin verificar): unos enemigos que se agarran demasiado bien anulan el poder. Si
  los guardias de Mistborn reaccionan al empujón (agarrarse a una barandilla), debe pasar **pocas veces** y ser
  legible.
- El cuerpo que se protege la cabeza o se agarra al ser lanzado es el «tacto» que pide S-AC-08. TFU lo hacía con
  Euphoria; en Godot se haría con un ragdoll con motores (ver la sección 1).

### Gaps
- No se encontraron números de masa ni una lista oficial de qué enemigos de TFU resisten el Agarre o el Empujar.
- Las afirmaciones sobre Euphoria son de antes del lanzamiento. No se verificó cómo quedó en el juego final.
- Sin verificar por bloqueo (403): Purge Trooper con botas magnetizadas (wiki de fandom), IA «atontada» (CGW),
  inercia de los objetos (PC Invasion).

## 3. Control (Lanzar, Dominar, escudos enemigos; entrevistas de Remedy)

### Takeaway
Control mide la «pesadez» por **vida**, no por masa. Lanzar arroja objetos desde el principio (y, si no hay ninguno
a mano, arranca un trozo de suelo o pared), pero solo levanta **enemigos debilitados** tras dos mejoras: una para
los ligeros y otra para los pesados. Dominar también exige vida baja. El director del juego cuenta que el prototipo
«encajó» cuando usó Lanzar por primera vez.

### Cited Findings
- **Lanzar:** coge objetos del entorno y los arroja; la vista previa describe coger un extintor como proyectil y
  usar los escombros del Escudo para lanzarlos y aturdir —
  [Game Informer](https://gameinformer.com/2019/03/08/a-look-at-every-supernatural-ability-in-remedys-control)
  [corregido: https://www.gameinformer.com/2019/03/08/a-look-at-every-supernatural-ability-in-remedys-control — no dice que con el tiempo lance enemigos; eso lo dice la guía de PC Gamer de abajo]
- Si no hay nada fijado, Lanzar arranca «un buen trozo de hormigón» del suelo, de una pared o de un pilar. El autor
  destaca que no exige la puntería de una pistola: aunque falles, golpeas algo que puede romperse o rebotar —
  [PC Gamer (avance)](https://www.pcgamer.com/control-gameplay-telekinesis/)
  [verificado: https://www.pcgamer.com/control-gameplay-telekinesis/]
- **Mejoras de Lanzar:**
  - **Launch Explosives** (segundo nivel de Lanzar, 2 puntos): devuelve granadas y otros proyectiles.
  - **Launch Enemies** (2 puntos más, tras Launch Explosives): lanza a los Hiss; después se abre una versión más
    fuerte para «enemigos aún más pesados».
  - **Launch Strength:** levanta objetos más pesados.
  [verificado: https://www.pcgamer.com/control-abilities-mods-skill-tree-levitate/]
  - Las dos versiones de lanzar enemigos (ligeros y pesados) exigen **debilitarlos antes**
    [verificado: https://www.gamepressure.com/control/character-development/z0c607].
  - Los niveles de Lanzar suben su daño: +25 % el nivel 1, +50 % los niveles 2 a 4 y +75 % el nivel 5
    [verificado: https://www.gamepressure.com/control/skills-which-ones-to-develop-first/z6c865].
  Fuentes antes citadas: [Control Wiki (wiki)](https://control.fandom.com/wiki/Launch)
  [sin verificar: la web rechaza peticiones automáticas];
  [PC Gamer (guía)](https://pcgamer.com/control-abilities-mods-skill-tree-levitate)
  [corregido: https://www.pcgamer.com/control-abilities-mods-skill-tree-levitate/ — PC Gamer no menciona la condición de «poca vida» para Lanzar; la confirma Gamepressure]
- **Dominar (Seize):** convierte a un Hiss con poca vida en aliado temporal. Una mejora del nivel 3 (3 puntos)
  permite controlar a un Hiss más, y otra del nivel 5 permite dominar a Hiss grandes con poca vida —
  [PC Gamer (guía)](https://pcgamer.com/control-abilities-mods-skill-tree-levitate)
  [verificado: https://www.pcgamer.com/control-abilities-mods-skill-tree-levitate/]. Que el dominado muera al
  acabar el efecto [sin verificar: la guía no lo dice].
- **Escudos:** algunos enemigos se escudan con material cercano y devuelven objetos —
  [Control Wiki, Enemigos (wiki)](https://control.fandom.com/wiki/Enemies)
  [sin verificar: la web rechaza peticiones automáticas].
  En el combate contra Salvador, una guía aconseja lanzar objetos seguidos hasta quitarle el escudo y luego
  disparar — [guía de jefes (copia de un artículo de TheGamer; fiabilidad baja)](https://currentcover.pages.dev/posts/ranking-every-boss-fight-in-control-how-to-beat-them-1871305)
  [sin verificar: no se abrió, es una copia de baja fiabilidad]. Lo que sí dice PC Gamer: contra Salvador, que lanza
  granadas que casi matan de un golpe, Launch Explosives (devolverlas) es «muy útil»
  [verificado: https://www.pcgamer.com/control-abilities-mods-skill-tree-levitate/]
- **Desarrollador:**
  - Mikael Kasurinen (director): el momento en que Control encajó fue el primer prototipo con combate telequinético:
    «cuando empecé a jugar y usé Lanzar por primera vez, una voz dentro de mí dijo "¡Sí!"» —
    [GamesRadar (desarrollador)](https://www.gamesradar.com/we-created-something-exceptional-remedy-reflects-on-control-our-2019-game-of-the-year)
    [verificado: https://www.gamesradar.com/we-created-something-exceptional-remedy-reflects-on-control-our-2019-game-of-the-year/]
  - Llevaron la destrucción dinámica y la física tan lejos como pudieron —
    [GameSpot (desarrollador)](https://www.gamespot.com/articles/remedys-sam-lake-opens-up-about-having-the-freedom/1100-6459988/)
    [sin verificar: la web rechaza peticiones automáticas]
  - Buscaban un combate físico y volátil, apoyado en la física y en la destrucción —
    [Red Bull (desarrollador)](https://www.redbull.com/au-en/control-interview)
    [sin verificar: la página da 404]
  - Kasurinen: «Los juegos anteriores de Remedy solían ser bastante lineales. Aquí hemos cambiado el objetivo para
    tener escenarios más complejos con nuestras distintas habilidades, y tú eliges cómo quieres luchar». Los enemigos
    los genera un sistema, no un guion —
    [Game Informer (desarrollador)](https://www.gameinformer.com/index.php/2019/03/11/how-controls-gameplay-differs-from-past-remedy-games)
    [verificado: https://www.gameinformer.com/2019/03/11/how-controls-gameplay-differs-from-past-remedy-games]

### Inferences
- Control enseña un **segundo eje** además de la masa: «el pesado se puede mover cuando está debilitado». En
  Mistborn podría ser: el guardia pesado no se mueve, pero si está **aturdido** (por una moneda en el casco, o tras
  un golpe de Peltre) sí cae. No contradice la decisión del director («más pesado = nada»), siempre que el estado
  aturdido se vea con claridad. Es una propuesta y la decide el director.
- Romper un escudo con impactos repetidos equivale a **empujar el escudo de metal** en Mistborn: el escudo sale
  volando y el guardia queda abierto. Esto completa el pendiente de S-AC-07 («abrir guardia de un escudo»). (El dato
  de los escudos de Control no se pudo verificar; la idea se sostiene sola.)
- Que Lanzar no exija puntería fina (PC Gamer) es un argumento a favor de un Acero **muy asistido**, como pide el
  director para un juego de sigilo.

### Gaps
- No se encontraron números de daño de Lanzar por tamaño de objeto ni la regla exacta de «poca vida» (porcentaje).
  Solo se sabe el aumento de daño por nivel (+25 % a +75 %).
- No hay entrevista que hable de cómo equilibraron Lanzar frente a las armas. Solo está la cita de Kasurinen sobre
  el prototipo.
- Sin verificar por bloqueo: escudos de escombros (wiki de fandom), declaraciones de GameSpot y Red Bull.

## 4. Half-Life 2, Psi-Ops, Prey (2017), BioShock, inFAMOUS Second Son

### Takeaway
Los juegos de telequinesis limitan el poder con **topes duros**: en el código de Half-Life 2, la pistola de gravedad
solo coge objetos de hasta 250 de masa y el jugador a mano hasta 35; en Psi-Ops los enemigos más fuertes resisten.
También lo hacen con **alcance y daño fijos**: el Kinetic Blast de Prey hace hasta 70 de daño y empuja en 5 m.
Varios juegos premian **devolver los proyectiles** del enemigo (granadas en BioShock). inFAMOUS Second Son es el
ejemplo más claro de **zona de impacto = moral**.

### Cited Findings
- **Half-Life 2:**
  - El código fuente de Valve define `ConVar physcannon_maxmass( "physcannon_maxmass", "250" )`, y la pistola lo usa
    como masa máxima que puede coger —
    [código de Source SDK 2013 (Valve, primario)](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp)
    [corregido: https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp — la wiki de Valve rechaza peticiones automáticas; el código confirma el 250];
    [Valve Developer Community (wiki técnica)](https://developer.valvesoftware.com/wiki/Weapon_physcannon)
    [sin verificar: la web rechaza peticiones automáticas]
  - El jugador con +USE solo coge objetos que pasen `CanPickupObject( pObject, 35, 128 )`: masa máxima 35 y tamaño
    máximo 128 — [código de Source SDK 2013 (Valve, primario)](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/hl2_player.cpp)
    [corregido: https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/hl2_player.cpp — confirma el 35; que la unidad sea el kilo lo dice la wiki de Valve, que no se pudo leer];
    [Valve Developer Community, Mass (wiki técnica)](https://developer.valvesoftware.com/wiki/Mass)
    [sin verificar: la web rechaza peticiones automáticas]
  - El daño del objeto lanzado escala con su masa, así que las cajas ligeras son malos proyectiles. El disparo
    secundario solo levanta objetos ligeros; el primario empuja objetos pesados que no puede levantar. La pistola
    da la vuelta a los **guardianes hormiga león** y deja expuesto su lado débil —
    [blog de fans (fiabilidad baja)](https://gamertagmythras.com/blog/half-life-2/half-life-2-gravity-gun-guide)
    [corregido: https://gamertagmythras.com/blog/half-life-2/half-life-2-gravity-gun-guide — habla del guardián hormiga león, no de la hormiga león normal]
- **Psi-Ops:**
  - La telequinesis coge cajas, barriles y personas; es el poder más versátil —
    [GameSpot (reseña)](https://www.gamespot.com/reviews/psi-ops-the-mindgate-conspiracy-review/1900-6100653/)
    [sin verificar: la web rechaza peticiones automáticas]. Wikipedia dice lo mismo (levantar enemigos para
    lanzarlos o dispararles; los críticos la llamaron la habilidad más importante)
    [verificado: https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy]
  - «Los enemigos más fuertes resisten la telequinesis» —
    [Wikipedia](https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy)
    [corregido: https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy — la frase está en Wikipedia y cita un avance de GameSpot (Ricardo Torres, 1 de marzo de 2004), no la reseña]. Edgar
    Barrett es el «maestro de la telequinesis» de la organización enemiga; llamarlo «contrapoder» es una
    interpretación [corregido: https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy — Wikipedia solo lo presenta como jefe con telequinesis]
- **Prey (2017), Kinetic Blast:**
  - Guía oficial: «crea una explosión física que hace hasta 70 de daño y empuja todo lo que esté a 5 m del punto
    objetivo»; mejorarlo sube el daño y el radio —
    [Bethesda (oficial)](https://bethesda.net/en-AU/news/prey-powers-guide-and-video)
    [verificado: https://bethesda.net/en-AU/news/prey-powers-guide-and-video]
  - Wiki: 50/75/100 de daño con 5/6/7 m según el nivel —
    [Prey Wiki (wiki)](https://prey.fandom.com/wiki/Kinetic_Blast)
    [sin verificar: la web rechaza peticiones automáticas]
  - PCGamesN: «una explosión psíquica que sirve para apartar enemigos o trozos de escenario» —
    [PCGamesN (guía)](https://www.pcgamesn.com/prey/prey-powers-weapons-aliens)
    [corregido: https://www.pcgamesn.com/prey/prey-powers-weapons-aliens — la guía no da cifras; el «50 de daño y 5 m» atribuido a PCGamesN se borra]
  - Sirve para acercar objetos, alejar peligros del entorno o simplemente dañar —
    [Game Informer](https://gameinformer.com/b/features/archive/2016/12/16/the-powers-in-prey-are-out-of-this-world)
    [verificado: https://www.gameinformer.com/b/features/archive/2016/12/16/the-powers-in-prey-are-out-of-this-world.aspx]
  - La reseña de PC Gamer critica el combate, sobre todo en las primeras horas, y los Mimics, el enemigo más común,
    construido sobre «sustos baratos» —
    [PC Gamer (reseña)](https://www.pcgamer.com/prey-review/)
    [corregido: https://www.pcgamer.com/prey-review/ — la reseña no describe el Kinetic Blast; solo se confirma la crítica al combate]
- **BioShock, Telequinesis:**
  - Atrae casi cualquier objeto suelto y lo dispara «a velocidad letal»; las bombonas de gas rojas explotan al
    impactar, y las granadas verdes que lanzan los enemigos «se pueden atrapar y devolver con facilidad» —
    [GamesRadar (guía)](https://www.gamesradar.com/bioshock-plasmid-guide)
    [verificado: https://www.gamesradar.com/bioshock-plasmid-guide/].
    La comparación con la pistola de gravedad de Half-Life 2 —
    [Giant Bomb](https://giantbomb.com/plasmid/3055-24/)
    [sin verificar: la web rechaza peticiones automáticas];
    [BioShock Wiki (wiki)](https://bioshock.fandom.com/wiki/Telekinesis)
    [sin verificar: la web rechaza peticiones automáticas]
  - En BioShock 2, contra el Rumbler: agarrar sus cohetes y devolvérselos —
    [GameRevolution (trucos)](https://www.gamerevolution.com/?p=45323)
    [sin verificar: la web rechaza peticiones automáticas]
- **inFAMOUS Second Son:**
  - Un Disparo de Humo bien apuntado reduce al instante a algunos enemigos y da Karma Bueno. Puntos débiles
    **azules = reducir** (Bueno) y **rojos = ejecutar** (Malo) —
    [GameRevolution (guía de poderes)](https://www.gamerevolution.com/?p=65656)
    [sin verificar: la web rechaza peticiones automáticas]
  - Con Neón (Laser Focus), disparar a las piernas da Karma Bueno; también «reducir a un enemigo que se rinde o que
    tose» —
    [GamerGuides (guía de trofeos)](https://gamerguides.com/infamous-second-son/guide/extras/trophies/trophy-guide-part-2)
    [verificado: https://www.gamerguides.com/infamous-second-son/guide/extras/trophies/trophy-guide-part-2]
  - Con el enemigo congelado en estasis: punto débil = Bueno, cabeza = Malo —
    [GameSkinny (guía)](https://www.gameskinny.com/tips/infamous-second-son-good-karma-or-evil-karma/)
    [sin verificar: la web rechaza peticiones automáticas]

### Inferences
- El tope de 250 de Half-Life 2 (y el de 35 para el jugador a mano) es un **umbral duro y explícito**, comprobado en
  el código. Es el mismo tipo de regla que «más pesado que tú = nada», pero relativo al protagonista. Un umbral
  claro se aprende antes que una curva continua.
- Devolver proyectiles (BioShock, y Launch Explosives en Control) encaja de forma natural con Acero: **empujar
  flechas, virotes o monedas enemigas**. Es combate defensivo sin solaparse con Hierro.
- inFAMOUS demuestra que la **zona de impacto puede codificar la elección letal o no letal** (lo de las piernas está
  verificado; lo de azul y rojo, no). Para Mistborn, con la moneda: cabeza = muerte (cadáver = alarma), piernas =
  derribo o inmovilizar, brazo o mano = desarme. Así el sigilo decide cuándo matar, como pide el director.

### Gaps
- No hay valores oficiales de daño de Half-Life 2 por masa o velocidad (la página `Physics impact force` no daba
  cifras útiles, y la wiki de Valve ahora rechaza peticiones automáticas).
- Prey: la cifra oficial es «hasta 70 de daño y 5 m» (Bethesda). Las cifras por nivel de la wiki (50/75/100,
  5/6/7 m) no se pudieron verificar; la de PCGamesN no existe.
- inFAMOUS Second Son: no se encontró nada sobre empujar enemigos con poderes ni sobre reglas de peso.

## 5. Proyectiles pequeños con daño por zona en juegos de sigilo y acción

### Takeaway
El patrón dominante en sigilo es: **cabeza = derribo instantáneo** (letal o no según el arma), **cuerpo = efecto
retardado o daño parcial**, y **los cascos anulan o reducen el tiro a la cabeza**. En MGSV el dardo rebota en el
casco pero la cara sigue siendo blanco, y el ejército se adapta: casco si abusas de los tiros a la cabeza, letales o
no. El objeto lanzado se clasifica por **tipo** (afilado = letal, romo = deja inconsciente; la moneda solo distrae).
Un cuerpo encontrado, muerto o inconsciente, provoca una búsqueda.

### Cited Findings
- **Dishonored 2:**
  - Un tiro a la cabeza con ballesta probablemente mata al instante; el herido queda aturdido un momento —
    [Prima (guía oficial)](https://primagames.com/eguides/dishonored-2-eguide/weapons-gadgets-and-bonecharms)
    [sin verificar: la web rechaza peticiones automáticas]
  - Los Veteranos con casco necesitan un primer tiro que se lo quite y un segundo que remate —
    [Prima (guía oficial)](https://primagames.com/eguides/dishonored-2-eguide/enemies-of-the-crown)
    [sin verificar: la web rechaza peticiones automáticas]
  - Las máscaras de los Supervisores desvían el virote si les disparas de frente a la cabeza. Los dardos
    somníferos nunca matan, por muchos que se disparen, y no funcionan con los perros de caza (Gravehounds) —
    [Dishonored Wiki, Crossbow (wiki)](https://dishonored.fandom.com/wiki/Crossbow)
    [sin verificar: la web rechaza peticiones automáticas]
  - Un jugador pregunta cómo conseguir dardos que duerman al instante; las respuestas: «tiro a la cabeza = sueño
    instantáneo», y la fórmula del «Combat Sleep Dart» está en la tercera misión —
    [Steam D2 (foro)](https://steamcommunity.com/app/403640/discussions/0/152391246766599943)
    [verificado: https://steamcommunity.com/app/403640/discussions/0/152391246766599943]
- **Metal Gear Solid V:**
  - Apuntar a la cabeza: «un solo impacto debería aturdir o matar». Los aturdidos no duermen hasta el final de la
    misión: tarde o temprano despiertan y pueden registrar la zona o avisar a sus compañeros —
    [Gamepressure (guía)](https://www.gamepressure.com/mgs5thephantompain/ways-to-silently-eliminate-the-enemies/z37b19)
    [verificado: https://www.gamepressure.com/mgs5thephantompain/ways-to-silently-eliminate-the-enemies/z37b19]
  - **Ground Zeroes, según un solo usuario:** en la cabeza, sueño instantáneo; en el cuerpo tarda unos 30 s; con 2
    dardos, unos 10 s; con 3, unos 2 s; con 4, inmediato. El sueño dura 2 min 30 s y un segundo dardo en la cabeza
    de un dormido reinicia el temporizador. Otro usuario del mismo hilo dice que la duración le parece aleatoria —
    [Steam GZ (foro, un usuario)](https://steamcommunity.com/app/311340/discussions/0/610573009256893832)
    [verificado: https://steamcommunity.com/app/311340/discussions/0/610573009256893832]
  - Otro hilo de Phantom Pain mide la duración de los noqueos con cronómetro; para el tranquilizante, un usuario da
    5:00 y otro «unos 7 u 8 minutos». No habla de cuántos dardos hacen falta en el cuerpo —
    [Steam TPP (foro)](https://steamcommunity.com/app/287700/discussions/0/366298942108603900)
    [corregido: https://steamcommunity.com/app/287700/discussions/0/366298942108603900 — el hilo trata de duraciones, no de dardos en el cuerpo]
  - Con casco, solo la cara admite el dardo: el dardo no perfora y rebota en el casco. Otro usuario del mismo hilo
    dice que, sin casco, algunos tiros a la cabeza de cerca necesitaron varios disparos (sin consenso) —
    [Steam TPP (foro)](https://steamcommunity.com/app/287700/discussions/0/2595630410174549993)
    [verificado: https://steamcommunity.com/app/287700/discussions/0/2595630410174549993]
  - **Respuesta del enemigo:** «si sigues disparando a la cabeza, letal o no, acabarán llevando casco». Cada
    adaptación tiene tres niveles (icono blanco, rosa y rojo en el mapa), y las misiones de despliegue las anulan
    por un tiempo —
    [Gamer Guides (guía)](https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty)
    [corregido: https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty — SegmentNext da 404; esta guía lo confirma con tres niveles]. Que lleven casco «algunos
    en niveles bajos y casi todos en niveles altos» —
    [SegmentNext (guía)](https://segmentnext.com/mgsv-phantom-pain-enemies-response-system-defense-vehicles-guide/)
    [sin verificar: la página da 404]
- **Batman Arkham:**
  - En Arkham City, un batarang lanzado desde bastante distancia puede tirar a un enemigo por un borde. No funciona
    con enemigos con armadura —
    [StrategyWiki (wiki)](https://StrategyWiki.org/wiki/Batman:_Arkham_City/Gadgets_and_Batsuit)
    [sin verificar: la web rechaza peticiones automáticas]
  - La Batgarra tira a los matones de las cornisas — [Arkham Wiki (wiki)](https://arkhamcity.fandom.com/wiki/Batclaw)
    [sin verificar: la web rechaza peticiones automáticas]
  - La Carga Eléctrica Remota da una descarga no letal y es especialmente eficaz contra los blindados —
    [Prima (guía oficial Knight)](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-combat)
    [sin verificar: la web rechaza peticiones automáticas]. Una guía de Arkham Knight confirma un caso: un bruto con
    porras eléctricas no se puede atacar sin aturdirlo antes con la Carga Eléctrica Remota
    [verificado: https://www.gamerguides.com/batman-arkham-knight/guide/walkthrough/campaign-walkthrough/arkham-knight-hq]
  - Crítica: el «no letal» de la saga es discutible. Un médico repasa el derribo invertido, los combos largos, el
    bate de béisbol, los interrogatorios, el **batarang eléctrico** (de 50 a 100 mA la parada respiratoria es
    probable), los choques del Batmóvil y su «cohete inmovilizador» —
    [GamesRadar](https://gamesradar.com/how-non-lethal-batman-really-doctor-weighs-arkham-knight)
    [corregido: https://www.gamesradar.com/how-non-lethal-batman-really-doctor-weighs-arkham-knight/ — el artículo no habla de cajas eléctricas ni de lámparas]
- **Hitman:**
  - Los objetos afilados (tijeras, espadas, hachas, destornilladores) matan al lanzarlos. Los romos (periódicos,
    latas, llaves inglesas) dejan inconsciente —
    [Attack of the Fanboy (guía Hitman 2)](https://attackofthefanboy.com/guides/hitman-2-how-to-throw-weapons/)
    [sin verificar: la web rechaza peticiones automáticas]
  - Un hilo de diciembre de 2021 cuenta un fallo: se puede matar a un NPC con objetos no letales que no se pueden
    fijar como objetivo, con una secuencia de botones (clic derecho mantenido, inventario, soltar). Otro usuario lo
    llama «truco que cansará pronto» —
    [Hitman Forum (foro)](https://www.hitmanforum.com/t/custom-contracts-new-elimination-methods/12898)
    [corregido: https://www.hitmanforum.com/t/custom-contracts-new-elimination-methods/12898 — el texto no nombra la moneda ni explica el «fijar un objeto letal y cambiar»; habla de objetos no letales y no fijables]
  - El titular de Kotaku («el arma más letal de Hitman es una moneda») es figurado: habla de la moneda como
    distracción. Las monedas «se lanzan cerca de cualquier NPC y se gira a investigar el ruido»; en la partida del
    autor, el guardaespaldas «recogió mi moneda, volvió a donde debería estar su protegido y decidió que no pasaba
    nada raro» — [Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113)
    [corregido: https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113 — el artículo (2018) no trata de matar con la moneda]
  - Un cuerpo descubierto afecta a la puntuación, a la alerta y a la tensión. Un NPC inconsciente despierta a
    menudo por sí solo o al ser descubierto — [Hitman Wiki, NPC (wiki)](https://hitman.fandom.com/wiki/NPC)
    [sin verificar: la web rechaza peticiones automáticas].
    Un usuario de Hitman 2 lo contradice: no despiertan solos, pero si los encuentran los despiertan y además cuenta
    como «cuerpo encontrado» — [Steam H2 (foro)](https://steamcommunity.com/app/863550/discussions/0/1640919737477498910)
    [verificado: https://steamcommunity.com/app/863550/discussions/0/1640919737477498910].
    Para Hitman 3, una guía dice que «incluso los cuerpos inconscientes despiertan sospechas y provocan una
    búsqueda» [verificado: https://dbltap.com/posts/hitman-3-silent-assassin-requirements-01exd43krjht]
  - En Hitman 3 caben como máximo dos cuerpos por armario o contenedor; los cuerpos a la vista llaman la atención de
    guardias, personal y civiles —
    [Gamepressure (guía)](https://www.gamepressure.com/hitman-iii/bodies-how-to-get-rid-of-them/zee225)
    [verificado: https://www.gamepressure.com/hitman-iii/bodies-how-to-get-rid-of-them/zee225]
- **Assassin's Creed:**
  - AC1: «un solo impacto certero bastaba para matar a cualquier objetivo salvo a los templarios principales» —
    [Access the Animus (wiki)](https://assassinscreedwiki.accesstheanimus.com/wiki/Throwing_Knife)
    [verificado: https://assassinscreedwiki.accesstheanimus.com/wiki/Throwing_Knife]
  - Mirage: el cuchillo «mata al instante con un tiro a la cabeza desde poca distancia»; alcance 18 m, y la mejora
    Extended Range lo aumenta 9 m. También destruye alarmas de los puestos y sacos de polvo (bomba de humo), y Corrode
    Body disuelve el cadáver —
    [GameRiv (guía)](https://gameriv.com/assassins-creed-mirage-throwing-knife-guide/)
    [corregido: https://gameriv.com/assassins-creed-mirage-throwing-knife-guide/ — se añaden las cifras; la guía no dice que en el cuerpo haga «mucho menos daño»]
  - Shadows: un usuario dice que, si no se ve la cabeza, la mejora de lanzar el kunai al enemigo más cercano da en
    el cuerpo y no mata. El soporte de Ubisoft responde en el hilo que el tiro al cuerpo en vez de a la cabeza «creo
    que es intencionado» —
    [Steam AC Shadows (foro)](https://steamcommunity.com/app/3159330/discussions/1/800059664762977372)
    [verificado: https://steamcommunity.com/app/3159330/discussions/1/800059664762977372]
- **Assassin's Creed IV: Black Flag** (combate de referencia del director):
  - La cerbatana es silenciosa. Los dardos somníferos duermen al enemigo un rato; los de furia hacen que ataque a
    cualquiera; el dardo de cuerda arrastra o cuelga enemigos —
    [Prima (guía oficial)](https://primagames.com/eguides/assassins-creed-iv-black-flag-eguide/reference-analysis/tools)
    [sin verificar: la web rechaza peticiones automáticas]
  - Las mejoras Sleep Dart I y II **alargan** el sueño 20 y 40 s. Esas mejoras se fabrican con pieles y huesos de
    caza (Black Jaguar Pelt, Great White Shark Bone) —
    [GamerGuides (guía)](https://www.gamerguides.com/assassins-creed-iv-black-flag/guide/miscellaneous-side-activities/crafting-and-upgrades/crafting-equipment-upgrades)
    [corregido: https://www.gamerguides.com/assassins-creed-iv-black-flag/guide/miscellaneous-side-activities/crafting-and-upgrades/crafting-equipment-upgrades — lo que se fabrica con piezas de caza son las mejoras, no los dardos]
- **Ghost of Tsushima, kunai:**
  - El kunai es «una pequeña hoja que se lanza rápido a los enemigos cercanos y los hace trastabillar»
    [verificado: https://ghostoftsushima.wiki.fextralife.com/Kunai].
  - **Serrated Blades** (requisito: Hidden Blade): «los kunai hacen el doble de daño»
    [verificado: https://ghostoftsushima.wiki.fextralife.com/Serrated+Blades].
  - Que Hidden Blade añada un kunai más por lanzamiento, que pueda matar a los débiles y que el Amuleto de Ventaja dé
    +20 % [sin verificar: la wiki solo dice que el kunai da acceso a Hidden Blade, y la guía de HyperX no respondió].
  [Fextralife (wiki)](https://ghostoftsushima.wiki.fextralife.com/Kunai);
  [Fextralife, Serrated Blades (wiki)](https://ghostoftsushima.wiki.fextralife.com/Serrated+Blades);
  [HyperX (guía)](https://blog.hyperx.com/article/10567/all-ghost-weapons-and-upgrades-in-ghost-of-tsushima)
- **Sniper Elite 4:** el tiro a la cabeza es el que más puntúa y siempre derriba al instante. Un arma sin potencia
  para perforar el casco aturde y lo hace saltar — [TV Tropes (wiki)](https://tvtropes.org/pmwiki/pmwiki.php/Videogame/SniperElite4)
  [sin verificar: la web rechaza peticiones automáticas]
- **Multiplicadores típicos por zona (shooters, como referencia numérica):**
  - CS:GO: cabeza ×4, estómago ×1,25, pecho y brazos ×1, piernas ×0,75; el chaleco y el casco cambian el
    resultado — [GamersDecide (guía)](https://gamersdecide.com/articles/csgo-weapons-damage-chart)
    [verificado: https://www.gamersdecide.com/articles/csgo-weapons-damage-chart]
  - Call of Duty: cabeza o casco ×1,5 en muchas armas, el torso por debajo y los miembros menos aún (varía por arma
    y por juego) — [Call of Duty Wiki (wiki)](https://callofduty.fandom.com/wiki/Damage_Multiplier)
    [sin verificar: la web rechaza peticiones automáticas]

### Inferences
- **Propuesta inicial para la moneda de Mistborn.** Sintetiza los referentes; ningún juego la usa así, y el director
  decide.
  - **Cabeza sin casco = muerte** (como AC1 y Mirage, verificados; Dishonored y Sniper Elite, sin verificar).
  - **Cabeza con casco de metal = el casco salta y el guardia queda aturdido**, sin muerte (Dishonored Veteranos y
    Sniper Elite, los dos sin verificar; el dardo que rebota en el casco de MGSV sí está verificado). Una segunda
    moneda sí mata.
  - **Torso = daño y trastabillar** (Ghost of Tsushima, verificado). Se necesitan varias monedas: el ×1 de CS.
  - **Piernas = cae al suelo** (inFAMOUS: piernas = Karma Bueno). **Mano o brazo armado = suelta el arma** (cierra el
    desarme pendiente de S-AC-07).
- **Coherencia con Acero.** El casco de metal es a la vez armadura contra la moneda y **objetivo de Empujar**. Las
  dos mecánicas se refuerzan sin solaparse: si empujas el casco antes, la moneda queda libre para la cabeza.
- **Respuesta del enemigo al estilo MGSV.** Si el jugador mata mucho con monedas a la cabeza, aparecen más guardias
  con casco. Es un contrapeso diegético, coherente con el sigilo. MGSV lo hace en tres niveles visibles en el mapa y
  da al jugador una forma de anularlo por un tiempo.
- **Tipos de lanzamiento.** Hitman separa «objeto que distrae» de «objeto que hiere» por tipo. En Mistborn la misma
  moneda hace las dos cosas según el gesto: **lanzar suave** (distraer y hacer ruido) frente a **Shift + clic
  izquierdo** (disparo con Acero). Hay que comprobar que la distracción no choca con otro control (ver
  `05_CONTROLES.md`).
- **Cuerpos y alarma.** Los referentes coinciden en que un cuerpo encontrado provoca alerta o búsqueda. La regla del
  director (un cadáver encontrado da la alarma) es estándar. Falta decidir si un **inconsciente** encontrado también
  la da (Hitman 3 dice que provoca una búsqueda).
- **Lámparas.** Ningún referente de esta nota documenta una regla de daño para romper luces con proyectiles. Ver la
  nota de sigilo (`sigilo_proyectiles.md`): Mark of the Ninja y Chaos Theory sí tienen fuentes sobre romper luces.

### Gaps
- No se encontraron multiplicadores numéricos oficiales para Dishonored, MGSV, Assassin's Creed ni Sniper Elite.
  Solo hay reglas cualitativas («cabeza = instantáneo»).
- Los tiempos de los tranquilizantes de MGSV vienen de usuarios de foro y no coinciden entre sí (5:00 frente a
  7–8 min); no hay consenso.
- Batman: no se encontró si el batarang aturde más o menos según dónde impacta.
- **Borrado:** «en Dishonored 1, un dardo somnífero en la cabeza tenía una probabilidad de matar». La única fuente
  citada ([hilo de Steam](https://steamcommunity.com/app/205100/discussions/0/133262738418551375)) trata del duelo
  con Lord Shaw (dormirlo con un dardo no cuenta como muerte) y no dice nada de una probabilidad de matar.
- Sin verificar por bloqueo (403): todo lo de Prima (Dishonored 2, Arkham Knight, Black Flag), las wikis de fandom
  (Dishonored, Arkham, Hitman, Call of Duty), StrategyWiki, TV Tropes (Sniper Elite 4) y Attack of the Fanboy
  (objetos afilados y romos en Hitman 2). Los datos de cascos de Dishonored y Sniper Elite, que sostienen la
  propuesta del casco que salta, están entre ellos.

## 6. Cómo hacer que empujar sea útil sin dominar el combate

### Takeaway
Todos los referentes combinan cuatro frenos:
1. **Coste o recurso:** barra de Fuerza que se recupera atacando; munición de monedas.
2. **Clases resistentes con razón visible:** armadura, «complexión robusta», botas magnetizadas (esta última sin
   verificar).
3. **Puertas por estado o mejora:** solo con el enemigo debilitado (Control); solo tras Unrelenting Pull (Survivor).
4. **Contadores del enemigo:** escudos, cascos, más cascos si abusas.
El entorno (bordes, peligros) multiplica el valor del empujón sin que haga falta subir su fuerza.

### Cited Findings
- **Coste que se recupera luchando:** la barra de Fuerza se gasta con los poderes y se recupera atacando —
  [Manual de EA (oficial)](https://ea.com/able/resources/star-wars/jedi-fallen-order/ps4/text-manual)
  [verificado: https://ea.com/able/resources/star-wars/jedi-fallen-order/ps4/text-manual]. La reseña de GamesRadar
  lo describe como freno deliberado para que el sable siga siendo el centro
  [verificado: https://www.gamesradar.com/star-wars-jedi-fallen-order-review/]
- **Clases resistentes:**
  - Purge Troopers de bastón y de martillo, y Purge Trooper Commander, en Fallen Order —
    [Android Central (guía)](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order)
    [corregido: https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order — los Rocket Troopers no están en la lista de resistentes]
  - Purge Trooper con botas magnetizadas en TFU —
    [TFU Wiki (wiki)](https://theforceunleashed.fandom.com/wiki/Purge_trooper)
    [sin verificar: la web rechaza peticiones automáticas]
  - Enemigos fuertes que resisten la telequinesis en Psi-Ops —
    [Wikipedia](https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy)
    [corregido: https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy — la fuente leída es Wikipedia (que cita un avance de GameSpot), no la reseña de GameSpot, que rechaza peticiones automáticas]
  - El batarang no afecta a los blindados —
    [StrategyWiki (wiki)](https://StrategyWiki.org/wiki/Batman:_Arkham_City/Gadgets_and_Batsuit)
    [sin verificar: la web rechaza peticiones automáticas]
- **Puertas por estado o mejora:**
  - Lanzar enemigos solo si están debilitados —
    [Gamepressure (guía)](https://www.gamepressure.com/control/character-development/z0c607)
    [corregido: https://www.gamepressure.com/control/character-development/z0c607 — la wiki de Control rechaza peticiones automáticas; esta guía lo confirma];
    Dominar solo con poca vida
    [verificado: https://www.pcgamer.com/control-abilities-mods-skill-tree-levitate/]
  - Unrelenting Pull para los grandes —
    [mp1st (lista de habilidades)](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed)
    [corregido: https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers — PCGamesN no lo menciona; lo confirma mp1st]
  - Tope de 250 de masa de la pistola de gravedad —
    [código de Source SDK 2013 (Valve)](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp)
    [verificado: https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp]
- **Contadores del enemigo:**
  - Escudo de energía frontal del Heavy Stormtrooper —
    [Android Central (guía)](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order)
    [verificado: https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order]
  - Escudos de escombros en Control —
    [Control Wiki, Enemigos (wiki)](https://control.fandom.com/wiki/Enemies)
    [sin verificar: la web rechaza peticiones automáticas]
  - Máscaras de los Supervisores y cascos de los Veteranos en Dishonored —
    [Dishonored Wiki (wiki)](https://dishonored.fandom.com/wiki/Crossbow);
    [Prima (guía)](https://primagames.com/eguides/dishonored-2-eguide/enemies-of-the-crown)
    [sin verificar: las dos webs rechazan peticiones automáticas]
  - Más cascos si abusas de los tiros a la cabeza en MGSV —
    [Gamer Guides (guía)](https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty)
    [corregido: https://segmentnext.com/mgsv-phantom-pain-enemies-response-system-defense-vehicles-guide/ — SegmentNext da 404; lo confirma Gamer Guides]
- **El entorno multiplica:**
  - Empujar por un borde saca a cualquiera del combate en Fallen Order —
    [TechRadar (guía)](https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master)
    [verificado: https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master]
  - El batarang tira por bordes a distancia —
    [StrategyWiki (wiki)](https://StrategyWiki.org/wiki/Batman:_Arkham_City/Gadgets_and_Batsuit)
    [sin verificar: la web rechaza peticiones automáticas]
  - La Batgarra tira de las cornisas — [Arkham Wiki (wiki)](https://arkhamcity.fandom.com/wiki/Batclaw)
    [sin verificar: la web rechaza peticiones automáticas]
- **Riesgo inverso (poder demasiado tímido):** «la Fuerza a menudo se siente contenida, casi tímida» —
  [G2A (reseña)](https://www.g2a.com/news/reviews/star-wars-jedi-fallen-order-a-review-sort-of/)
  [sin verificar: la web rechaza peticiones automáticas].
  Y al revés: TFU tuvo que rebajar la IA de los soldados porque anulaban los poderes —
  [CGW](https://www.cgw.com/Publications/CGW/2008/Volume-31-Issue-9-Sept-2008-/Force-To-Be-Reckoned-With.aspx)
  [sin verificar: la web rechaza peticiones automáticas].
  Un jugador de Fallen Order se queja de lo contrario: Empujar le parece demasiado fuerte porque tira por un borde a
  un minijefe con una tecla —
  [Steam (foro, un hilo)](https://steamcommunity.com/app/1172380/discussions/0/1657817111845971378)
  [verificado: https://steamcommunity.com/app/1172380/discussions/0/1657817111845971378]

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
  razón visible: armadura, complexión (y botas, sin verificar). Lo coherente con S-AC-02 es mostrar el estado
  **antes** de pulsar (la flecha «te moverás tú»). Así nunca parece un fallo. La frase «no puedo con él» llega
  después, como refuerzo.
- **Bordes y minijefes.** La queja de Steam (tirar a un minijefe por un borde con una tecla) avisa de que el
  multiplicador de entorno también necesita límite: en Mistborn, los guardias importantes no deberían patrullar
  pegados a un borde sin protección.

### Tabla resumen por juego

| Juego | Reglas del empujón/tirón sobre enemigos | Regla del enemigo pesado | Modelo de daño del proyectil | Elogios / críticas de reseñas |
|---|---|---|---|---|
| Jedi: Fallen Order | Soldado normal: tumbado o tirado por un borde; ragdoll con motores que pasa a caída libre al chocar con paredes ([GDC](https://www.gdcvault.com/play/1026848/Physical-Animation-in-Star-Wars), [Game Developer](https://www.gamedeveloper.com/programming/leveraging-physical-animation-to-sell-force-powers-in-i-jedi-fallen-order-i-), [TechRadar](https://www.techradar.com/how-to/star-wars-jedi-fallen-order-five-tips-to-becoming-the-ultimate-jedi-master)) | Purge Trooper (bastón, martillo, Commander) resiste; Heavy con escudo frontal ([Android Central, guía](https://www.androidcentral.com/guide-all-imperial-enemies-star-wars-jedi-fallen-order)). Los Rocket Troopers **no** figuran como resistentes | Disparos desviados con parada; sin zonas documentadas | + combinar poderes; la barra de Fuerza limita a propósito ([GamesRadar](https://gamesradar.com/star-wars-jedi-fallen-order-review)); − menos poderes que Jedi Outcast ([bit-tech](https://bit-tech.net/reviews/gaming/pc/star-wars-jedi-fallen-order-review/1/)); «Fuerza tímida» ([G2A](https://www.g2a.com/news/reviews/star-wars-jedi-fallen-order-a-review-sort-of/), sin verificar) |
| Jedi: Survivor | Tirar trae al enemigo al sable ([PCGamesN](https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers)); Twin Pull; Parry Push; Redirected Strength obliga al enemigo atraído a disparar su arma ([mp1st](https://mp1st.com/news/star-wars-jedi-survivor-complete-force-abilities-stances-and-skill-trees-revealed)) | Unrelenting Pull (3 SP) afecta a los más grandes y resistentes; Howling Push (2 SP): más radio y más efecto (su efecto sobre los grandes, sin verificar) | No documentado | Sin datos de reseñas en esta búsqueda |
| The Force Unleashed 1/2 | Euphoria: soldados que se retuercen, se protegen la cabeza y se agarran a objetos ([PS Blog](https://blog.playstation.com/2008/09/09/star-wars-the-force-unleashed-on-playstation-platforms-next-week/)) y entre ellos ([Tom's Hardware](https://www.tomshardware.com/uk/picturestory/361-star-wars-the-force-unleashed.html)); TFU2: agarre a 2 objetivos en Rango II y a 3 en Rango III ([Gamepressure](https://www.gamepressure.com/starwarstheforceunleashedii/powers/zc272a)) | Purge Trooper: cuerpo pesado + botas magnetizadas = inmune a la telequinesis ([wiki](https://theforceunleashed.fandom.com/wiki/Purge_trooper), sin verificar) | No aplica | Inercia del objeto pesado ([PC Invasion](https://www.pcinvasion.com/?p=11615), sin verificar); IA rebajada ([CGW](https://www.cgw.com/Publications/CGW/2008/Volume-31-Issue-9-Sept-2008-/Force-To-Be-Reckoned-With.aspx), sin verificar) |
| Control | Lanzar objetos o trozos de pared; enemigos solo debilitados tras mejora ([Gamepressure](https://www.gamepressure.com/control/character-development/z0c607)); Dominar con poca vida ([PC Gamer](https://www.pcgamer.com/control-abilities-mods-skill-tree-levitate/)) | Pesados: solo con la segunda mejora y debilitados | El daño lo hace el objeto lanzado (+25 % a +75 % por nivel); devolver granadas con Launch Explosives | + Lanzar «hizo encajar» el prototipo ([GamesRadar, desarrollador](https://www.gamesradar.com/we-created-something-exceptional-remedy-reflects-on-control-our-2019-game-of-the-year)); + no exige puntería fina ([PC Gamer](https://www.pcgamer.com/control-gameplay-telekinesis/)) |
| Half-Life 2 | Coger y lanzar objetos; el disparo primario empuja lo que no puede levantar | Tope duro de 250 (`physcannon_maxmass`) y 35 para el jugador a mano ([código de Valve](https://github.com/ValveSoftware/source-sdk-2013/blob/master/src/game/server/hl2/weapon_physcannon.cpp)) | El daño escala con la masa del objeto ([blog, fiabilidad baja](https://gamertagmythras.com/blog/half-life-2/half-life-2-gravity-gun-guide)) | No se buscaron reseñas |
| Psi-Ops | Telequinesis sobre cajas, barriles y personas ([Wikipedia](https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy)) | Enemigos más fuertes resisten ([Wikipedia](https://en.wikipedia.org/wiki/Psi-Ops:_The_Mindgate_Conspiracy), que cita un avance de GameSpot) | Objeto o enemigo lanzado | + la telequinesis, la habilidad más importante según la crítica; − controles algo flojos (sin verificar) |
| Prey (2017) | Kinetic Blast: área que daña y empuja | Sin regla de peso documentada | Hasta 70 de daño en 5 m, que suben con las mejoras ([Bethesda](https://bethesda.net/en-AU/news/prey-powers-guide-and-video)); 50–100 en 5–7 m según la [wiki](https://prey.fandom.com/wiki/Kinetic_Blast), sin verificar | − combate flojo al principio, Mimics molestos ([PC Gamer](https://www.pcgamer.com/prey-review/)) |
| BioShock | Telequinesis; atrapar granadas y devolverlas ([GamesRadar](https://www.gamesradar.com/bioshock-plasmid-guide/)); cohetes del Rumbler (sin verificar) | Sin regla documentada | Objeto lanzado o explosivo devuelto | Sin datos de reseñas |
| inFAMOUS Second Son | Sin datos sobre empujar | — | Piernas = Karma Bueno ([GamerGuides](https://www.gamerguides.com/infamous-second-son/guide/extras/trophies/trophy-guide-part-2)); punto débil azul = reducir, rojo = ejecutar ([GameRevolution](https://www.gamerevolution.com/?p=65656), sin verificar) | Sin datos de reseñas |
| Dishonored 1/2 | — | Veterano con casco: primer tiro quita el casco; Supervisor: la máscara desvía (sin verificar) | Cabeza con dardo = sueño instantáneo ([Steam](https://steamcommunity.com/app/403640/discussions/0/152391246766599943)); ballesta a la cabeza ≈ muerte ([Prima](https://primagames.com/eguides/dishonored-2-eguide/weapons-gadgets-and-bonecharms), sin verificar) | Sin datos de reseñas |
| MGSV | — | Casco: el dardo rebota, solo la cara lo admite ([Steam](https://steamcommunity.com/app/287700/discussions/0/2595630410174549993)); cascos si abusas de los tiros a la cabeza, en tres niveles ([Gamer Guides](https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty)) | Cabeza = sueño instantáneo; cuerpo = retardado (~30 s según un usuario de foro) | Sin datos de reseñas |
| Batman Arkham | Batarang a distancia tira por bordes; Batgarra tira de las cornisas (sin verificar) | El batarang no afecta a los blindados (sin verificar); bruto con porras que hay que aturdir con la Carga Eléctrica ([Gamer Guides](https://www.gamerguides.com/batman-arkham-knight/guide/walkthrough/campaign-walkthrough/arkham-knight-hq)) | Aturdir, no matar | − el «no letal» es discutible, sobre todo el batarang eléctrico ([GamesRadar](https://gamesradar.com/how-non-lethal-batman-really-doctor-weighs-arkham-knight)) |
| Hitman | — | — | Afilado = letal, romo = inconsciente ([guía](https://attackofthefanboy.com/guides/hitman-2-how-to-throw-weapons/), sin verificar); moneda = señuelo que el guardia recoge ([Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113)); cuerpo encontrado, incluso inconsciente = búsqueda ([DBLTAP](https://dbltap.com/posts/hitman-3-silent-assassin-requirements-01exd43krjht)) | Sin datos de reseñas |
| Assassin's Creed (1, IV, Mirage, Shadows) | Dardo de cuerda arrastra o cuelga (IV, sin verificar) | Templarios principales inmunes al cuchillo (AC1) ([Access the Animus](https://assassinscreedwiki.accesstheanimus.com/wiki/Throwing_Knife)) | Cabeza de cerca = muerte, alcance 18 m (+9 m con mejora) (Mirage, [GameRiv](https://gameriv.com/assassins-creed-mirage-throwing-knife-guide/)); sueño +20/+40 s con mejoras (IV) | Sin datos de reseñas |
| Ghost of Tsushima | — | — | Kunai = hacer trastabillar; ×2 daño con Serrated Blades ([Fextralife](https://ghostoftsushima.wiki.fextralife.com/Kunai)) | Sin datos de reseñas |
| Sniper Elite 4 | — | El casco hace saltar la bala y aturde si el arma no tiene potencia (sin verificar) | Cabeza = derribo garantizado ([TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Videogame/SniperElite4), sin verificar) | Sin datos de reseñas |
| CS:GO / CoD (solo números) | — | La armadura reduce | Cabeza ×4, estómago ×1,25, pecho ×1, piernas ×0,75 (CS:GO, [GamersDecide](https://gamersdecide.com/articles/csgo-weapons-damage-chart)); cabeza ×1,5 (CoD, varía, sin verificar) | — |

### Gaps
- No se encontraron cooldowns numéricos de Empujar en ningún referente, solo costes de barra sin cifras.
- No hay entrevistas que hablen de equilibrar el empujón frente al combate cuerpo a cuerpo. Solo se encontró la de
  Control sobre Lanzar (Kasurinen), y sin números.
- **Correcciones hechas en esta revisión:** los Rocket Troopers no figuran como resistentes a la Fuerza; Redirected
  Strength dispara el arma del enemigo (no se dice que contra sus aliados); la frase del peso en Euphoria es de Tom's
  Hardware, no de GamesRadar; PCGamesN no da cifras del Kinetic Blast; el «dardo de Dishonored 1 que puede matar» se
  borró porque su fuente no lo dice.
- Lo que sigue sin verificar es casi todo de webs que rechazan peticiones automáticas (fandom, Prima, GameSpot,
  Twinfinite, GameRevolution, GameSkinny, Giant Bomb, TV Tropes, StrategyWiki, EA Forums, CGW, PC Invasion, G2A) o de
  game8.co, que no devuelve contenido. Para cerrarlo haría falta leer esas páginas a mano o buscar otra fuente.
