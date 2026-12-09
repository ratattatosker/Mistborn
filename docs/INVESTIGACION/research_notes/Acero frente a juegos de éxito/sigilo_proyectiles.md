# Acero al servicio del sigilo: distracciones, luces, matar o no, cadáveres y altura en juegos de sigilo de éxito

Notas de investigación para `01_ACERO.md`. Amplían la biblia (`docs/BIBLIA/03_REFERENCIAS.md`) sin repetirla: R17 (modo detective demasiado fuerte), R24 (visión nocturna), R25 (modo escucha), R29 (multitudes de Unity) y R30 (sigilo social de Hitman) ya están allí y solo se citan por código.

**Método y límite importante.** En esta sesión la red bloqueó la descarga de páginas completas (no resuelven `pcgamer.com`, `gamedeveloper.com` ni `gamerguides.com`). Todo lo que sigue viene de **los resúmenes del buscador** sobre las páginas citadas, no de leerlas enteras. Cada hallazgo lleva su URL y el tipo de fuente: [Entrevista], [GDC], [Prensa], [Reseña], [Wiki], [Guía] o [Foro]. Cuando el buscador agrupó varias fuentes sin decir cuál dice qué, se citan juntas y se indica. **Antes de pasar un número a la biblia, conviene abrir la página.** Para eso hay que permitir esos dominios en la red de la sesión.

Contexto del juego (de `PASS_21_GUARDIAS_SIGILO.md` y `00_DECISIONES.md`): la moneda que choca ya suena entre 8 y 20 m según la velocidad. Una moneda rápida aturde entre 1,2 y 3 s. Un ruido solo nunca pasa de 0,85 de detección. Los guardias no trepan: si estás a más de 2,5 m se quedan mirando. La alarma es un sonido real de 42 m. Decisiones del director: la moneda puede matar, un cadáver encontrado da la alarma, la moneda rompe lámparas y posarse en farolas y aleros es un verbo central.

## Dishonored 1 y 2 (Arkane): Caos, cadáveres, distracciones y altura

### Conclusión
El Caos de Dishonored cuenta muertes, cadáveres encontrados y alarmas, y cambia el mundo (más ratas, finales más oscuros), no la partida inmediata. La altura es la principal forma de esconderse: según el consenso de los jugadores, los guardias casi nunca miran hacia arriba, y eso hace las veces de las sombras de Thief.

### Hallazgos con fuente
- **Cómo sube el Caos (D1).** Sube en pasos de 6. Cada bloque de cinco alarmas y cada bloque de cinco cadáveres descubiertos suma 6. El umbral de Caos alto en el primer juego es 390. [Wiki] — [Dishonored Wiki: Chaos](https://dishonored.fandom.com/wiki/Chaos). El propio buscador avisa de que las fuentes no coinciden del todo en cuántos cadáveres o alarmas hacen falta. La regla de «cada cinco» es la más concreta, pero es de una wiki de aficionados.
- **Lo que dijeron los desarrolladores**, en el foro oficial y recogido por PC Gamer:
  - matar a los lobos (Wolfhounds) no cuenta para el Caos;
  - los lobos sí pueden detectarte y descubrir cadáveres;
  - el cadáver de un lobo cuenta como «cadáver encontrado».

  [Prensa, cita de un post oficial] — [PC Gamer](https://www.pcgamer.com/dishonored-chaos-guide-stealth-no-detection-explanation)
- **Esconder cuerpos.** Una guía recomienda contenedores, sitios altos o rincones oscuros. Si dejas un cuerpo a la vista, los guardias lo encuentran, dan la alarma y empiezan a investigar, y el Caos sube. [Guía] — [CyberPost](https://cyberpost.co/?p=318259)
- **Cuerpos inconscientes y ratas (D2).** Las fuentes no coinciden.
  - La wiki dice que si las ratas que aparecen solas se comen a alguien inconsciente, cuenta como muerte tuya; si son ratas que ya estaban en el mapa, no cuenta.
  - En Steam, unos jugadores dicen haberlo probado y sacar el logro de «manos limpias», y otro lo niega.

  [Wiki] — [Dishonored Wiki](https://dishonored.fandom.com/wiki/File:Rats.png); [Foro, sin consenso] — [Steam](https://steamcommunity.com/app/403640/discussions/0/3032599880801417936)
- **Por qué el Caos alto se nota.** Harvey Smith explicó que con Caos alto hay más grupos de ratas en el mundo y que los finales cambian según las decisiones. También que en la secuela reajustaron el peso de cada personaje después de que la crítica dijera que el Caos bajo era demasiado fácil de conseguir. [Entrevista; el buscador no aclaró cuál de las dos dice cada cosa] — [PC Gamer](https://pcgamer.com/harvey-smith-talks-chaos-open-worlds-and-the-differences-between-dishonored-2-and-prey) · [Inverse](https://www.inverse.com/article/21284-dishonored-2-harvey-smith-interview)
- **La altura como escondite.**
  - Una reseña larga dice que la verticalidad cumple la función que tenían las sombras en Thief: en cuanto estás por encima de las cabezas de los enemigos, no te ven.
  - La misma reseña dice que asomarse desde una esquina no te delata mientras el cuerpo siga tras la cobertura.

  [Reseña de comunidad] — [RPG Codex](https://rpgcodex.net/content.php?id=8587)
- **Lo que dicen los jugadores.**
  - En Dishonored 2 los sitios altos son una ventaja «porque los guardias no miran arriba».
  - El sigilo no te hace invisible: solo cuesta más verte.
  - Los guardias te oyen a través de techos y suelos.

  [Foro, consenso de varios hilos] — [Steam D2](https://steamcommunity.com/app/403640/discussions/0/217691032444885374)
- **Sombras.** En D1 importan menos que tener una cobertura o estar a otra altura. De pie te ven desde mucho más lejos y te oyen al moverte. Agachado te pueden ver de cerca, pero te mueves casi sin ruido. [Foro, consenso] — [Steam 1](https://steamcommunity.com/app/205100/discussions/0/617321352242451759/) · [Steam 2](https://steamcommunity.com/app/205100/discussions/0/152392549354586753/)
- **Detección rápida.** Algunos jugadores de D2 dicen que los detectan casi al instante, en un segundo más o menos. [Foro, anecdótico] — [Escapist](https://forums.escapistmagazine.com/threads/stop-detecting-me-dishonored-help.141305/)

### Inferencias
- El Caos funciona como **consecuencia a medio plazo con un umbral**: no castiga cada muerte en el momento. Para Mistborn, que «un cadáver encontrado da la alarma» es la consecuencia inmediata. Un contador al estilo del Caos (cadáveres encontrados y alarmas por zona o noche) podría ser la consecuencia a medio plazo, por ejemplo más patrullas o más faroles encendidos al día siguiente. Se puede dejar para el sistema de progresión.
- La polémica de las ratas avisa de algo: **si el juego cuenta muertes o cadáveres, el jugador tiene que poder ver qué contó y por qué.**
- Lo de que «los guardias no miran arriba» es el mismo riesgo que tiene hoy Mistborn, donde por encima de 2,5 m el guardia se queda mirando. Funciona como escondite, pero sin un contrapeso convierte la altura en un lugar siempre seguro (ver Batman).

### Lagunas
- No encontré fuentes sobre las **distracciones** de Dishonored (lanzar botellas u objetos): ni radio, ni reacción, ni límites.
- No hay cifras oficiales de vista o altura de detección. El post oficial que resume PC Gamer no se pudo leer entero.
- Blink y Far Reach ya están en R05. No encontré nada nuevo sobre cómo reaccionan los guardias a un teletransporte visto.

## Batman Arkham (modo depredador): gárgolas, miedo y cómo las secuelas castigan quedarse posado

### Conclusión
En Asylum las gárgolas eran el escondite casi absoluto y los enemigos se ponían cada vez más nerviosos. Cada secuela añadió contramedidas contra quedarse posado: gafas térmicas e inhibidores (City), y médicos que reaniman, inhibidores del modo detective, minas y enemigos «más atentos a tus trucos» (Knight). La lección es que **posarse debe tener respuesta**, no estar prohibido.

### Hallazgos con fuente
- **Asylum.** Muchas zonas tienen gárgolas de piedra en alto. Batman sube con el gancho, ve la zona desde arriba y desde ahí planea para atacar o se cuelga boca abajo para atrapar a un enemigo. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Batman:_Arkham_Asylum)
- **Asylum.** El modo detective muestra el ritmo cardiaco y el estado de ánimo de cada enemigo (tranquilo, nervioso…) para medir la amenaza antes de actuar. [Prensa, avance] — [GamesRadar](https://gamesradar.com/batman-arkham-asylum-hands-on/2)
- **Asylum.** El depredador usa el monitor de ritmo cardiaco y hace que los enemigos se vuelvan «cada vez más frenéticos» a medida que los cazas. [Prensa] — [Epic Games Store](https://store.epicgames.com/news/the-verbs-and-villains-that-shape-rocksteady-s-batman-arkham-asylum)
- **City: gafas térmicas.**
  - Los matones con gafas térmicas te ven escondido en una gárgola. Hay una mejora que lo anula, pero llega tarde, así que hay que ir rápido de gárgola en gárgola.
  - En la dificultad máxima, las gafas también inutilizan el humo de las granadas y de los extintores rotos.

  [Wiki/guía] — [Arkham City Wiki: Wonder City](https://arkhamcity.fandom.com/wiki/Walkthrough:Wonder_City)
- **City: derribos con humo.** Se puede derribar dentro del humo a un enemigo con gafas térmicas, pero solo si eres rápido: si le das más de un segundo, enciende las gafas y el derribo falla. [Foro, anecdótico] — [Steam](https://steamcommunity.com/app/200260/discussions/0/4030223998577020120/)
- **City: inhibidor.** Un enemigo con inhibidor deja el modo detective casi inútil. Las guías aconsejan eliminarlo el primero. [Wiki/guía] — [Arkham City Wiki: The Museum](https://arkhamcity.fandom.com/wiki/Walkthrough:The_Museum)
- **Knight: enemigos más atentos.** En los juegos anteriores los enemigos se quedaban desconcertados en cuanto Batman subía a la gárgola más cercana. En Knight están «mucho más atentos a tus trucos». [Guía] — [Gamer Guides](https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences)
- **Knight: médicos.** Los médicos protegen a otros enemigos con campos eléctricos y reaniman a los inconscientes. [Enciclopedia] — [Wikipedia](https://en.wikipedia.com/wiki/Arkham_Knight). En el reto «Revive and Shine», el médico reanima a cualquier aliado inconsciente que encuentre. [Guía] — [Prima](https://primagames.com/eguides/batman-arkham-knight-eguide/ar-challenges/predator-challenges/13-revive-and-shine)
- **Knight: otras amenazas.** Entre los enemigos de algunos retos hay inhibidores del modo detective y minas. [Guía; el buscador lo atribuyó a TrueAchievements sin dejar claro qué página] — [TrueAchievements](https://www.trueachievements.com/game/Batman-Arkham-Knight/walkthrough/19)
- **Knight: derribo múltiple por miedo.** Una táctica de guía:
  1. cuelgas a un enemigo desde una percha;
  2. te mueves durante el «pánico inicial» del grupo;
  3. vuelves arriba y caes con un derribo múltiple por miedo para eliminar más o menos a la mitad.

  Un derribo silencioso recarga ese derribo, y no funciona contra los brutos. [Guía] — [Prima: combate](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-combat) · [Gamer Guides: Arkham Knight HQ](https://www.gamerguides.com/batman-arkham-knight/guide/walkthrough/campaign-walkthrough/arkham-knight-hq)
- **Knight: imitar la voz.** El sintetizador de voz permite dar órdenes a los enemigos para llevarlos a la ruta de otro. Junto con el disruptor sirve para poner trampas, por ejemplo en cajas de armas. [Guía] — [Gamer Guides](https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences)

### Inferencias
- **Escalera de contramedidas** para posarse en Mistborn, sin prohibirlo:
  - (a) Un guardia que encuentra un cadáver registra **también hacia arriba**: farolas y aleros cercanos.
  - (b) Más adelante, guardias con farol de mano o ballesta en las zonas importantes, que cumplen el papel de las gafas térmicas.
  - (c) Un tipo de enemigo «médico» que despierta a los aturdidos. Encaja con que el aturdimiento por moneda dure 1,2–3 s.
- El nerviosismo creciente de Asylum se puede pasar a los guardias: cuantos más compañeros caídos o desaparecidos, más nerviosos están. Por ejemplo, patrullas de dos o más alarmas. Encaja con la alarma real de 42 m que ya existe.
- El derribo múltiple por miedo y su recarga con un derribo silencioso muestran una forma de **dosificar un poder fuerte con acciones de sigilo**. Pensar en una ráfaga de varias monedas que se recargue con cada eliminación silenciosa podría servir, pero no hay fuente que lo apoye para Mistborn: es idea propia.

### Lagunas
- No encontré fuente de que en ningún Arkham **se pongan trampas en las gárgolas o se derriben a tiros**: no se puede afirmar.
- Sin cifras del derribo múltiple por miedo (cuántos enemigos, cuánto tarda en recargarse).
- Sin fuente sobre qué hacen exactamente los enemigos al encontrar a un compañero inconsciente en Asylum o City (gritos, búsqueda).

## Mark of the Ninja (Klei): luz binaria, sonido visible y reglas de transparencia

### Conclusión
Mark of the Ninja hace que el jugador vea el sistema por dentro. La luz es binaria y el sonido se dibuja como un anillo cuyo diámetro es su alcance. Un guardia que esté dentro del anillo lo oye y va a mirar. Nels Anderson resumió el diseño en cinco «herejías»; la primera es la transparencia: el guardia solo cambia de conducta con una señal visible.

### Hallazgos con fuente
- «A diferencia de la mayoría de juegos de sigilo, con su medidor de visibilidad, en Mark of the Ninja la luz y la oscuridad son totalmente binarias». El objetivo es permitir el «juego intencionado». [Prensa, cita de Nels Anderson] — [PC Gamer](https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/) · [Game Developer](https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules)
- **Las cinco reglas**, según los resúmenes de prensa y una wiki de aficionados:
  1. sigilo transparente;
  2. lógica del juego transparente: el guardia solo cambia con una señal visible de que se ha dado cuenta;
  3. depender poco de la habilidad con los mandos;
  4. consecuencias limitadas al fallar, con puntos de control frecuentes, porque repetir un tramo lento de sigilo aburre;
  5. niveles menos abiertos: lo probaron, pero en 2D costaba hacerse un mapa mental.

  Las fuentes no coinciden del todo en cómo se dividen. [Prensa] — [PC Gamer](https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/); [Wiki, resumen de la charla de la GDC 2013] — [Mark of the Ninja Wiki](https://markoftheninja.fandom.com/wiki/User_blog:JAlbor/GDC_2013:_Mark_of_the_Ninja_and_the_Five_Genre_Heresies)
- **Sonido visible.** Cada ruido lo bastante fuerte para que lo oigan los enemigos aparece como anillos de color, y el diámetro indica el volumen. Si el anillo toca a un guardia, lo oye y va a investigar. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Mark_of_the_Ninja)
- **De dónde salió el sonido visible.** No estaba en el diseño original: apareció durante el desarrollo, «porque la gente no entendía el juego». [Entrevistas; el buscador no separó las dos fuentes] — [Game Informer](https://www.gameinformer.com/b/features/archive/2012/10/15/afterwords-mark-of-the-ninja.aspx) · [Destructoid](https://www.destructoid.com/interview-defining-2d-stealth-in-mark-of-the-ninja/)
- **Guardia que te detecta.** Muestra una exclamación, grita, tropieza y dispara a lo loco contra lo que le asusta. Si permaneces oculto un tiempo fijo, los guardias vuelven a sus rutas. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Mark_of_the_Ninja)
- **Altura sin protección mágica.** Una guía avisa de que no saltes a una zona iluminada solo porque estás por encima del guardia: estar arriba no protege si hay luz. [Guía] — [Pixel Twelve](https://pixeltwelve.com/guides/mark-of-the-ninja-stealth-guards-light-vents)
- **Fuentes primarias que no se pudieron leer:**
  - GDC 2013: «Of Choice and Breaking New Ground: Designing Mark of the Ninja» (Nels Anderson) — [GDC Vault](https://www.gdcvault.com/play/1017791/);
  - GDC 2013: «How We Created Mark of the Ninja Without (Totally) Losing Our Minds» (Jeff Agala y Jamie Cheng) — [GDC Vault](https://gdcvault.com/play/1017964/);
  - postmortem en Game Developer Magazine, febrero de 2013 — [PDF](https://media.gdcvault.com/GD_Mag_Archives/GDM_February_2013.pdf).

### Inferencias
- **La moneda debería dibujar su anillo de ruido** al chocar: un círculo en el suelo de 8–20 m, el alcance que ya tiene el tintineo. Así la distracción se puede planear. Coste en la HD 620: un decal o un anillo de partículas, mínimo. Esto es inferencia, no está medido.
- La luz de Mistborn hoy es continua (`player_visibility` de 0,38 a 1,0, más luz con una farola a menos de 10 m). Mark of the Ninja indica que, para jugar con intención, el jugador debe saber **si está en luz o no**, no un número. Propuesta: radio de luz de la farola visible y nítido, y una lámpara rota que cambie ese estado de forma evidente.
- La regla «el guardia solo cambia con una señal visible» ya se cumple en buena parte con `?` y `!`. Debe aplicarse también a la lámpara rota: si un guardia se da cuenta, tiene que verse.

### Lagunas
- **No encontré fuente sobre romper luces en Mark of the Ninja** (cómo se rompen y qué hacen los guardias), ni sobre los objetos de distracción o de terror y sus radios. El juego tiene esas mecánicas, pero aquí no se pueden afirmar sin fuente.
- Sin datos sobre cuánto dura la búsqueda antes de volver a la patrulla.

## Hitman (2016 a 3): la moneda como distracción, cadáveres y acciones ilegales

### Conclusión
En Hitman la moneda es la distracción estándar: casi siempre hace que se acerque quien esté cerca, que la recoge y vuelve a su puesto. Si el NPC **te ve lanzarla**, te grita pero no va a investigar. Cualquier cuerpo encontrado, incluso inconsciente, provoca una búsqueda y quita la calificación de Asesino Silencioso. El exceso de poder de la moneda es un tema conocido.

### Hallazgos con fuente
- Las monedas «casi siempre» hacen que cualquiera que esté cerca vaya a investigar, y te dejan pasar. Encender radios o inundar lavabos también saca al guardia de su puesto. [Guía] — [VideoGamer](https://www.videogamer.com/?p=130083)
- Un guardia recogió la moneda, volvió a su puesto y decidió que no pasaba nada raro. El titular de Kotaku llama a la moneda «el arma más letal de Hitman». [Prensa] — [Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113)
- En Hitman 2, si un NPC te ve soltar o lanzar un objeto, te grita pero no va a investigar. [Guía de comunidad de speedrun] — [speedrun.com](https://www.speedrun.com/hitman_2/guides/q27xs)
- En Hitman 3, incluso los cuerpos **inconscientes** despiertan sospechas y provocan una búsqueda. Asesino Silencioso exige que no se encuentre ningún cuerpo, y basta con fallar un requisito para perderlo. [Guía] — [DBLTAP](https://dbltap.com/posts/hitman-3-silent-assassin-requirements-01exd43krjht)
- En Blood Money, si se descubre un cadáver, los guardias se alertan y se vuelven más cautos, y pierdes Asesino Silencioso. Los cuerpos de muertes que parecen accidentes no cuentan. [Guía] — [GamePressure](https://www.gamepressure.com/hitmanbloodmoney/silent-assassin-rank-how/zbbcc3)
- En Hitman 3, un guardia solo investiga un sabotaje si te ve o te oye hacerlo. [Wiki de tropos] — [TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Videogame/Hitman3)
- En Hitman 2: Silent Assassin, los guardias parecen tener un «campo invisible» alrededor, o se cierra la planta entera, o ambas cosas. [Wiki de tropos] — [TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Videogame/Hitman2SilentAssassin)
- Una partida rápida de Blood Money «se vuelve hilarante» gracias a una «moneda mágica». Sirve como muestra de que la moneda se puede explotar. [Prensa, solo titular] — [PC Gamer](https://www.pcgamer.com/uk/hitman-blood-money-speedrun-devolves-into-hilarity-with-the-help-of-a-magic-coin/)

### Inferencias
- **Que el guardia recoja la moneda** resuelve dos problemas de Mistborn a la vez:
  - limita repetir la distracción en el mismo sitio;
  - gasta el recurso, porque hay 100 monedas finitas y el director decidió que recuperar monedas no es mecánica de sigilo. Una moneda en el bolsillo de un guardia se pierde, o se recupera tirando de él con Hierro, lo que lleva a otro problema.

  No hay fuente de que el guardia la recoja siempre: es una propuesta.
- **Lanzamiento visto ≠ distracción.** Si el guardia ve de dónde sale la moneda, pasa a sospecha hacia **ti**, no hacia el punto del impacto. Esto evita que la moneda sea una distracción gratis delante de sus narices.
- Hitman distingue a los muertos que parecen accidente. En Mistborn, un guardia que cae de un tejado tras un empujón podría contar como «accidente» frente a uno con una moneda clavada. Es una idea, sin fuente aplicada.

### Lagunas
- No encontré **radio de ruido** de la moneda ni límite de NPC que acuden en Hitman 2016–3. Tampoco si el «instinto» muestra el radio. La wiki de la moneda clásica no se leyó: [Hitman Wiki](https://hitman.fandom.com/wiki/Classic_Coin).
- Sin fuente sobre qué hace exactamente el guardia que encuentra un cuerpo en 2016–3: si llama a seguridad, si la zona se cierra o si escoltan al objetivo.

## Splinter Cell: Chaos Theory: disparar a las luces y medidores de luz y ruido

### Conclusión
Chaos Theory tiene dos medidores: **visibilidad**, en cuatro tramos, y **ruido frente al ruido ambiente**, con una marca blanca que dice cuánto puedes hacer sin que te oigan. Un cuerpo solo da la alarma cuando lo encuentra un guardia o una cámara, y a un inconsciente lo puede despertar otro guardia. Romper una luz atrae a un guardia a mirar, y es un riesgo si alguien lo ve.

### Hallazgos con fuente
- **Medidor de ruido.** Reacciona a las armas y al movimiento. Puedes hacer tanto ruido como el que haya alrededor, así que la maquinaria o una tormenta tapan tus pasos. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) · [Wiki] — [Giant Bomb: Sound Meter](https://giantbomb.com/wiki/Concepts/Sound_Meter)
- Una **marca blanca** en el medidor de ruido muestra el ruido ambiente. Mientras no la superes, no te detectan. [Enciclopedia/wiki, según el resumen del buscador] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) · [Giant Bomb](https://giantbomb.com/wiki/Concepts/Sound_Meter)
- **Medidor de visibilidad.** Está dividido en cuatro tramos. Una reseña critica que da a entender que en el tramo más oscuro estás a salvo, y no es verdad; pide que responda de forma más lineal. La misma reseña dice que disparar a ventanas, incluso con munición subsónica y silenciador, hace que los guardias corran directos hacia ti y no hacia la distracción. [Reseña de usuario] — [Backloggd](https://www.backloggd.com/u/Uni/review/91469/)
- **Romper una luz.** Un jugador cuenta que disparó a una luz, que un guardia fue a investigarla y que así pudo pasar. [Prensa, diario de juego] — [GameGrin](https://www.gamegrin.com/articles/splinter-cell-chaos-theory-diaries-part-two/)
- **Reacción en cadena.** Si electrocutas a un soldado junto a una luz y otro soldado lo tenía a la vista, este se alerta y puede dar la alarma. [Guía] — [GameSpot](https://gamespot.com/articles/tom-clancys-splinter-cell-chaos-theory-walkthrough/1100-6121234/)
- **Cuerpos y alarma.**
  - En Chaos Theory, un cuerpo solo da la alarma cuando lo descubre un guardia que patrulla o una cámara.
  - Un guardia que encuentra a otro inconsciente puede despertarlo.
  - Se recomienda esconder los cuerpos en sombra profunda o en sitios apartados.
  - Chaos Theory y Double Agent tienen **cuatro niveles de alarma** en vez de tres.

  [Wiki] — [Splinter Cell Wiki: Alarm](https://splintercell.fandom.com/wiki/Alarm)
- **Lo que cambia con la alarma.** Algunos niveles hacen que los enemigos se pongan más armadura, creen cuellos de botella cortando entradas e intenten emboscar a Sam. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory). En Pandora Tomorrow se ponen chaleco o casco según el nivel de alarma. [Wiki] — [Splinter Cell Wiki](https://splintercell.fandom.com/wiki/Alarm)
- **Iluminación moderna.** El director de Chaos Theory cree que los motores de iluminación modernos hacen que los juegos de sigilo sean mucho más difíciles de leer. [Prensa, solo titular] — [PC Gamer](https://pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read)

### Inferencias
- **Ruido ambiente.** La ciudad tiene fundiciones y muelle: son zonas donde el tintineo de la moneda y los pasos podrían quedar tapados. Hacer visible la «marca blanca» (o el umbral de ruido de la zona) da una lectura que el jugador puede aprovechar.
- **El ruido de la moneda debe atraer al punto del impacto, no al tirador**, salvo que el guardia haya visto el lanzamiento. La crítica de la ventana en Chaos Theory, donde los guardias corren hacia el jugador, es el fallo que hay que evitar.
- **Lámpara rota = evento de luz**:
  - un guardia que vea romperse la lámpara pasa a sospecha mirando hacia donde vino la moneda;
  - uno que solo vea la zona a oscuras va a mirar la lámpara.

  Coincide con Chaos Theory y con Thief (abajo).
- **Escalar el equipo con la alarma** (cascos, cuellos de botella) encaja con Mistborn: los cascos son metal que se puede empujar. La respuesta del enemigo abre una herramienta nueva al Acero, no solo la bloquea.

### Lagunas
- Sin valores numéricos de los tramos de visibilidad ni de la escala de ruido.
- Sin fuente sobre si los guardias de Chaos Theory **encienden linternas o bengalas** ante la oscuridad, o si vuelven a encender la luz rota.

## Metal Gear Solid V: distracciones, modo reflejo, no letal y enemigos que se adaptan

### Conclusión
MGSV hace que fallar sea interesante. El **modo reflejo** ralentiza el tiempo unos segundos al detectarte, para neutralizar al guardia antes de la alerta general; es opcional y desactivarlo da puntos. Los cargadores vacíos son una distracción ilimitada y aturden si se lanzan a la cabeza en el modo reflejo. El sistema de respuesta adapta el equipo enemigo a tu forma de jugar.

### Hallazgos con fuente
- **Modo reflejo.** Ralentiza la acción cuando un enemigo te ve y da unos segundos para disparar a ese guardia antes de que toda la base entre en alerta. Es opcional y desactivarlo da la bonificación «Sin reflejo». [Guía] — [Gamer Guides: sigilo y combate](https://gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/stealth-and-combat) · [Prensa, consejos] — [PC Gamer](https://www.pcgamer.com/metal-gear-solid-5-cheats-tips-tricks-secrets/3)
- **Cargadores vacíos.** Son ilimitados y sirven de distracción. En el modo reflejo se pueden lanzar a la cabeza del enemigo que te ha visto para aturdirlo y escapar. [Prensa y guías; el buscador no separó las fuentes] — [WhatCulture](https://whatculture.com/gaming/10-video-game-mechanics-you-totally-ignored-but-shouldnt-have) · [PC Gamer](https://www.pcgamer.com/metal-gear-solid-5-cheats-tips-tricks-secrets/3)
- **Señuelos.** El normal atrae solo a la vista, el activo añade sonido, y el de aturdimiento eléctrico aturde a quien intenta destruirlo. [Wiki] — [Giant Bomb: Decoy](https://giantbomb.com/decoy/3015-6116/)
- **Sistema de respuesta enemiga** (preparación del enemigo):
  - muchos disparos a la cabeza, letales o no, hacen que acaben llevando casco;
  - infiltrarte de noche muchas misiones seguidas hace que usen gafas de visión nocturna;
  - en el nivel bajo algunos soldados llevan linterna y gafas, y en el alto casi todos.

  [Wiki] — [Metal Gear Wiki](https://metalgear.fandom.com/wiki/Revenge_System_(enemy_preparedness)) · [Guía] — [Gamer Guides](https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty)
- **Más adaptaciones, según los jugadores.** Máscaras de gas si abusas del humo o del gas somnífero, chalecos tras muchos tiroteos y minas en los puntos ciegos. Las misiones de despliegue de tus unidades contrarrestan esas mejoras. [Foro, anecdótico] — [Steam](https://steamcommunity.com/app/287700/discussions/0/527274698151810828) · [Guía] — [Twinfinite](https://twinfinite.net/ps4/metal-gear-solid-v-tpp-guide-advanced-tips-and-tricks/2/)
- **Fallar como parte del juego.** La prensa describe que el juego convierte el fallo en algo divertido y habla de un «espectro de fallo». [Prensa, titulares] — [GameSpot](https://www.gamespot.com/articles/how-metal-gear-solid-5-ground-zeroes-revitalises-stealth-by-making-failure-fun/1100-6418681) · [PC Gamer](https://www.pcgamer.com/metal-gear-solids-failure-spectrum)

### Inferencias
- **Contramedidas adaptativas para Mistborn**, todas inferencia:
  - si el jugador mata mucho con monedas a la cabeza, más guardias con casco. El casco es metal, así que el Acero puede quitárselo o empujarlo;
  - si rompe muchas lámparas, más guardias con farol en mano. Ya llevan uno en el cinto;
  - si se posa mucho, guardias que miran arriba o ballesteros.

  Así cada estilo tiene respuesta, sin contadores ocultos. Encaja con dejar el sistema de progresión para más adelante.
- **El modo reflejo se parece al Foco** (Ctrl con Acero, tiempo bala). Un «reflejo» de 1–2 s al pasar a `!` daría la segunda oportunidad que piden Mark of the Ninja (fallar sin castigo duro) y MGSV. El Foco no es avivar, así que no choca con las decisiones. La duración no tiene fuente: hay que probarla.
- La moneda contra la cabeza que aturde (MGSV y TLOU2) ya existe en Mistborn: 1,2–3 s.

### Lagunas
- Sin duración exacta del modo reflejo ni umbrales numéricos del sistema de respuesta.
- No encontré cómo puntúa MGSV lo no letal frente a lo letal (rangos S, «puntos de demonio»); no se puede afirmar.

## Assassin's Creed (Unity, Black Flag, Origins): tejados, perfil alto o bajo y objetos que se lanzan

### Conclusión
Assassin's Creed separa las herramientas por destinatario. En Unity, las bombas de petardos atraen a los guardias y la bolsa de dinero atrae a los civiles durante 15 s. Origins castiga los cadáveres a la vista y tiene un brasero de alarma que trae refuerzos y se puede sabotear. Los tejados no son un sitio seguro sin más: hay vigías y arqueros en ellos.

### Hallazgos con fuente
- **Unity: bombas de petardos.** Atraen a enemigos y aliados al punto de la explosión, por ejemplo para sacar a un centinela de su puesto. [Guía] — [Prima](https://primagames.com/tips/assassins-creed-unity-stealth-tips-cherry-bombs-money-pouch)
- **Unity: bolsa de dinero.** Atrae a varios civiles y te da una multitud para mezclarte. Los guardias no acuden, salvo en zonas restringidas. El efecto dura **15 s**. [Guía] — [Prima](https://primagames.com/tips/assassins-creed-unity-stealth-tips-cherry-bombs-money-pouch)
- **Unity: limitación de los petardos.** Los guardias no acuden si la bomba explota fuera de su campo de visión. [Wiki] — [Assassin's Creed Wiki: Cherry bombs](https://assassinscreedwiki.accesstheanimus.com/wiki/Cherry_bombs)
- **Unity: bombas de humo.** No incapacitan, solo ciegan, a diferencia de los juegos anteriores. [Guía] — [Prima](https://primagames.com/eguides/assassins-creed-unity-eguide/reference-analysis/tools-ranged-weapons)
- **Unity: vigías.** Los vigías (tiradores) están sobre todo en tejados, y también en zonas restringidas y balcones. [Guía] — [Prima: arquetipos](https://primagames.com/eguides/assassins-creed-unity-eguide/reference-analysis/enemy-archetypes). Antes del lanzamiento, Kotaku informó de que Unity no tendría guardias en los tejados; contradice a la guía. [Prensa] — [Kotaku](https://kotaku.com/there-are-no-rooftop-guards-in-assassins-creed-unity-1606269479)
- **Brotherhood: perfil alto.** Las acciones de perfil alto, como huir de forma sospechosa, y la cercanía aceleran la detección. [Prensa, guía] — [GamesRadar](https://gamesradar.com/assassins-creed-brotherhood-how-to-be-a-master-assassin/2)
- **Origins: cadáveres.** A los guardias no les gusta nada encontrar cadáveres; hay que esconderlos en arbustos o hierba alta. [Prensa, consejos] — [Heavy](https://heavy.com/games/2017/10/assassins-creed-origins-tips-tricks-stealth/)
- **Origins: brasero de alarma.** Si te ven en un campamento, los guardias tocan la alarma para llamar refuerzos. Se puede sabotear el brasero, que además sirve de trampa contra un enemigo. [Prensa, consejos; el buscador no separó las fuentes] — [GamesRadar](https://gamesradar.com/assassins-creed-origins-tips) · [PC Gamer](https://www.pcgamer.com/8-things-i-wish-i-knew-before-playing-assassins-creed-origins)
- **Origins: silbido.** Bayek puede silbar para atraer a un enemigo hacia su escondite y asesinarlo sin salir. [Enciclopedia] — [Wikipedia](https://en.wikipedia.com/wiki/Assassin%27s_Creed_Origins)
- **Origins: arqueros en tejados.** En una misión hay arqueros en los tejados y el águila Senu los localiza. [Guía] — [PowerPyx](https://www.powerpyx.com/assassins-creed-origins-all-eyes-on-us-side-quest-walkthrough/)

### Inferencias
- **Separar herramientas por destinatario.** La moneda de Mistborn hace ruido para los guardias. Si en el futuro se quiere atraer a los skaa (R29), conviene que sea otra acción y no la misma moneda, para que no se solapen.
- **Una distracción que funciona solo dentro del campo de visión del guardia** (Unity) es otra forma de limitarla. Pero choca con la moneda auditiva de Mistborn, que debe oírse. No adoptar; anotarlo como contraste.
- **El brasero de alarma que se puede sabotear** encaja con Mistborn: una campana o gong metálico que se puede empujar o atascar con Acero o Hierro antes de entrar. Da una tarea de preparación a los metales. Idea, sin fuente aplicada.
- **Vigías en tejados en zonas importantes** son el contrapeso más directo a «el guardia no trepa». No necesitan trepar: ya están arriba.

### Lagunas
- **Black Flag**: no encontré fuente sobre su sigilo (silbido, dardos de berserker, guardias en tejados).
- Sin fuente sobre qué hacen los guardias de Unity al encontrar un cadáver.
- No se confirmó con fuente primaria si Unity tuvo finalmente guardias en los tejados.

## Thief (1/2 y 2014): flechas de agua y gema de luz

### Conclusión
En Thief se crea oscuridad con flechas de agua, pero **los guardias van a mirar y vuelven a encender la luz**. Eso abre una ventana de oportunidad sin dejar la oscuridad para siempre. Algunos guardias, y un jefe, encienden antorchas por su cuenta. La gema de luz traduce la iluminación del sitio donde estás a una señal de pantalla.

### Hallazgos con fuente
- **Flechas de agua.** Apagan antorchas y braseros. Los guardias cercanos sienten curiosidad, examinan la luz y la vuelven a encender. Esa ventana sirve para pasar, robarles o dejarlos inconscientes por la espalda. [Guía, Thief 2014] — [Prima: herramientas](https://primagames.com/eguides/thief-eguide/how-to-play/tools-of-the-trade)
- **Guardias que encienden luces.** Se paran de vez en cuando a encender antorchas y braseros. [Guía, Thief 2014] — [Prima: sigilo](https://primagames.com/eguides/thief-eguide/how-to-play/stealth)
- **El jefe vuelve a encender.** En Thief 2014, el Thief-Taker General vuelve a encender las antorchas cuando te ataca. [Guía] — [Prima](https://primagames.com/news/thief-2014-how-defeat-thief-taker-general-lethal-and-non-lethal-approach)
- **Otras flechas (Thief 2014).** Las flechas de asfixia también apagan llamas, y las de cuerda también, aunque son mucho más caras. [Guía] — [GameSkinny](https://www.gameskinny.com/tips/thief-2014-a-guide-to-arrows-and-other-resource-consumables/)
- **Antorchas de mano.** Si matas o dejas inconsciente a un guardia que lleva antorcha, se apaga al momento; pero no se puede apagar con flechas de agua. [Guía; el buscador no indicó cuál de las guías lo dice] — [GameSkinny](https://www.gameskinny.com/tips/thief-2014-a-guide-to-arrows-and-other-resource-consumables/)
- **Gema de luz.** Se aclara o se oscurece según la luz del sitio donde está Garrett e indica lo bien que pueden verle los NPC cercanos. En Deadly Shadows va integrada en la brújula; en los dos primeros juegos, la brújula es aparte. [Wiki] — [Thief Wiki: Light Gem](https://thief.fandom.com/wiki/Light_Gem)
- **Gema de luz en Thief 2014.** Va de negro (seguro) a amarillo (precaución) y rojo (peligro). [Guía] — [Prima: interfaz](https://primagames.com/eguides/thief-eguide/how-to-play/interface)
- **La sombra no basta.** Una guía avisa de que los rincones oscuros no son siempre seguros: hay que mirar la gema y hacia dónde mira el guardia antes de cruzar un espacio expuesto. [Guía] — [GamePressure](https://www.gamepressure.com/thief/the-basics-of-operating-in-shadows/zb5daa)
- **Por qué importan las flechas de agua.** PC Gamer las llama la mejor herramienta del ladrón. [Prensa, solo titular] — [PC Gamer](https://pcgamer.com/why-thief-water-arrows)

### Inferencias
- **La lámpara rota de Mistborn debería poder repararse o reencenderse**:
  - el guardia que la ve rota va a mirarla y la vuelve a encender, con un farol de mano o como sea;
  - eso crea una ventana de distracción;
  - y evita que una calle quede a oscuras para siempre tras una sola moneda.

  Una lámpara de aceite rota del todo podría quedarse apagada, y una apagada (sin romper) podría reencenderse: dos niveles, si se quiere un matiz. Es inferencia.
- **El farol del cinto del guardia** (Pass 21, emisivo sin luz real) es la «antorcha de mano» de Thief. Si un día da luz real, el guardia inconsciente debería apagarlo. Avisar del coste en la HD 620: cada luz real dinámica cuesta.
- **La gema de luz** cumple la petición de R26 de tener fuente. Apoya mostrar el estado de luz del jugador con un indicador sencillo de tres colores, coherente con el `?` y `!` actuales.

### Lagunas
- Sin tiempo de reencendido ni radio de curiosidad de los guardias en ningún Thief.
- Sin fuente de Looking Glass (Thief 1/2) sobre cómo se calcula la gema. Un hilo de foro especula, pero no es documentación.

## The Last of Us Part II: ladrillos y botellas, cadáveres y búsqueda

### Conclusión
En TLOU2 el ladrillo o la botella tiene dos usos: lanzado cerca distrae y lanzado a un enemigo lo aturde unos segundos, lo que permite rematarlo con un solo golpe cuerpo a cuerpo. Con el enemigo ya alerta solo funciona como aturdimiento, no como distracción. Un derribo silencioso no garantiza nada: otro enemigo puede encontrar el cuerpo, ver dónde le dio la flecha o la bala y avisar a los demás para registrar la zona.

### Hallazgos con fuente
- **Aturdir.** Un ladrillo o una botella lanzados directamente a un enemigo lo aturden unos segundos y lo dejan expuesto a un remate de un golpe. También funciona con chasqueadores y acechadores. Lanzados cerca del enemigo, lo distraen. [Guía] — [Twinfinite](https://twinfinite.net/guides/last-of-us-2-throw-items/) · [Kotaku](https://kotaku.com/tlou-last-of-us-2-no-return-roguelike-build-unlock-1851173824/9)
- **Con el enemigo alerta.** Lanzarlo unos metros a su lado ya no lo distrae; hay que darle en la cara para aturdirlo. [Guía] — [Twinfinite](https://twinfinite.net/guides/last-of-us-2-survivor-difficulty-tips-tricks/2/)
- **Entrevista a Anthony Newman (codirector).**
  - Aunque mates en silencio con arco o pistola con silenciador, otro enemigo puede encontrar el cuerpo y examinar dónde le dio la flecha o la bala.
  - La IA tiene un nuevo estado intermedio de consciencia, entre saber dónde estás y no tener ni idea.

  [Entrevista] — [GameSpot](https://www.gamespot.com/articles/the-last-of-us-2s-upgraded-enemy-ai-will-make-for-/1100-6470119/)
- **Nombres.** Cada enemigo humano tiene nombre, y a los demás no les gusta que mates a sus amigos. Los perros también tienen nombre. [Prensa] — [GameSpot](https://www.gamespot.com/articles/how-the-last-of-us-part-2-will-make-you-feel-bad-a/1100-6470116/)
- **Búsqueda tras un cadáver.** Los enemigos humanos avisan a otros para registrar la zona cuando ven un cadáver, así que conviene alejarse rápido tras una muerte sigilosa. Se ponen más alerta. [Guía] — [Game8](https://game8.co/games/Last-of-Us-2/archives/290672). Buscan hacia el último ruido y usan los demás cuerpos que dejes para acercarse a tu posición. [Guía; el buscador no indicó la página exacta] — [GamePressure](https://www.gamepressure.com/the-last-of-us-part-ii/combat-and-stealth/zecb27)
- **Silbidos.** Los Serafitas silban para indicar que están buscando, que han encontrado un cadáver y otras cosas. [Artículo sobre diseño de sonido; el buscador no dio la URL exacta, así que la fuente queda sin verificar]

### Inferencias
- **Moneda de Mistborn = ladrillo de TLOU2 en dos usos**:
  - choque cerca → ruido y distracción, solo si el guardia no está en combate;
  - impacto en un guardia → aturdimiento (ya existe) o muerte, según dónde dé (decisión del director).

  En combate, la moneda a la cabeza aturde y el remate cuerpo a cuerpo (Peltre) es la combinación natural.
- **Un cadáver con una moneda clavada es una pista con dirección.** Como en TLOU2, los guardias podrían mirar hacia donde vino la moneda y saber que hay un alomántico. Esto crea una diferencia jugable entre matar con moneda (pista) y empujar desde un tejado (¿accidente?).
- **Cada cadáver acerca la búsqueda.** En TLOU2 los cuerpos sucesivos ayudan a localizarte. En Mistborn, cada cadáver encontrado puede estrechar la zona de búsqueda alrededor del jugador.
- Mistborn ya toma de TLOU2 el modelo de estados (P-06, R25). Faltan el **aviso de cadáver** y la **inspección de la herida**.

### Lagunas
- Sin duración exacta del aturdimiento («unos segundos») ni radio de ruido del ladrillo o la botella.
- Sin fuente verificada sobre los silbidos y sus significados.

## Cómo lee el jugador la detección (comparativa)

### Conclusión
Los juegos que mejor funcionan ponen en pantalla **la causa**, no solo el resultado: Mark of the Ninja dibuja el alcance del sonido, Chaos Theory muestra tu ruido frente al ambiente y Thief traduce la luz a una gema. También muestran **el estado del guardia**: el ritmo cardiaco y el estado de ánimo en Arkham, las señales visibles de Mark of the Ninja y los nombres y silbidos de TLOU2. Los medidores en tramos que no son lineales se critican.

### Hallazgos con fuente
- **Mark of the Ninja.** Anillos de sonido cuyo diámetro es el alcance [Wikipedia](https://en.wikipedia.org/wiki/Mark_of_the_Ninja); luz binaria [PC Gamer](https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/).
- **Chaos Theory.** Marca blanca de ruido ambiente [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory); medidor de visibilidad en cuatro tramos, criticado por no ser lineal [Backloggd](https://www.backloggd.com/u/Uni/review/91469/).
- **Thief.** Gema de luz [Thief Wiki](https://thief.fandom.com/wiki/Light_Gem); de negro a amarillo y rojo en 2014 [Prima](https://primagames.com/eguides/thief-eguide/how-to-play/interface).
- **Arkham.** Ritmo cardiaco y estado de ánimo de los enemigos [GamesRadar](https://gamesradar.com/batman-arkham-asylum-hands-on/2).
- **TLOU2.** Estado intermedio de consciencia [GameSpot](https://www.gamespot.com/articles/the-last-of-us-2s-upgraded-enemy-ai-will-make-for-/1100-6470119/).
- **Iluminación moderna.** Los motores modernos complican leer la luz, según el director de Chaos Theory [PC Gamer, titular](https://pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read).

### Inferencias
- Mistborn ya tiene el anillo de arcos, el `?` y el `!` (TLOU2). Faltan dos lecturas de la causa, las dos baratas en la HD 620:
  - **el anillo de ruido de la moneda**;
  - **un indicador de luz del jugador** de tres estados, sin tramos engañosos.
- La luz realista de la noche con bruma puede volver ilegible qué zona está iluminada. Conviene que el radio de cada farola se lea con claridad, por ejemplo con un círculo de luz nítido en el suelo, y que coincida con la regla de 10 m que usa el código.

### Lagunas
- Sin datos de pruebas con jugadores sobre qué indicador funciona mejor; solo opiniones de diseño y reseñas.

## Síntesis: reglas que conviene adoptar y trampas que evitar

### Conclusión
El Acero sirve al sigilo si la moneda tiene **dos usos claros** (ruido cerca, impacto en el cuerpo), **límites que salen del mundo** (te ven lanzarla, la recogen, la luz se vuelve a encender) y **consecuencias legibles** (cadáver → alarma → búsqueda que incluye mirar arriba). Además, la ventaja de estar arriba necesita contramedidas progresivas, como en Arkham.

### Hallazgos con fuente
Cada fila remite a hallazgos citados en las secciones anteriores.

| # | Regla que conviene adoptar | Referente (fuente arriba) | Aplicación a Mistborn (Acero) |
|---|---|---|---|
| A1 | El ruido de un impacto se dibuja como anillo de su alcance; si toca a un guardia, este va a mirar | Mark of the Ninja | Anillo en el suelo al chocar la moneda (8–20 m, valores actuales) |
| A2 | Si el guardia ve el lanzamiento, no es una distracción: sospecha de ti | Hitman 2 (guía) | Lanzamiento visto → sospecha hacia el jugador, no hacia el impacto |
| A3 | El guardia que acude recoge el objeto y vuelve a su puesto | Hitman (Kotaku) | El guardia se guarda la moneda: limita repetir y gasta las 100 monedas |
| A4 | En combate, el objeto lanzado ya no distrae; solo aturde si da en la cabeza | TLOU2 | Moneda a la cabeza en combate = aturdimiento 1,2–3 s y remate con Peltre |
| A5 | La luz apagada atrae a un guardia que la vuelve a encender | Thief, Chaos Theory | Lámpara rota = evento: un guardia va a mirarla y la enciende con su farol; la oscuridad es una ventana, no algo permanente |
| A6 | Romper una luz a la vista de otro guardia provoca alerta | Chaos Theory (guía) | Si alguien ve romperse la lámpara, pasa a sospecha mirando hacia la trayectoria |
| A7 | El ruido ambiente tapa el ruido propio y se ve en el HUD | Chaos Theory | Fundiciones y muelle reducen el alcance del tintineo y de los pasos; mostrar el umbral |
| A8 | Un cuerpo solo da la alarma cuando alguien lo ve; un inconsciente puede ser despertado | Chaos Theory (wiki), Hitman 3 (guía), Arkham Knight (médicos) | Cadáver visto → alarma (decisión del director); aturdido visto → el compañero lo despierta y ambos registran la zona |
| A9 | Quien encuentra el cuerpo examina la herida y avisa; los cuerpos sucesivos estrechan la búsqueda | TLOU2 (entrevista a Newman, guías) | Una moneda clavada indica la dirección del tiro; cada cadáver estrecha la zona de búsqueda |
| A10 | Consecuencia a medio plazo por muertes, cadáveres y alarmas que cambia el mundo | Dishonored (Caos) | Contador por zona o noche (más patrullas, más faroles); dejarlo para la progresión |
| A11 | El enemigo adapta su equipo a tu estilo | MGSV (sistema de respuesta), Chaos Theory (armadura según la alarma) | Muchas muertes por la cabeza → cascos (metal que se puede empujar); muchas lámparas rotas → faroles en mano; mucho posarse → vigías |
| A12 | Las secuelas responden a posarse con enemigos especiales, no prohibiéndolo | Arkham City y Knight | Escalera: búsqueda que mira arriba → farol o ballesta en zonas importantes → «médico» que despierta a los aturdidos |
| A13 | Enemigos cada vez más nerviosos al ser cazados, y se ve | Arkham Asylum | Guardias nerviosos tras encontrar cuerpos: patrullan en pareja y lo dicen en voz alta |
| A14 | Fallar sin un castigo duro, con una segunda oportunidad corta | MGSV (modo reflejo), Mark of the Ninja (puntos de control) | Breve ralentización al pasar a `!`, quizá ligada al Foco (Ctrl); hay que probar la duración |
| A15 | Separar la distracción para guardias de la que atrae a civiles | AC Unity (petardos frente a bolsa de dinero, 15 s) | La moneda es para los guardias; los skaa (R29) se atraen con otra acción |
| A16 | Alarma física que se puede sabotear antes de entrar | AC Origins (brasero) | Gong o campana de metal que se atasca con Acero o Hierro |

| # | Trampa que conviene evitar | Referente (fuente arriba) | Riesgo en Mistborn |
|---|---|---|---|
| T1 | Una distracción tan barata y fiable que resuelve todo | Hitman («el arma más letal es una moneda», la «moneda mágica» del speedrun) | Con 100 monedas y tintineo de 8–20 m, sin A2 ni A3 la moneda trivializa a los guardias |
| T2 | Guardias que nunca miran arriba: la altura es invulnerable | Dishonored (consenso de foros), Arkham antes de Knight | Hoy, a más de 2,5 m, el guardia solo mira; con posarse como verbo central, toda la ciudad se vuelve segura desde las farolas |
| T3 | Un medidor por tramos que da a entender seguridad cuando no la hay | Chaos Theory (reseña) | Si el indicador de luz tiene tramos, el más oscuro debe ser seguro de verdad a cierta distancia |
| T4 | Un ruido que lleva al guardia hacia el tirador, no hacia el impacto | Chaos Theory (reseña de las ventanas) | La moneda debe atraer al punto del choque salvo que vean el lanzamiento |
| T5 | Contar muertes o cadáveres de forma opaca | Dishonored 2 (ratas que se comen inconscientes; foros contradictorios) | Si una caída o un tercero mata a un aturdido, el jugador debe ver qué se contó |
| T6 | Oscuridad permanente tras un solo disparo | Thief (por qué los guardias vuelven a encender) | Romper todas las farolas de una calle la deja segura para siempre |
| T7 | Contramedidas que dejan inútil una herramienta sin respuesta | Arkham City (gafas térmicas antes de tener la mejora) | Una contramedida contra posarse debe poder contrarrestarse con Acero (empujar el farol, desarmar) |
| T8 | Una iluminación realista que no se puede leer | Director de Chaos Theory (titular) | Bruma y luz nocturna sin radio de luz legible |

### Inferencias
- **Prioridad sugerida para `01_ACERO.md`** (por impacto en el sigilo y coste bajo): A1, A2, A5, A8, A12 primero. Después A3, A4, A6, A9 y A7. Más tarde, con la progresión, A10, A11, A13, A14, A15 y A16.
- **Coste en la HD 620** (estimado, sin medir):
  - A1 y el indicador de luz son elementos de interfaz o decals: coste mínimo;
  - A5 con reencendido no necesita luces dinámicas si las lámparas siguen siendo emisivas, igual que el farol del cinto;
  - A11 con faroles en mano que den luz real sí cuesta: limitar cuántas luces dinámicas hay a la vez.
- **Métricas candidatas** sacadas de los referentes:
  - porcentaje de cadáveres encontrados por noche (Dishonored, Hitman);
  - distracciones con moneda que funcionan frente a las vistas (Hitman 2);
  - tiempo medio posado antes de una contramedida (Arkham).

  El director elige.

### Lagunas
- Casi no hay **números** en las fuentes encontradas. Solo:
  - los 15 s de la bolsa de dinero en Unity (guía);
  - los +6 cada 5 cadáveres o alarmas y el umbral de 390 de Dishonored (wiki);
  - el segundo para que se enciendan las gafas térmicas en Arkham City (foro);
  - los cuatro niveles de alarma de Chaos Theory (wiki).

  Los radios de ruido, las duraciones de aturdimiento y los tiempos de búsqueda de los referentes no aparecieron. Los valores de Mistborn tendrán que salir de pruebas.
- Hay que **leer las fuentes primarias** antes de fijar reglas en la biblia: las dos charlas GDC de Mark of the Ninja, el postmortem de Game Developer Magazine (febrero de 2013), el post oficial de Dishonored que resume PC Gamer y la entrevista a Newman sobre TLOU2. La red de esta sesión no dejó abrirlas.
- Sin fuentes para: romper luces en Mark of the Ninja, distracciones de Dishonored, sigilo de Black Flag, gárgolas con trampas en Arkham y cómo puntúa MGSV lo no letal.
