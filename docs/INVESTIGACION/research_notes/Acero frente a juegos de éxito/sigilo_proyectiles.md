# Acero al servicio del sigilo: distracciones, luces, matar o no, cadáveres y altura en juegos de sigilo de éxito

Notas de investigación para `01_ACERO.md`. Amplían la biblia (`docs/BIBLIA/03_REFERENCIAS.md`) sin repetirla: R17 (modo detective demasiado fuerte), R24 (visión nocturna), R25 (modo escucha), R29 (multitudes de Unity) y R30 (sigilo social de Hitman) ya están allí y solo se citan por código.

**Método y límite importante.** En esta sesión la red bloqueó la descarga de páginas completas (no resuelven `pcgamer.com`, `gamedeveloper.com` ni `gamerguides.com`). Todo lo que sigue viene de **los resúmenes del buscador** sobre las páginas citadas, no de leerlas enteras. Cada hallazgo lleva su URL y el tipo de fuente: [Entrevista], [GDC], [Prensa], [Reseña], [Wiki], [Guía] o [Foro]. Cuando el buscador agrupó varias fuentes sin decir cuál dice qué, se citan juntas y se indica. **Antes de pasar un número a la biblia, conviene abrir la página.** Para eso hay que permitir esos dominios en la red de la sesión.

**Verificación (2026-12-09).** Se abrieron las páginas completas citadas (con `curl` por el proxy de la sesión; WebFetch seguía sin resolver los dominios) y se marcó cada dato importante:
- `[verificado: URL]`: la página completa dice lo mismo.
- `[corregido: URL — qué cambia]`: la página dice otra cosa o la fuente era otra; el texto ya está corregido.
- `[sin verificar: motivo]`: no se pudo leer o la página no lo dice.

Rechazan peticiones automáticas (403) y no se intentó saltarlas: fandom.com (todas las wikis), primagames.com, gamespot.com, twinfinite.net, gameskinny.com, giantbomb.com, tvtropes.org, trueachievements.com, rpgcodex.net, cyberpost.co, destructoid.com, backloggd.com, speedrun.com y store.epicgames.com. game8.co devuelve 202 sin contenido. Ya no existen: videogamer.com (404) y heavy.com (410). Se leyeron además fuentes primarias que antes estaban bloqueadas: el resumen de Game Developer de la charla de Nels Anderson, el postmortem de Mark of the Ninja en Game Developer Magazine (febrero de 2013, PDF), el post oficial de Bethesda sobre el Caos (copiado en PC Gamer) y la entrevista a Harvey Smith.

Contexto del juego (de `PASS_21_GUARDIAS_SIGILO.md` y `00_DECISIONES.md`): la moneda que choca ya suena entre 8 y 20 m según la velocidad. Una moneda rápida aturde entre 1,2 y 3 s. Un ruido solo nunca pasa de 0,85 de detección. Los guardias no trepan: si estás a más de 2,5 m se quedan mirando. La alarma es un sonido real de 42 m. Decisiones del director: la moneda puede matar, un cadáver encontrado da la alarma, la moneda rompe lámparas y posarse en farolas y aleros es un verbo central.

## Dishonored 1 y 2 (Arkane): Caos, cadáveres, distracciones y altura

### Conclusión
El Caos de Dishonored es un valor oculto que solo se ve al final de la misión. Cuenta muertes y cadáveres encontrados, y cambia el mundo (más enemigos, más ratas, finales más oscuros), no la partida inmediata. La regla oficial del primer juego es sencilla: matar a menos del 20 % de los personajes de una misión mantiene el Caos bajo; Arkane la cambió en la secuela porque la crítica la vio simplista. La altura y la cobertura pesan más que las sombras, pero que «los guardias no miran arriba» es la opinión de un jugador, no un consenso.

### Hallazgos con fuente
- **Cómo sube el Caos (D1).** Sube en pasos de 6. Cada bloque de cinco alarmas y cada bloque de cinco cadáveres descubiertos suma 6. El umbral de Caos alto en el primer juego es 390. [Wiki] — [Dishonored Wiki: Chaos](https://dishonored.fandom.com/wiki/Chaos) [sin verificar: la web rechaza peticiones automáticas]. El propio buscador avisa de que las fuentes no coinciden del todo en cuántos cadáveres o alarmas hacen falta. La regla de «cada cinco» es la más concreta, pero es de una wiki de aficionados.
- **Lo que dijo Bethesda (post oficial del foro, copiado en PC Gamer)** [verificado: https://www.pcgamer.com/dishonored-chaos-guide-stealth-no-detection-explanation/]:
  - el Caos es un valor oculto que solo aparece en la pantalla de estadísticas al final de la misión;
  - «la regla básica es que matar a menos del 20 % de los personajes de una misión debería mantener el Caos bajo»;
  - el Caos cambia el final y trae «más enemigos, más ratas o escenas, objetos y conversaciones distintas»;
  - matar a los lobos (Wolfhounds) no cuenta para el Caos; los lobos sí pueden detectarte y descubrir cadáveres; el cadáver de un lobo cuenta como «cadáver encontrado»;
  - los Weepers cuentan para la detección y suben el Caos si los matas; las muertes de trampas reprogramadas (torres, pilones de arco, muros de luz) también cuentan;
  - un inconsciente mal escondido puede ser encontrado; y cuenta como muerte tuya si cae desde altura, se ahoga, lo alcanza una explosión o un fuego cercano, o **se lo comen las ratas** si lo dejas en una calle o un callejón.

  [Prensa, cita de un post oficial] — [PC Gamer](https://www.pcgamer.com/dishonored-chaos-guide-stealth-no-detection-explanation)
- **Esconder cuerpos.** Una guía recomienda contenedores, sitios altos o rincones oscuros. Si dejas un cuerpo a la vista, los guardias lo encuentran, dan la alarma y empiezan a investigar, y el Caos sube. [Guía] — [CyberPost](https://cyberpost.co/?p=318259) [sin verificar: la web rechaza peticiones automáticas]
- **Cuerpos inconscientes y ratas (D2).** Las fuentes no coinciden.
  - La wiki dice que si las ratas que aparecen solas se comen a alguien inconsciente, cuenta como muerte tuya; si son ratas que ya estaban en el mapa, no cuenta. [sin verificar: la web rechaza peticiones automáticas]
  - En Steam, un jugador cree que en D1 no contaba; otro responde que en D1 las ratas naturales sí contaban («un problema famoso») y que en D2 también; un tercero distingue entre ratas naturales e invocadas. [verificado: https://steamcommunity.com/app/403640/discussions/0/3032599880801417936]
  - Para D1 lo zanja el post oficial: un inconsciente al alcance de las ratas en la calle «puede acabar limpiado, y cuenta como muerte para el jugador». [verificado: https://www.pcgamer.com/dishonored-chaos-guide-stealth-no-detection-explanation/]

  [Wiki] — [Dishonored Wiki](https://dishonored.fandom.com/wiki/File:Rats.png); [Foro, sin consenso] — [Steam](https://steamcommunity.com/app/403640/discussions/0/3032599880801417936)
- **Lo que cambió en Dishonored 2 (Harvey Smith, codirector creativo).** Los finales de D1 «eran un poco binarios»; en D2 hay un sistema procedural con muchas combinaciones, cada una con versión de Caos alto y bajo. La gente dijo que era simplista «mata a menos del 20 % y tienes Caos bajo», así que en D2 cada personaje pesa distinto: matar a uno inocente empuja más hacia el Caos alto que matar a uno «malo» (el Corazón te dice quién es quién). [Entrevista] — [PC Gamer](https://pcgamer.com/harvey-smith-talks-chaos-open-worlds-and-the-differences-between-dishonored-2-and-prey) [corregido: https://www.pcgamer.com/harvey-smith-talks-chaos-open-worlds-and-the-differences-between-dishonored-2-and-prey/ — lo de «más ratas con Caos alto» no es de Smith, es del post oficial de D1; la queja de la crítica era sobre la regla del 20 %] · [Inverse](https://www.inverse.com/article/21284-dishonored-2-harvey-smith-interview) [corregido: https://www.inverse.com/article/21284-dishonored-2-harvey-smith-interview — la entrevista de Inverse no habla del Caos]
- **La altura como escondite.**
  - Una reseña larga dice que la verticalidad cumple la función que tenían las sombras en Thief: en cuanto estás por encima de las cabezas de los enemigos, no te ven.
  - La misma reseña dice que asomarse desde una esquina no te delata mientras el cuerpo siga tras la cobertura.

  [Reseña de comunidad] — [RPG Codex](https://rpgcodex.net/content.php?id=8587) [sin verificar: la web rechaza peticiones automáticas]
- **Lo que dicen los jugadores.**
  - El hilo de Dishonored 2 citado trata de que la detección es demasiado rápida («casi instantánea»). Un solo usuario aconseja la verticalidad porque «a la IA le cuesta mirar arriba»; otros dicen que D2 ve mucho más lejos que D1 y que lo prefieren así. [corregido: https://steamcommunity.com/app/403640/discussions/0/217691032444885374 — es la opinión de un usuario, no un consenso de varios hilos]
  - Que el sigilo no te hace invisible y que los guardias te oyen a través de techos y suelos: el hilo de D2 no lo dice. En un hilo de D1, un usuario avisa de que si andas sin agacharte por encima de ellos te oyen, y que agachado eres casi silencioso. [corregido: https://steamcommunity.com/app/205100/discussions/0/152392549354586753/ — la fuente es de D1, no de D2]

  [Foro] — [Steam D2](https://steamcommunity.com/app/403640/discussions/0/217691032444885374)
- **Sombras.** En D1 importan poco: lo que más cuenta es tener cobertura entre tú y el enemigo o no estar a su misma altura; la distancia también, y conviene asomarse poco y rápido. Agachado eres «casi silencioso»; los guardias se fían de la vista y el oído. [Foro, dos hilos coinciden] — [Steam 1](https://steamcommunity.com/app/205100/discussions/0/617321352242451759/) [verificado: https://steamcommunity.com/app/205100/discussions/0/617321352242451759/] · [Steam 2](https://steamcommunity.com/app/205100/discussions/0/152392549354586753/) [corregido: https://steamcommunity.com/app/205100/discussions/0/152392549354586753/ — no dice que de pie te vean desde más lejos; dice que agachado eres casi silencioso]
- **Detección rápida.** Un jugador dice que los guardias lo ven «prácticamente al instante» aunque esté a oscuras; otro le responde que en sombra y a buena distancia suele estar a salvo. El hilo trata de **Dishonored 1**, no de D2, y no da la cifra de un segundo. [Foro, anecdótico] — [Escapist](https://forums.escapistmagazine.com/threads/stop-detecting-me-dishonored-help.141305/) [corregido: https://forums.escapistmagazine.com/threads/stop-detecting-me-dishonored-help.141305/ — es Dishonored 1 y sin cifra]

### Inferencias
- El Caos funciona como **consecuencia a medio plazo con un umbral**: no castiga cada muerte en el momento. Para Mistborn, que «un cadáver encontrado da la alarma» es la consecuencia inmediata. Un contador al estilo del Caos (cadáveres encontrados y alarmas por zona o noche) podría ser la consecuencia a medio plazo, por ejemplo más patrullas o más faroles encendidos al día siguiente. Se puede dejar para el sistema de progresión. La regla oficial de D1 es un porcentaje simple (20 %), y Arkane la hizo más fina en D2 porque se vio simplista.
- La polémica de las ratas avisa de algo: **si el juego cuenta muertes o cadáveres, el jugador tiene que poder ver qué contó y por qué.** El post oficial de D1 tuvo que listar más de diez formas en que un inconsciente acaba contando como muerte.
- Lo de que «los guardias no miran arriba» es el mismo riesgo que tiene hoy Mistborn, donde por encima de 2,5 m el guardia se queda mirando. Funciona como escondite, pero sin un contrapeso convierte la altura en un lugar siempre seguro (ver Batman). En Dishonored es la opinión de un jugador, no una regla confirmada.

### Lagunas
- No encontré fuentes sobre las **distracciones** de Dishonored (lanzar botellas u objetos): ni radio, ni reacción, ni límites.
- No hay cifras oficiales de vista o altura de detección. El post oficial se leyó entero (en la copia de PC Gamer) y no las da.
- Blink y Far Reach ya están en R05. No encontré nada nuevo sobre cómo reaccionan los guardias a un teletransporte visto.
- Sin verificar por bloqueo: los pasos de 6 y el umbral de 390 (wiki de fandom), la guía de CyberPost y la reseña de RPG Codex.

## Batman Arkham (modo depredador): gárgolas, miedo y cómo las secuelas castigan quedarse posado

### Conclusión
En Asylum las gárgolas eran el escondite casi absoluto y los enemigos se ponían cada vez más nerviosos a medida que caían sus compañeros. Cada secuela añadió contramedidas contra quedarse posado: gafas térmicas (City) e inhibidores y escáneres del modo detective, médicos que reaniman, torretas y minas que los enemigos colocan **también en los puntos altos** (Knight). La lección es que **posarse debe tener respuesta**, no estar prohibido.

### Hallazgos con fuente
- **Asylum.** Muchas zonas tienen gárgolas de piedra en alto. Batman sube con el gancho, ve la zona desde arriba y desde ahí planea para atacar o se cuelga boca abajo para atrapar a un enemigo. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Batman:_Arkham_Asylum) [verificado: https://en.wikipedia.org/wiki/Batman:_Arkham_Asylum]
- **Asylum.** El modo detective muestra el ritmo cardiaco y el estado de ánimo de cada enemigo (tranquilo, nervioso…) para medir la amenaza antes de actuar. [Prensa, avance] — [GamesRadar](https://gamesradar.com/batman-arkham-asylum-hands-on/2) [verificado: https://www.gamesradar.com/batman-arkham-asylum-hands-on/2/]
- **Asylum.** «Cuantos más guardias desaparecen, más se asustan los demás. Y nerviosos son mucho más peligrosos: a menudo disparan a ciegas a las sombras.» [Prensa, avance] — [GamesRadar](https://www.gamesradar.com/batman-arkham-asylum-hands-on/2/) [verificado: https://www.gamesradar.com/batman-arkham-asylum-hands-on/2/]. Wikipedia añade que eliminar a sus compañeros sube su nivel de miedo y cambia su conducta, por ejemplo con nuevas rutas de patrulla [verificado: https://en.wikipedia.org/wiki/Batman:_Arkham_Asylum]. Fuente antes citada: [Epic Games Store](https://store.epicgames.com/news/the-verbs-and-villains-that-shape-rocksteady-s-batman-arkham-asylum) [sin verificar: la web rechaza peticiones automáticas]
- **Rocksteady sobre el modo depredador.** Sefton Hill (director): gran parte del desarrollo se dedicó a «dar poder al jugador y darle muchas formas de jugar, sobre todo con el modo depredador invisible y sus técnicas, y dejarle elegir cómo enfocar cada situación». En la misma entrevista se le pregunta por la crítica de que era «demasiado tentador quedarse siempre en el modo detective» (R17), y responde que escucharán esa crítica. [Entrevista] — [Game Developer](https://www.gamedeveloper.com/business/rocksteady-s-sefton-hill-unmasks-i-batman-arkham-asylum-i-) [verificado: https://www.gamedeveloper.com/business/rocksteady-s-sefton-hill-unmasks-i-batman-arkham-asylum-i-]. Paul Crocker (diseño narrativo): el depredador invisible está pensado para «hacerte sentir Batman»; puedes entrar a golpes, pero «es más divertido cazarlos uno a uno». [Entrevista] — [Engadget](https://www.engadget.com/2009-05-29-interview-paul-crocker-of-rocksteady-on-batman-arkham-asylum.html) [verificado: https://www.engadget.com/2009-05-29-interview-paul-crocker-of-rocksteady-on-batman-arkham-asylum.html]
- **City: gafas térmicas.**
  - Los matones con gafas térmicas te ven escondido en una gárgola. Hay una mejora que lo anula, pero llega tarde, así que hay que ir rápido de gárgola en gárgola.
  - En la dificultad máxima, las gafas también inutilizan el humo de las granadas y de los extintores rotos.

  [Wiki/guía] — [Arkham City Wiki: Wonder City](https://arkhamcity.fandom.com/wiki/Walkthrough:Wonder_City) [sin verificar: la web rechaza peticiones automáticas]
- **City: derribos con humo.** Se puede derribar dentro del humo a un enemigo con gafas térmicas, pero solo si eres rápido: «si le das más de un segundo para reaccionar, enciende las gafas y el derribo no funciona». [Foro, guía de un usuario] — [Steam](https://steamcommunity.com/app/200260/discussions/0/4030223998577020120/) [verificado: https://steamcommunity.com/app/200260/discussions/0/4030223998577020120/]
- **City: inhibidor.** Un enemigo con inhibidor deja el modo detective casi inútil. Las guías aconsejan eliminarlo el primero. [Wiki/guía] — [Arkham City Wiki: The Museum](https://arkhamcity.fandom.com/wiki/Walkthrough:The_Museum) [sin verificar: la web rechaza peticiones automáticas]
- **Knight: enemigos que se adaptan.** «En cuanto caen unos cuantos enemigos, los demás se dan cuenta de tu presencia y cambian sus patrullas y su conducta para pillarte»; los enemigos van recibiendo aparatos a lo largo de la historia. [Guía] — [Gamer Guides](https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences) [corregido: https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences — la guía no dice «mucho más atentos a tus trucos» ni que en los juegos anteriores se quedaran desconcertados al subir a la gárgola]
- **Knight: aparatos de los enemigos** [Guía] — [Gamer Guides](https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences) [verificado: https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences]:
  - **escáner del modo detective:** te localiza si dejas el modo detective puesto demasiado tiempo; una barra en pantalla avisa de cuánto te queda;
  - **inhibidor del modo detective:** lo deja inservible hasta que eliminas a quien lo lleva;
  - **minas de proximidad:** cuando saben que estás, las ponen «tanto en el suelo como en los puntos altos sobre las zonas de depredador»;
  - **torretas:** las montan cuando ya saben que estás; se pueden sabotear sus cajas con el disruptor para que maten al primero que las abra.
- **Knight: médicos.** Los médicos protegen a otros enemigos con campos eléctricos y reaniman a los inconscientes. [Enciclopedia] — [Wikipedia](https://en.wikipedia.com/wiki/Arkham_Knight) [verificado: https://en.wikipedia.org/wiki/Batman:_Arkham_Knight]. En el reto «Revive and Shine», el médico reanima a cualquier aliado inconsciente que encuentre. [Guía] — [Prima](https://primagames.com/eguides/batman-arkham-knight-eguide/ar-challenges/predator-challenges/13-revive-and-shine) [sin verificar: la web rechaza peticiones automáticas]
- **Knight: otras amenazas.** Entre los enemigos de algunos retos hay inhibidores del modo detective y minas. [Guía; el buscador lo atribuyó a TrueAchievements sin dejar claro qué página] — [TrueAchievements](https://www.trueachievements.com/game/Batman-Arkham-Knight/walkthrough/19) [sin verificar: la web rechaza peticiones automáticas; Gamer Guides lo confirma, ver arriba]
- **Knight: derribo múltiple por miedo.** Batman puede reducir **hasta a cinco enemigos** seguidos si no le han detectado; el tiempo se ralentiza tras cada derribo para elegir al siguiente. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Batman:_Arkham_Knight) [verificado: https://en.wikipedia.org/wiki/Batman:_Arkham_Knight]. Una guía lo usa para quitarse primero a los médicos (a los dos si está mejorado). [verificado: https://www.gamerguides.com/batman-arkham-knight/guide/walkthrough/campaign-walkthrough/arkham-knight-hq]. La táctica de tres pasos (colgar a uno, moverte durante el pánico, volver arriba y eliminar a la mitad), que un derribo silencioso lo recargue y que no funcione contra los brutos [sin verificar: la guía de Prima rechaza peticiones automáticas]. [Guía] — [Prima: combate](https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/standard-combat) · [Gamer Guides: Arkham Knight HQ](https://www.gamerguides.com/batman-arkham-knight/guide/walkthrough/campaign-walkthrough/arkham-knight-hq)
- **Knight: imitar la voz.** El sintetizador de voz permite dirigir a los enemigos por la zona de depredador. El dispositivo de hackeo crea distracciones con generadores, consolas, escaleras mecánicas y puertas. [Guía] — [Gamer Guides](https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences) [corregido: https://www.gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/predator-sequences — la guía no habla de trampas en cajas de armas; lo que el disruptor sabotea son las cajas de las torretas]

### Inferencias
- **Escalera de contramedidas** para posarse en Mistborn, sin prohibirlo:
  - (a) Un guardia que encuentra un cadáver registra **también hacia arriba**: farolas y aleros cercanos.
  - (b) Más adelante, guardias con farol de mano o ballesta en las zonas importantes, que cumplen el papel de las gafas térmicas.
  - (c) Un tipo de enemigo «médico» que despierta a los aturdidos. Encaja con que el aturdimiento por moneda dure 1,2–3 s.
  - (d) Nuevo, con fuente: Arkham Knight deja que los enemigos alertados **pongan minas en los puntos altos**. El equivalente en Mistborn sería una trampa en las farolas o aleros (por ejemplo, una campanilla o un cebo que suena si te posas). Es idea propia.
- El nerviosismo creciente de Asylum se puede pasar a los guardias: cuantos más compañeros caídos o desaparecidos, más nerviosos están. Por ejemplo, patrullas de dos o más alarmas. Encaja con la alarma real de 42 m que ya existe. Asylum añade un riesgo: el guardia nervioso **dispara a ciegas a las sombras**.
- El derribo múltiple por miedo (hasta cinco, con el tiempo ralentizado) muestra una forma de **dosificar un poder fuerte con condiciones de sigilo**: solo si no te han detectado. Pensar en una ráfaga de varias monedas que se cargue con eliminaciones silenciosas podría servir, pero no hay fuente que lo apoye para Mistborn: es idea propia, y la regla de recarga de Knight no se pudo verificar.

### Lagunas
- **Corregido:** antes se decía que no había fuente de trampas en los puntos altos. Sí la hay: en Arkham Knight los enemigos ponen minas de proximidad también en los puntos altos (Gamer Guides). Sigue sin fuente que en algún Arkham **se derribe a tiros** una gárgola.
- Sin cifra de recarga del derribo múltiple por miedo; el número de enemigos (hasta cinco) sí está.
- Sin fuente sobre qué hacen exactamente los enemigos al encontrar a un compañero inconsciente en Asylum o City (gritos, búsqueda).
- No encontré una entrevista de Rocksteady que hable de las gárgolas como herramienta de diseño del depredador.
- Sin verificar por bloqueo: las wikis de Arkham City (gafas térmicas, inhibidor), Prima y TrueAchievements.

## Mark of the Ninja (Klei): luz binaria, sonido visible y reglas de transparencia

### Conclusión
Mark of the Ninja hace que el jugador vea el sistema por dentro. La luz es binaria y el sonido se dibuja como un círculo que coincide exactamente con su alcance. Incluso antes de romper una luz, el juego muestra hasta dónde llegará el ruido. Nels Anderson resumió el diseño en cinco «herejías»; las dos primeras son la transparencia: el jugador ve todo lo que importa, y el guardia solo cambia de conducta con una señal visible.

### Hallazgos con fuente
- «A diferencia de la mayoría de juegos de sigilo, con su medidor de visibilidad, en Mark of the Ninja la luz y la oscuridad son totalmente binarias». El aspecto del personaje lo dice al momento: oculto, negro con detalles rojos; en la luz, a todo color. Matiz: «si estás justo en el borde del campo de visión de un guardia, te verá de refilón» y se acercará rápido, pero sin alerta total. El objetivo es el «juego intencionado». [Prensa, cita de Nels Anderson] — [PC Gamer](https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/) [verificado: https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/] · [Game Developer](https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules) [verificado: https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules — se añade el matiz del borde del campo de visión]
- **Las cinco «herejías»**, según el resumen de la charla en Game Developer (PC Gamer coincide):
  1. **Sistema de sigilo transparente:** luz binaria, y en pantalla todo lo demás: el límite del campo de visión del guardia y el anillo de hasta dónde llega un sonido, por ejemplo el de **romper una luz, antes de romperla**.
  2. **IA transparente:** tres niveles claros de alerta, con señales de qué los provoca y qué hace el guardia (correr al último sitio donde te vio, marcado con una silueta, o ir a mirar donde oyó un ruido). «Si la conducta de un guardia cambia, el jugador tiene que entender al instante qué la provocó».
  3. **Poca distancia entre intención y ejecución:** apuntar en 2D es difícil, así que el «apuntado con foco» **detiene el tiempo** y no gasta recursos. Lo probaron con un medidor «y era horrible».
  4. **Consecuencias limitadas al fallar:** un punto de control entre cada encuentro importante, porque repetir esperas largas aburre y lleva a «estrategias degeneradas».
  5. **Niveles menos abiertos:** los niveles abiertos «eran terribles»; el tamaño ideal de un encuentro en 2D es la pantalla más 0,5–0,75 pantallas en cada dirección.

  Las dos fuentes coinciden. [Prensa] — [PC Gamer](https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/) [verificado: https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/]; [Game Developer](https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules) [corregido: https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules — se ponen los nombres reales de las cinco herejías y lo que dice cada una]; [Wiki, resumen de la charla de la GDC 2013] — [Mark of the Ninja Wiki](https://markoftheninja.fandom.com/wiki/User_blog:JAlbor/GDC_2013:_Mark_of_the_Ninja_and_the_Five_Genre_Heresies) [sin verificar: la web rechaza peticiones automáticas]
- **Sonido visible.** Los sonidos, como correr, se dibujan como «un círculo que se expande rápido». El pie de una captura dice que se ve cuánto ruido hará lanzar un objeto y que, si hay un enemigo dentro, puede alertarse. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Mark_of_the_Ninja) [corregido: https://en.wikipedia.org/wiki/Mark_of_the_Ninja — la versión actual no habla de anillos de color ni de diámetro = volumen; el dato de que el círculo coincide con el alcance es de la entrevista de Game Informer]
- **De dónde salió el sonido visible.** Anderson: «surgió de que la gente no entendía el juego». Al principio solo había un leve indicio; después, un efecto igual para todos los ruidos aunque el juego ya simulaba alcances distintos; al final «hicimos que el efecto coincidiera exactamente con el radio del ruido y, de golpe, la gente lo entendió». No estaba en el primer documento de diseño. [Entrevista] — [Game Informer](https://www.gameinformer.com/b/features/archive/2012/10/15/afterwords-mark-of-the-ninja.aspx) [verificado: https://www.gameinformer.com/b/features/archive/2012/10/15/afterwords-mark-of-the-ninja.aspx] · [Destructoid](https://www.destructoid.com/interview-defining-2d-stealth-in-mark-of-the-ninja/) [sin verificar: la web rechaza peticiones automáticas]
- **Cómo reacciona el guardia.** Según Wikipedia:
  - si oye algo o te ve de refilón, sospecha: muestra un signo de interrogación y te busca hasta convencerse de que no estás;
  - si te ve sin duda o **encuentra un cuerpo**, da la alarma: avisa a todos los de la zona y ya no vuelven a sus rutas de antes;
  - si te detectan y sigues oculto un tiempo fijo, vuelven a sus rutas;
  - la exclamación, el grito, el tropiezo y los disparos a lo loco son la reacción al **terror** (por ejemplo, un cadáver colgado o lanzado contra ellos), no a detectarte.

  [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Mark_of_the_Ninja) [corregido: https://en.wikipedia.org/wiki/Mark_of_the_Ninja — antes se atribuía a la detección la reacción que el juego reserva al terror]
- **Romper luces.** El jugador puede apagar fuentes de luz [verificado: https://en.wikipedia.org/wiki/Mark_of_the_Ninja]. El juego muestra antes de romper una luz el anillo de hasta dónde llegará el ruido [verificado: https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules]. Una reseña cuenta una jugada: poner una mina en el suelo, romper con un dardo la bombilla de encima, y el guardia «viene a investigar» y pisa la mina. [Reseña] — [PC Gamer](https://www.pcgamer.com/review/mark-of-the-ninja-review/) [verificado: https://www.pcgamer.com/review/mark-of-the-ninja-review/]
- **Altura sin protección mágica.** Una guía avisa de que no saltes a una zona iluminada solo porque estás por encima del guardia: estar arriba no protege si hay luz. También avisa de que un sitio oscuro puede iluminarse si se mueve una luz o un guardia. [Guía] — [Pixel Twelve](https://pixeltwelve.com/guides/mark-of-the-ninja-stealth-guards-light-vents) [verificado: https://pixeltwelve.com/guides/mark-of-the-ninja-stealth-guards-light-vents]
- **Postmortem (Jamie Cheng y Nels Anderson, Game Developer Magazine, febrero de 2013)** [verificado: https://media.gdcvault.com/GD_Mag_Archives/GDM_February_2013.pdf]:
  - el sigilo tiene cuatro elementos centrales: **observar, planear, ejecutar, reaccionar**;
  - «en NINJA el sigilo es totalmente binario: o estás oculto o estás iluminado, y ya está», frente a la gema de luz y otros medidores analógicos;
  - el juego «vive o muere por su pulido»: «mover una sola luz un par de casillas puede convertir un encuentro aburrido en interesante», y poner cuatro guardias donde caben tres lo vuelve «casi imposible»;
  - hicieron pruebas con jugadores dos veces por semana, y según lo que veían cambiaban la posición de las luces para destacar la mecánica de luz y oscuridad;
  - los primeros meses persiguieron cadenas de causa y efecto (fuego que se propaga, enemigos que reaccionan a todo) y «nada de eso era divertido».
- **Fuentes primarias:**
  - GDC 2013: «Of Choice and Breaking New Ground: Designing Mark of the Ninja» (Nels Anderson) — [GDC Vault](https://www.gdcvault.com/play/1017791/) [verificado: https://www.gdcvault.com/play/1017791/ — solo la ficha; el vídeo no se vio];
  - GDC 2013, Independent Games Summit: «How We Created Mark of the Ninja Without (Totally) Losing Our Minds» (Jeff Agala y Jamie Cheng) — [GDC Vault](https://gdcvault.com/play/1017964/) [verificado: https://gdcvault.com/play/1017964/ — solo la ficha; trata de producción (16 meses sin horas extra), no de mecánicas];
  - postmortem en Game Developer Magazine, febrero de 2013 — [PDF](https://media.gdcvault.com/GD_Mag_Archives/GDM_February_2013.pdf) [verificado: leído, ver arriba].

### Inferencias
- **La moneda debería dibujar su anillo de ruido** al chocar: un círculo en el suelo de 8–20 m, el alcance que ya tiene el tintineo. Mark of the Ninja va más allá: enseña el anillo **antes** de actuar (al apuntar a una luz). En Mistborn, al apuntar con Shift se podría previsualizar el anillo del choque. Así la distracción se puede planear. Coste en la HD 620: un decal o un anillo de partículas, mínimo. Esto es inferencia, no está medido.
- El anillo debe coincidir **exactamente** con el alcance real del oído del guardia; Klei cuenta que el efecto solo funcionó cuando lo hicieron coincidir con el radio.
- La luz de Mistborn hoy es continua (`player_visibility` de 0,38 a 1,0, más luz con una farola a menos de 10 m). Mark of the Ninja indica que, para jugar con intención, el jugador debe saber **si está en luz o no**, no un número. Propuesta: radio de luz de la farola visible y nítido, y una lámpara rota que cambie ese estado de forma evidente.
- La regla «el guardia solo cambia con una señal visible» ya se cumple en buena parte con `?` y `!`. Debe aplicarse también a la lámpara rota: si un guardia se da cuenta, tiene que verse.
- Mark of the Ninja separa la reacción de **sospecha** (`?`, buscar) de la de **terror** (gritar, tropezar, disparar a lo loco). Un cadáver con una moneda clavada podría provocar terror y no solo alarma. Es idea propia.

### Lagunas
- **Resuelto en parte:** romper luces. Hay fuente de que se puede, de que el anillo de ruido se ve antes y de que un guardia va a investigar. Sigue sin fuente si el guardia vuelve a encender la luz o cuánto investiga.
- Sin fuente sobre los objetos de distracción o de terror y sus radios.
- Sin cifra del «tiempo fijo» de búsqueda antes de volver a la patrulla.

## Hitman (2016 a 3): la moneda como distracción, cadáveres y acciones ilegales

### Conclusión
En Hitman la moneda es la distracción estándar: al lanzarla cerca de un NPC, este se gira a investigar el ruido, y el guardia puede recogerla y volver a su puesto. Cualquier cuerpo encontrado, incluso inconsciente, provoca una búsqueda y quita la calificación de Asesino Silencioso. El exceso de poder de la moneda es un tema conocido. Que un NPC que **te ve lanzarla** te grite sin investigar no se pudo verificar.

### Hallazgos con fuente
- Las monedas «casi siempre» hacen que cualquiera que esté cerca vaya a investigar, y te dejan pasar. Encender radios o inundar lavabos también saca al guardia de su puesto. [Guía] — [VideoGamer](https://www.videogamer.com/?p=130083) [sin verificar: la página da 404]
- Las monedas «se lanzan cerca de cualquier NPC y se gira a investigar el ruido». En la partida del autor, el guardaespaldas «recogió mi moneda, volvió a donde debería estar su protegido y decidió que no pasaba nada raro». El titular («el arma más letal de Hitman es una moneda») es figurado: se refiere a su valor como distracción. [Prensa] — [Kotaku](https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113) [verificado: https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113]
- En Hitman 2, si un NPC te ve soltar o lanzar un objeto, te grita pero no va a investigar. [Guía de comunidad de speedrun] — [speedrun.com](https://www.speedrun.com/hitman_2/guides/q27xs) [sin verificar: la web rechaza peticiones automáticas]
- En Hitman 3, «incluso los cuerpos inconscientes despiertan sospechas y provocan una búsqueda». Asesino Silencioso exige que no se encuentre ningún cuerpo. [Guía] — [DBLTAP](https://dbltap.com/posts/hitman-3-silent-assassin-requirements-01exd43krjht) [verificado: https://dbltap.com/posts/hitman-3-silent-assassin-requirements-01exd43krjht]
- En Hitman 3 caben como máximo dos cuerpos por armario o contenedor, y los cuerpos a la vista llaman la atención de guardias, personal y civiles. [Guía] — [GamePressure](https://www.gamepressure.com/hitman-iii/bodies-how-to-get-rid-of-them/zee225) [verificado: https://www.gamepressure.com/hitman-iii/bodies-how-to-get-rid-of-them/zee225]
- En Blood Money, Asesino Silencioso exige esconder los cuerpos de aturdidos y muertos (ninguno a la vista al final), que nadie te vea aturdir, matar o esconder un cuerpo, y matar solo a los objetivos; con los guardias se puede preparar un «accidente», aunque es arriesgado. [Guía] — [GamePressure](https://www.gamepressure.com/hitmanbloodmoney/silent-assassin-rank-how/zbbcc3) [corregido: https://www.gamepressure.com/hitmanbloodmoney/silent-assassin-rank-how/zbbcc3 — la guía no dice que los guardias se vuelvan más cautos ni que los cuerpos de accidentes «no cuenten»]
- En Hitman 3, un guardia solo investiga un sabotaje si te ve o te oye hacerlo. [Wiki de tropos] — [TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Videogame/Hitman3) [sin verificar: la web rechaza peticiones automáticas]
- En Hitman 2: Silent Assassin, los guardias parecen tener un «campo invisible» alrededor, o se cierra la planta entera, o ambas cosas. [Wiki de tropos] — [TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Videogame/Hitman2SilentAssassin) [sin verificar: la web rechaza peticiones automáticas]
- En un speedrun de Blood Money, el corredor explica: «la moneda en esta partida está muy rota. Cuando lanzas una moneda a la gente y no te ven sostenerla, simplemente hacen lo siguiente de su rutina de patrulla», y así manipula a casi cualquier guardia. [Prensa] — [PC Gamer](https://www.pcgamer.com/uk/hitman-blood-money-speedrun-devolves-into-hilarity-with-the-help-of-a-magic-coin/) [verificado: https://www.pcgamer.com/uk/hitman-blood-money-speedrun-devolves-into-hilarity-with-the-help-of-a-magic-coin/ — se añade la cita]

### Inferencias
- **Que el guardia recoja la moneda** resuelve dos problemas de Mistborn a la vez:
  - limita repetir la distracción en el mismo sitio;
  - gasta el recurso, porque hay 100 monedas finitas y el director decidió que recuperar monedas no es mecánica de sigilo. Una moneda en el bolsillo de un guardia se pierde, o se recupera tirando de él con Hierro, lo que lleva a otro problema.

  Kotaku cuenta un caso en que el guardia la recogió; no hay fuente de que la recoja siempre: es una propuesta.
- **Lanzamiento visto ≠ distracción.** Si el guardia ve de dónde sale la moneda, pasa a sospecha hacia **ti**, no hacia el punto del impacto. Esto evita que la moneda sea una distracción gratis delante de sus narices. La regla de Hitman 2 no se pudo verificar, pero el speedrun de Blood Money muestra el caso contrario: si no te ven con la moneda, la distracción es casi infalible.
- Hitman distingue a los muertos que parecen accidente (Blood Money permite «accidentes» con los guardias). En Mistborn, un guardia que cae de un tejado tras un empujón podría contar como «accidente» frente a uno con una moneda clavada. Es una idea, sin fuente aplicada.

### Lagunas
- No encontré **radio de ruido** de la moneda ni límite de NPC que acuden en Hitman 2016–3. Tampoco si el «instinto» muestra el radio. La wiki de la moneda clásica no se pudo leer: [Hitman Wiki](https://hitman.fandom.com/wiki/Classic_Coin) [sin verificar: la web rechaza peticiones automáticas].
- Sin fuente sobre qué hace exactamente el guardia que encuentra un cuerpo en 2016–3: si llama a seguridad, si la zona se cierra o si escoltan al objetivo. Solo consta que provoca una búsqueda (Hitman 3).
- Sin fuente de IO Interactive sobre la moneda o los cuerpos; todo lo verificado es de guías y prensa.

## Splinter Cell: Chaos Theory: disparar a las luces y medidores de luz y ruido

### Conclusión
Chaos Theory tiene, además del medidor de luz, un **medidor de ruido frente al ruido ambiente**: si haces menos ruido que el entorno, no te oyen. Un cuerpo solo da la alarma cuando lo encuentra un guardia que patrulla o una cámara. Los guardias **notan las luces disparadas o apagadas** y encienden bengalas en zonas oscuras para buscarte; con las alarmas se ponen chaleco y casco y cortan accesos.

### Hallazgos con fuente
- **Medidor de ruido.** Mide tu ruido junto con el ruido ambiente; «es importante que Sam haga menos ruido que su entorno, o los guardias le oirán». Cuanto más ruido haces, más sube el estrés de los guardias a lo largo del nivel. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) [verificado: https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory] · [Wiki] — [Giant Bomb: Sound Meter](https://giantbomb.com/wiki/Concepts/Sound_Meter) [sin verificar: la web rechaza peticiones automáticas]
- Una **marca blanca** en el medidor de ruido muestra el ruido ambiente. Mientras no la superes, no te detectan. [Enciclopedia/wiki, según el resumen del buscador] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) [corregido: https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory — Wikipedia no menciona la marca blanca, solo la regla de hacer menos ruido que el entorno] · [Giant Bomb](https://giantbomb.com/wiki/Concepts/Sound_Meter) [sin verificar: la web rechaza peticiones automáticas]
- **Medidor de visibilidad.** Está dividido en cuatro tramos. Una reseña critica que da a entender que en el tramo más oscuro estás a salvo, y no es verdad; pide que responda de forma más lineal. La misma reseña dice que disparar a ventanas, incluso con munición subsónica y silenciador, hace que los guardias corran directos hacia ti y no hacia la distracción. [Reseña de usuario] — [Backloggd](https://www.backloggd.com/u/Uni/review/91469/) [sin verificar: la web rechaza peticiones automáticas]
- **Luces y guardias.** Los guardias detectan cambios en el entorno: escáneres hackeados, **luces disparadas o apagadas**, puertas abiertas, materiales cortados. También «encienden bengalas en entornos oscuros para intentar descubrir dónde se esconde el jugador», mueven muebles para cubrirse y flanquean en equipo. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) [verificado: https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory]
- **El OCP.** La pistola lleva un emisor que apaga luces, cámaras y otros aparatos electrónicos **durante un tiempo**; una luz verde indica acierto y una roja fallo, y en los dos casos hay que esperar a que se recargue. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) [verificado: https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory]
- **Romper una luz.** En un diario de juego, el autor enciende sin querer una luz con detector de movimiento; un guardia va a ver por qué se encendió y así puede pasar. Más adelante dispara a las luces; un guardia al que atrae con un silbido «mira la luz» antes de seguir. [Prensa, diario de juego] — [GameGrin](https://www.gamegrin.com/articles/splinter-cell-chaos-theory-diaries-part-two/) [corregido: https://www.gamegrin.com/articles/splinter-cell-chaos-theory-diaries-part-two/ — el guardia que investiga lo hace por una luz que se encendió, no por una disparada; con las luces disparadas, el guardia la mira antes de actuar]
- **Reacción en cadena.** Si electrocutas a un soldado junto a una luz y otro soldado lo tenía a la vista, este se alerta y puede dar la alarma. [Guía] — [GameSpot](https://gamespot.com/articles/tom-clancys-splinter-cell-chaos-theory-walkthrough/1100-6121234/) [sin verificar: la web rechaza peticiones automáticas]
- **Cuerpos y alarma.**
  - En Chaos Theory, un cuerpo solo da la alarma cuando lo descubre un guardia que patrulla o una cámara; en los juegos anteriores, al salir de una zona el juego buscaba cuerpos en sitios iluminados y, si los había, saltaba la alarma. [verificado: https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory]
  - Un guardia que encuentra a otro inconsciente puede despertarlo. [sin verificar: la web rechaza peticiones automáticas]
  - Se recomienda esconder los cuerpos en sombra profunda o en sitios apartados. [sin verificar: la web rechaza peticiones automáticas]
  - Chaos Theory y Double Agent tienen **cuatro niveles de alarma** en vez de tres. [sin verificar: la web rechaza peticiones automáticas]
  - Demasiadas alarmas ya no terminan la misión automáticamente. [verificado: https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory]

  [Wiki] — [Splinter Cell Wiki: Alarm](https://splintercell.fandom.com/wiki/Alarm); [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory)
- **Lo que cambia con la alarma.** Algunos niveles de alarma hacen que los enemigos se pongan más armadura (chalecos balísticos y cascos), creen cuellos de botella cortando entradas e intenten emboscar a Sam. [Enciclopedia] — [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) [verificado: https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory]. En Pandora Tomorrow se ponen chaleco o casco según el nivel de alarma. [Wiki] — [Splinter Cell Wiki](https://splintercell.fandom.com/wiki/Alarm) [sin verificar: la web rechaza peticiones automáticas]
- **Iluminación moderna.** Clint Hocking, director de Chaos Theory, en una entrevista con FRVR: «con los juegos de sigilo antiguos, por su iluminación precalculada, la luz es muy limpia, legible y comprensible»; con la iluminación difusa y la oclusión ambiental moderna «cuesta mucho saber qué es luz, qué es sombra, qué es oscuridad, qué es seguro y qué es peligroso». [Prensa, cita de entrevista] — [PC Gamer](https://pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read) [verificado: https://www.pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read/ — se añade la cita]

### Inferencias
- **Ruido ambiente.** La ciudad tiene fundiciones y muelle: son zonas donde el tintineo de la moneda y los pasos podrían quedar tapados. Hacer visible el umbral de ruido de la zona da una lectura que el jugador puede aprovechar.
- **El ruido de la moneda debe atraer al punto del impacto, no al tirador**, salvo que el guardia haya visto el lanzamiento. La crítica de la ventana en Chaos Theory (sin verificar), donde los guardias corren hacia el jugador, es el fallo que hay que evitar.
- **Lámpara rota = evento de luz**:
  - un guardia que vea romperse la lámpara pasa a sospecha mirando hacia donde vino la moneda;
  - uno que solo vea la zona a oscuras va a mirar la lámpara;
  - en zonas importantes, un guardia puede **encender una bengala o sacar su farol** para registrar la oscuridad, como en Chaos Theory.

  Coincide con Chaos Theory (Wikipedia) y con Mark of the Ninja (arriba).
- **Escalar el equipo con la alarma** (cascos, cuellos de botella) encaja con Mistborn: los cascos son metal que se puede empujar. La respuesta del enemigo abre una herramienta nueva al Acero, no solo la bloquea.
- **El OCP apaga la luz solo un tiempo y se recarga.** Es otra forma de evitar la oscuridad permanente: la moneda podría romper la lámpara (permanente) y otra acción solo apagarla un rato. Es idea propia.

### Lagunas
- Sin valores numéricos de los tramos de visibilidad ni de la escala de ruido.
- **Resuelto en parte:** los guardias de Chaos Theory sí encienden bengalas en zonas oscuras y notan las luces disparadas (Wikipedia). Sigue sin fuente si vuelven a encender la luz rota.
- Sin verificar por bloqueo: la marca blanca (Giant Bomb), la reseña de Backloggd, la guía de GameSpot y la wiki de alarmas (cuatro niveles, despertar a inconscientes, Pandora Tomorrow).

## Metal Gear Solid V: distracciones, modo reflejo, no letal y enemigos que se adaptan

### Conclusión
MGSV hace que fallar sea interesante. El **modo reflejo** ralentiza el tiempo al detectarte, para neutralizar al guardia antes de la alerta general; está activado por defecto. Los cargadores vacíos son una distracción ilimitada y, en el modo reflejo, dejan KO al instante si se lanzan a la cabeza. El sistema de respuesta adapta el equipo enemigo a tu forma de jugar en tres niveles. Matar suma «puntos de demonio» ocultos que solo cambian el aspecto de Snake.

### Hallazgos con fuente
- **Modo reflejo.** Cuando un enemigo te ve, el juego se ralentiza y te da la oportunidad de «acallar el origen antes de que toda la fuerza enemiga entre en alerta». Está activado por defecto. [Guía] — [Gamer Guides: sigilo y combate](https://gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/stealth-and-combat) [verificado: https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/stealth-and-combat]. Si Snake encadena misiones sin ducharse, la suciedad acorta el reflejo. [Prensa, consejos] — [PC Gamer](https://www.pcgamer.com/metal-gear-solid-5-cheats-tips-tricks-secrets/3) [verificado: https://www.pcgamer.com/metal-gear-solid-5-cheats-tips-tricks-secrets/3/]. Que desactivarlo dé la bonificación «Sin reflejo» [sin verificar: ninguna de las dos páginas lo dice].
- **El reflejo, visto como «espectro de fallo».** Si te ven de verdad, el mundo va a cámara lenta y tienes «muchísimo tiempo»; la vista se centra en quien te vio, su grito de sorpresa parece no oírse para los demás, y si le das en la cabeza con un arma silenciosa no salta la alerta. El autor llama «espectro de fallo» al rango entre el éxito perfecto y el fracaso total, y lo considera bueno porque los momentos más intensos pasan al borde del fallo. [Prensa] — [PC Gamer](https://www.pcgamer.com/metal-gear-solids-failure-spectrum) [verificado: https://www.pcgamer.com/metal-gear-solids-failure-spectrum/]
- **Cargadores vacíos.** Son ilimitados desde el principio y sirven de distracción [verificado: https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/stealth-and-combat]. «En el modo reflejo, equipa un cargador vacío y lánzalo a la cabeza del enemigo alertado. Si aciertas, oirás un "ting" y quedará noqueado al instante»; lanzado detrás de un guardia, hace que se dé la vuelta [verificado: https://www.pcgamer.com/metal-gear-solid-5-cheats-tips-tricks-secrets/3/]. WhatCulture coincide: distraen, y lanzados al enemigo lo aturden o lo dejan KO [verificado: https://whatculture.com/gaming/10-video-game-mechanics-you-totally-ignored-but-shouldnt-have]. El brazo protésico también puede «llamar» golpeando, pero solo a menos de 15 m de un enemigo [verificado: https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/stealth-and-combat]. [Prensa y guías] — [WhatCulture](https://whatculture.com/gaming/10-video-game-mechanics-you-totally-ignored-but-shouldnt-have) · [PC Gamer](https://www.pcgamer.com/metal-gear-solid-5-cheats-tips-tricks-secrets/3)
- **Señuelos.** El normal atrae solo a la vista, el activo añade sonido, y el de aturdimiento eléctrico aturde a quien intenta destruirlo. [Wiki] — [Giant Bomb: Decoy](https://giantbomb.com/decoy/3015-6116/) [sin verificar: la web rechaza peticiones automáticas]
- **Sistema de respuesta enemiga** (preparación del enemigo):
  - si sigues disparando a la cabeza, letal o no, acabarán llevando casco [verificado: https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty];
  - cada adaptación tiene tres niveles, marcados en el mapa con icono blanco, rosa y rojo; las misiones de despliegue las anulan por un tiempo [verificado: https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty];
  - infiltrarte de noche muchas misiones seguidas hace que usen gafas de visión nocturna [sin verificar: la wiki rechaza peticiones automáticas y la guía no lo dice];
  - en el nivel bajo algunos soldados llevan linterna y gafas, y en el alto casi todos [sin verificar: la wiki rechaza peticiones automáticas y la guía no lo dice].

  [Wiki] — [Metal Gear Wiki](https://metalgear.fandom.com/wiki/Revenge_System_(enemy_preparedness)) · [Guía] — [Gamer Guides](https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty)
- **Más adaptaciones, según los jugadores.** En un hilo de Steam, varios usuarios coinciden: «¿Usas tiros a la cabeza? Cogen cascos. ¿Usas gas? Cogen máscaras antigás», y también armadura. [verificado: https://steamcommunity.com/app/287700/discussions/0/527274698151810828]. Minas en los puntos ciegos [sin verificar: el hilo no lo dice y Twinfinite rechaza peticiones automáticas]. [Foro] — [Steam](https://steamcommunity.com/app/287700/discussions/0/527274698151810828) · [Guía] — [Twinfinite](https://twinfinite.net/ps4/metal-gear-solid-v-tpp-guide-advanced-tips-and-tricks/2/)
- **Fallar como parte del juego.** La prensa describe que el juego convierte el fallo en algo divertido. [Prensa, titulares] — [GameSpot](https://www.gamespot.com/articles/how-metal-gear-solid-5-ground-zeroes-revitalises-stealth-by-making-failure-fun/1100-6418681) [sin verificar: la web rechaza peticiones automáticas] · [PC Gamer](https://www.pcgamer.com/metal-gear-solids-failure-spectrum) [verificado: ver arriba]
- **Letal frente a no letal.** Usar munición tranquilizante deja a los enemigos inconscientes en vez de muertos y da **mejor puntuación** al final de la misión [verificado: https://www.gamepressure.com/mgs5thephantompain/ways-to-silently-eliminate-the-enemies/z37b19]. Hay un sistema de «karma» oculto: matar, dañar animales o desarrollar armas nucleares suma **puntos de demonio**; con 20 000 le crece el «cuerno» a Snake en una escena y con 50 000 queda cubierto de sangre para siempre. Las buenas acciones (extraer animales o niños soldado, visitar el zoo) los bajan. Es **solo estético**. [Prensa] — [PC Gamer](https://www.pcgamer.com/metal-gear-solid-5s-hidden-karma-system/) [verificado: https://www.pcgamer.com/metal-gear-solid-5s-hidden-karma-system/]

### Inferencias
- **Contramedidas adaptativas para Mistborn**, todas inferencia:
  - si el jugador mata mucho con monedas a la cabeza, más guardias con casco. El casco es metal, así que el Acero puede quitárselo o empujarlo;
  - si rompe muchas lámparas, más guardias con farol en mano. Ya llevan uno en el cinto;
  - si se posa mucho, guardias que miran arriba o ballesteros.

  Así cada estilo tiene respuesta, sin contadores ocultos. MGSV enseña el nivel de cada adaptación en el mapa; Mistborn podría hacer lo mismo. Encaja con dejar el sistema de progresión para más adelante.
- **El modo reflejo se parece al Foco** (Ctrl con Acero, tiempo bala). Un «reflejo» de 1–2 s al pasar a `!` daría la segunda oportunidad que piden Mark of the Ninja (fallar sin castigo duro) y MGSV. El Foco no es avivar, así que no choca con las decisiones. La duración no tiene fuente: hay que probarla. Mark of the Ninja añade un aviso: su apuntado con foco detiene el tiempo y **no gasta recursos**, porque con medidor «era horrible».
- La moneda contra la cabeza que aturde (MGSV y TLOU2) ya existe en Mistborn: 1,2–3 s. En MGSV el cargador a la cabeza solo deja KO al instante dentro del modo reflejo.
- **Letal frente a no letal sin castigo de juego.** MGSV premia lo no letal con puntuación y marca lo letal solo en el aspecto del héroe. Para Mistborn, donde la moneda puede matar, es un modelo suave: consecuencia visible pero sin bloquear el estilo.

### Lagunas
- Sin duración exacta del modo reflejo ni umbrales numéricos del sistema de respuesta.
- **Resuelto en parte:** cómo trata MGSV lo letal frente a lo no letal (puntuación de misión y puntos de demonio, 20 000 y 50 000). Sin verificar las cifras de puntos por acción.
- Sin verificar por bloqueo: la wiki de Metal Gear (visión nocturna, linternas por nivel), Giant Bomb (señuelos), Twinfinite y GameSpot.

## Assassin's Creed (Unity, Black Flag, Origins): tejados, perfil alto o bajo y objetos que se lanzan

### Conclusión
Assassin's Creed separa las herramientas por destinatario. En Unity, las bombas de petardos atraen a los guardias y la bolsa de dinero atrae a los civiles (lo de los 15 s no se pudo verificar). Origins tiene un brasero de alarma que trae refuerzos de élite y se puede sabotear, y Bayek silba para atraer a un enemigo a su escondite. Los tejados no son un sitio seguro sin más: hay arqueros en ellos.

### Hallazgos con fuente
- **Unity: bombas de petardos.** Atraen a enemigos y aliados al punto de la explosión, por ejemplo para sacar a un centinela de su puesto. [Guía] — [Prima](https://primagames.com/tips/assassins-creed-unity-stealth-tips-cherry-bombs-money-pouch) [sin verificar: la web rechaza peticiones automáticas]. La wiki confirma lo general: un explosivo de distracción que suena muy fuerte y atrae a los guardias que lo oyen [verificado: https://assassinscreedwiki.accesstheanimus.com/wiki/Cherry_bombs]
- **Unity: bolsa de dinero.** Atrae a varios civiles y te da una multitud para mezclarte. Los guardias no acuden, salvo en zonas restringidas. El efecto dura **15 s**. [Guía] — [Prima](https://primagames.com/tips/assassins-creed-unity-stealth-tips-cherry-bombs-money-pouch) [sin verificar: la web rechaza peticiones automáticas]
- **Unity: limitación de los petardos.** «Curiosamente, en Unity los guardias no acuden a las bombas de petardos si están fuera de su campo de visión, aunque las bombas hagan ruido.» [Wiki] — [Assassin's Creed Wiki: Cherry bombs](https://assassinscreedwiki.accesstheanimus.com/wiki/Cherry_bombs) [verificado: https://assassinscreedwiki.accesstheanimus.com/wiki/Cherry_bombs]
- **Unity: bombas de humo.** No incapacitan, solo ciegan, a diferencia de los juegos anteriores. [Guía] — [Prima](https://primagames.com/eguides/assassins-creed-unity-eguide/reference-analysis/tools-ranged-weapons) [sin verificar: la web rechaza peticiones automáticas]
- **Unity: vigías.** Los vigías (tiradores) están sobre todo en tejados, y también en zonas restringidas y balcones. [Guía] — [Prima: arquetipos](https://primagames.com/eguides/assassins-creed-unity-eguide/reference-analysis/enemy-archetypes) [sin verificar: la web rechaza peticiones automáticas]. Antes del lanzamiento, Kotaku recogió un dato oficial (de un resumen publicado en el subreddit de la saga) de que Unity no tendría guardias en los tejados; contradice a la guía. [Prensa] — [Kotaku](https://kotaku.com/there-are-no-rooftop-guards-in-assassins-creed-unity-1606269479) [verificado: https://kotaku.com/there-are-no-rooftop-guards-in-assassins-creed-unity-1606269479]
- **Brotherhood: notoriedad.** Que te pillen matando, saltar por tejados prohibidos o robar una bolsa sube la notoriedad de Ezio; al máximo, los guardias te buscan activamente. Se baja arrancando carteles de «se busca» o sobornando a heraldos (500 florines). [Prensa, guía] — [GamesRadar](https://gamesradar.com/assassins-creed-brotherhood-how-to-be-a-master-assassin/2) [corregido: https://www.gamesradar.com/assassins-creed-brotherhood-how-to-be-a-master-assassin/2/ — la página habla de notoriedad, no de que el perfil alto y la cercanía aceleren la detección]
- **Origins: cadáveres.** A los guardias no les gusta nada encontrar cadáveres; hay que esconderlos en arbustos o hierba alta. [Prensa, consejos] — [Heavy](https://heavy.com/games/2017/10/assassins-creed-origins-tips-tricks-stealth/) [sin verificar: la página ya no existe (410)]
- **Origins: brasero de alarma.** Cuando los enemigos piden refuerzos, acuden **Phylakes**, soldados muy duros. Si llegas al brasero sin que te vean, puedes ponerle una trampa: si luego te descubren, el que intente encenderlo muere y el brasero se destruye. [Prensa, consejos] — [PC Gamer](https://www.pcgamer.com/8-things-i-wish-i-knew-before-playing-assassins-creed-origins) [verificado: https://www.pcgamer.com/8-things-i-wish-i-knew-before-playing-assassins-creed-origins/ — se añaden los Phylakes] · [GamesRadar](https://gamesradar.com/assassins-creed-origins-tips) [corregido: https://www.gamesradar.com/assassins-creed-origins-tips/ — esta página no habla del brasero; sí del silbido]
- **Origins: silbido.** Bayek puede silbar para atraer a un enemigo hacia su escondite y asesinarlo sin salir; también puede esconderse en hierba alta o ir por los tejados. [Enciclopedia] — [Wikipedia](https://en.wikipedia.com/wiki/Assassin%27s_Creed_Origins) [verificado: https://en.wikipedia.org/wiki/Assassin%27s_Creed_Origins]. Una pulsación corta silba; el guardia en alcance «no puede resistirse a venir a mirar». [Guía] — [GamesRadar](https://www.gamesradar.com/assassins-creed-origins-tips/) [verificado: https://www.gamesradar.com/assassins-creed-origins-tips/]
- **Origins: arqueros en tejados.** En una misión de Sais hay seis arqueros en los tejados de tres edificios, y el águila Senu los localiza. [Guía] — [PowerPyx](https://www.powerpyx.com/assassins-creed-origins-all-eyes-on-us-side-quest-walkthrough/) [verificado: https://www.powerpyx.com/assassins-creed-origins-all-eyes-on-us-side-quest-walkthrough/]

### Inferencias
- **Separar herramientas por destinatario.** La moneda de Mistborn hace ruido para los guardias. Si en el futuro se quiere atraer a los skaa (R29), conviene que sea otra acción y no la misma moneda, para que no se solapen.
- **Una distracción que funciona solo dentro del campo de visión del guardia** (Unity, según la wiki, que lo llama «curioso») es otra forma de limitarla. Pero choca con la moneda auditiva de Mistborn, que debe oírse. No adoptar; anotarlo como contraste.
- **El brasero de alarma que se puede sabotear** encaja con Mistborn: una campana o gong metálico que se puede empujar o atascar con Acero o Hierro antes de entrar. Da una tarea de preparación a los metales. En Origins la alarma trae refuerzos **más duros**, no solo más. Idea, sin fuente aplicada.
- **Vigías en tejados en zonas importantes** son el contrapeso más directo a «el guardia no trepa». No necesitan trepar: ya están arriba.

### Lagunas
- **Black Flag**: no encontré fuente sobre su sigilo (silbido, dardos de berserker, guardias en tejados).
- Sin fuente sobre qué hacen los guardias de Unity al encontrar un cadáver.
- No se confirmó con fuente primaria si Unity tuvo finalmente guardias en los tejados.
- Sin verificar por bloqueo: todo lo de Prima sobre Unity, incluidos **los 15 s de la bolsa de dinero**, y la guía de Heavy (ya no existe).

## Thief (1/2 y 2014): flechas de agua y gema de luz

### Conclusión
En Thief se crea oscuridad con flechas de agua o apagando interruptores. Según guías de Thief 2014 que no se pudieron verificar, **los guardias van a mirar y vuelven a encender la luz**; la guía que sí se pudo leer solo dice que los enemigos pueden reaccionar a esos cambios y que un sitio oscuro deja de serlo si alguien enciende la luz o pasa con una antorcha. La gema de luz traduce la iluminación del sitio donde estás a una señal de pantalla.

### Hallazgos con fuente
- **Flechas de agua.** Apagan antorchas y braseros. Los guardias cercanos sienten curiosidad, examinan la luz y la vuelven a encender. Esa ventana sirve para pasar, robarles o dejarlos inconscientes por la espalda. [Guía, Thief 2014] — [Prima: herramientas](https://primagames.com/eguides/thief-eguide/how-to-play/tools-of-the-trade) [sin verificar: la web rechaza peticiones automáticas]
- **Guardias que encienden luces.** Se paran de vez en cuando a encender antorchas y braseros. [Guía, Thief 2014] — [Prima: sigilo](https://primagames.com/eguides/thief-eguide/how-to-play/stealth) [sin verificar: la web rechaza peticiones automáticas]
- **El jefe vuelve a encender.** En Thief 2014, el Thief-Taker General vuelve a encender las antorchas cuando te ataca. [Guía] — [Prima](https://primagames.com/news/thief-2014-how-defeat-thief-taker-general-lethal-and-non-lethal-approach) [sin verificar: la web rechaza peticiones automáticas]
- **Otras flechas (Thief 2014).** Las flechas de asfixia también apagan llamas, y las de cuerda también, aunque son mucho más caras. [Guía] — [GameSkinny](https://www.gameskinny.com/tips/thief-2014-a-guide-to-arrows-and-other-resource-consumables/) [sin verificar: la web rechaza peticiones automáticas]
- **Antorchas de mano.** Si matas o dejas inconsciente a un guardia que lleva antorcha, se apaga al momento; pero no se puede apagar con flechas de agua. [Guía; el buscador no indicó cuál de las guías lo dice] — [GameSkinny](https://www.gameskinny.com/tips/thief-2014-a-guide-to-arrows-and-other-resource-consumables/) [sin verificar: la web rechaza peticiones automáticas]
- **Gema de luz.** Se aclara o se oscurece según la luz del sitio donde está Garrett e indica lo bien que pueden verle los NPC cercanos. En Deadly Shadows va integrada en la brújula; en los dos primeros juegos, la brújula es aparte. [Wiki] — [Thief Wiki: Light Gem](https://thief.fandom.com/wiki/Light_Gem) [sin verificar: la web rechaza peticiones automáticas]
- **Gema de luz en Thief 2014.** Va de negro (seguro) a amarillo (precaución) y rojo (peligro). [Guía] — [Prima: interfaz](https://primagames.com/eguides/thief-eguide/how-to-play/interface) [sin verificar: la web rechaza peticiones automáticas]
- **La sombra no basta.** En Thief 2014 la gema de luz dice si estás a oscuras, pero no todos los sitios son seguros: un lugar puede llenarse de luz de golpe «si alguien enciende las luces o pasa un enemigo con una antorcha». Puedes apagar antorchas con flechas de agua o con interruptores, pero «los enemigos pueden reaccionar a ese tipo de cambios». Aconseja empezar desde un punto alto (pasarelas, tejados) para planear la ruta. [Guía] — [GamePressure](https://www.gamepressure.com/thief/the-basics-of-operating-in-shadows/zb5daa) [corregido: https://www.gamepressure.com/thief/the-basics-of-operating-in-shadows/zb5daa — la guía no habla de mirar hacia dónde mira el guardia; sí de que la luz cambia y de que los enemigos reaccionan a las luces apagadas]
- **Por qué importan las flechas de agua.** PC Gamer las llama la mejor herramienta del ladrón y «una de las mecánicas más conocidas del sigilo». [Prensa, solo titular y entradilla] — [PC Gamer](https://pcgamer.com/why-thief-water-arrows) [verificado: https://www.pcgamer.com/why-thief-water-arrows/ — el cuerpo del artículo no se sirve en texto]

### Inferencias
- **La lámpara rota de Mistborn debería poder repararse o reencenderse**:
  - el guardia que la ve rota va a mirarla y la vuelve a encender, con un farol de mano o como sea;
  - eso crea una ventana de distracción;
  - y evita que una calle quede a oscuras para siempre tras una sola moneda.

  Una lámpara de aceite rota del todo podría quedarse apagada, y una apagada (sin romper) podría reencenderse: dos niveles, si se quiere un matiz. Es inferencia. Ojo: el apoyo de Thief (guardias que reencienden) está **sin verificar**; lo verificado es que los enemigos reaccionan a las luces apagadas (Thief 2014), que van a investigar una luz rota (Mark of the Ninja) y que encienden bengalas en la oscuridad (Chaos Theory).
- **El farol del cinto del guardia** (Pass 21, emisivo sin luz real) es la «antorcha de mano» de Thief. Si un día da luz real, el guardia inconsciente debería apagarlo. Avisar del coste en la HD 620: cada luz real dinámica cuesta.
- **La gema de luz** cumple la petición de R26 de tener fuente. Apoya mostrar el estado de luz del jugador con un indicador sencillo de tres colores, coherente con el `?` y `!` actuales. (La gema de tres colores de Thief 2014 está sin verificar; Mark of the Ninja, verificado, prefiere un estado binario.)

### Lagunas
- Sin tiempo de reencendido ni radio de curiosidad de los guardias en ningún Thief.
- Sin fuente de Looking Glass (Thief 1/2) sobre cómo se calcula la gema. Un hilo de foro especula, pero no es documentación.
- Sin verificar por bloqueo: **que los guardias de Thief vuelvan a encender las luces** (Prima), las flechas de Thief 2014 (GameSkinny) y la wiki de la gema de luz. Es el apoyo principal de la regla A5 y de la trampa T6.

## The Last of Us Part II: ladrillos y botellas, cadáveres y búsqueda

### Conclusión
En TLOU2 el ladrillo o la botella tiene dos usos: lanzado cerca distrae y lanzado a un enemigo lo aturde unos segundos, lo que permite rematarlo de un golpe. Los enemigos se pasan la información entre ellos y registran la zona con patrones de búsqueda; los Serafitas lo hacen con silbidos, uno de los cuales es la **alarma por encontrar a uno de los suyos muerto**. Cada enemigo tiene nombre, pulso y un estado emocional que cambia si matas a su amigo al lado.

### Hallazgos con fuente
- **Aturdir.** «Si lanzas uno de estos directamente a un enemigo, lo aturdes unos segundos y queda expuesto a una muerte de un golpe»; en un encuentro sigiloso, lanzar un ladrillo o una botella sirve para distraer a un grupo. (El texto es del modo No Return, con la misma mecánica.) [Guía] — [Twinfinite](https://twinfinite.net/guides/last-of-us-2-throw-items/) [sin verificar: la web rechaza peticiones automáticas] · [Kotaku](https://kotaku.com/tlou-last-of-us-2-no-return-roguelike-build-unlock-1851173824/9) [verificado: https://kotaku.com/tlou-last-of-us-2-no-return-roguelike-build-unlock-1851173824/9]. Que funcione con chasqueadores y acechadores [sin verificar: Kotaku no lo dice y Twinfinite rechaza peticiones automáticas].
- **Con el enemigo alerta.** Lanzarlo unos metros a su lado ya no lo distrae; hay que darle en la cara para aturdirlo. [Guía] — [Twinfinite](https://twinfinite.net/guides/last-of-us-2-survivor-difficulty-tips-tricks/2/) [sin verificar: la web rechaza peticiones automáticas]
- **Entrevista a Anthony Newman (codirector).**
  - Aunque mates en silencio con arco o pistola con silenciador, otro enemigo puede encontrar el cuerpo y examinar dónde le dio la flecha o la bala.
  - La IA tiene un nuevo estado intermedio de consciencia, entre saber dónde estás y no tener ni idea.

  [Entrevista] — [GameSpot](https://www.gamespot.com/articles/the-last-of-us-2s-upgraded-enemy-ai-will-make-for-/1100-6470119/) [sin verificar: la web rechaza peticiones automáticas]
- **Los codirectores en el E3 2018 (Kurt Margenau y Anthony Newman).** Newman: añadieron «la vegetación de sigilo y el sistema de sigilo analógico, donde el grosor de la vegetación y tu postura se combinan para influir en lo bien que te ven». Margenau: los enemigos «miran debajo de los coches», tienen distintos grados de consciencia según la vegetación y la postura, y la información se propaga: «no es que te vean y al instante lo sepan todos»; llegan enemigos nuevos, se preguntan entre ellos dónde estás, y sus patrones de búsqueda (cómo se apostan en una entrada y se reparten) están «rehechos desde cero». [Entrevista] — [GamesRadar](https://www.gamesradar.com/16-exclusive-things-we-learned-about-the-last-of-us-part-2-from-the-co-game-directors/) [verificado: https://www.gamesradar.com/16-exclusive-things-we-learned-about-the-last-of-us-part-2-from-the-co-game-directors/]
- **Nombres, pulso y emociones.** Neil Druckmann: la IA se rehízo con vista y oído; «cada persona tiene un nombre, cada persona tiene un pulso que se sigue y que afecta a sus sonidos: puede respirar más fuerte o gritar más. Tienen un estado emocional que puede cambiar si matas a su amigo a su lado». La hierba no te oculta del todo («sigilo analógico»), y eso crea una tensión distinta a la de un sistema de oculto o visible. [Entrevista] — [Game Informer](https://gameinformer.com/preview/2020/06/01/the-last-of-us-part-ii-interview-adding-depth-staying-grounded-and-weighing-the) [verificado: https://gameinformer.com/preview/2020/06/01/the-last-of-us-part-ii-interview-adding-depth-staying-grounded-and-weighing-the]. Fuente antes citada para los nombres: [GameSpot](https://www.gamespot.com/articles/how-the-last-of-us-part-2-will-make-you-feel-bad-a/1100-6470116/) [sin verificar: la web rechaza peticiones automáticas]
- **Búsqueda tras un cadáver.** Los enemigos humanos avisan a otros para registrar la zona cuando ven un cadáver, así que conviene alejarse rápido tras una muerte sigilosa. [Guía] — [Game8](https://game8.co/games/Last-of-Us-2/archives/290672) [sin verificar: la web no devuelve contenido a peticiones automáticas]. GamePressure dice que un ataque silencioso no alerta a nadie salvo que otro enemigo vea la muerte, y que si te detectan los enemigos «estarán más alerta y ocupados registrando la zona». [Guía] — [GamePressure](https://www.gamepressure.com/the-last-of-us-part-ii/combat-and-stealth/zecb27) [corregido: https://www.gamepressure.com/the-last-of-us-part-ii/combat-and-stealth/zecb27 — la guía no dice que busquen hacia el último ruido ni que usen los cuerpos para acercarse a ti]
- **Silbidos.** El equipo de diálogo de Naughty Dog cuenta que se inspiraron en silbidos de caza y, sobre todo, en el silbo gomero de La Gomera. «Cada silbido representa una llamada y respuesta de estrategia» dentro del sistema de diálogo: un control rutinario de patrulla, avisar de que ven al enemigo o «la alarma en eco al encontrar a uno de los suyos muerto», que se propaga «como encender antorchas de una cima a otra». Grabaron cuatro niveles de calidad de silbador para que no todos sonaran perfectos. [Entrevista] — [A Sound Effect](https://www.asoundeffect.com/the-last-of-us-part-ii-sound/) [corregido: https://www.asoundeffect.com/the-last-of-us-part-ii-sound/ — antes no había URL; ahora hay fuente primaria]. Margenau: con los silbidos se coordinan «sin revelar al jugador exactamente lo que hacen», así que solo recibes información parcial. [Entrevista] — [GamesRadar](https://www.gamesradar.com/naughty-dog-tells-us-about-the-last-of-us-part-2s-creepiest-new-enemies-and-they-arent-clickers/) [verificado: https://www.gamesradar.com/naughty-dog-tells-us-about-the-last-of-us-part-2s-creepiest-new-enemies-and-they-arent-clickers/]

### Inferencias
- **Moneda de Mistborn = ladrillo de TLOU2 en dos usos**:
  - choque cerca → ruido y distracción, solo si el guardia no está en combate;
  - impacto en un guardia → aturdimiento (ya existe) o muerte, según dónde dé (decisión del director).

  En combate, la moneda a la cabeza aturde y el remate cuerpo a cuerpo (Peltre) es la combinación natural.
- **Un cadáver con una moneda clavada es una pista con dirección.** Como en TLOU2 (dato de la entrevista de Newman, sin verificar), los guardias podrían mirar hacia donde vino la moneda y saber que hay un alomántico. Esto crea una diferencia jugable entre matar con moneda (pista) y empujar desde un tejado (¿accidente?).
- **La alarma por cadáver se propaga de guardia en guardia.** Los silbidos serafitas son el modelo: una llamada que se repite de un puesto a otro. En Mistborn podría ser un grito o un silbato que los guardias se pasan, cada uno con su alcance, en vez de que todos lo sepan a la vez. Encaja con la alarma real de 42 m.
- **Cada cadáver acerca la búsqueda.** Idea propia para Mistborn: cada cadáver encontrado puede estrechar la zona de búsqueda alrededor del jugador. (El dato de TLOU2 que la sostenía no se pudo verificar.)
- Mistborn ya toma de TLOU2 el modelo de estados (P-06, R25). Faltan el **aviso de cadáver** y la **inspección de la herida**.

### Lagunas
- Sin duración exacta del aturdimiento («unos segundos») ni radio de ruido del ladrillo o la botella.
- **Resuelto:** los silbidos ya tienen fuente (A Sound Effect, GamesRadar). No hay un diccionario oficial silbido por silbido.
- Sin verificar por bloqueo: la entrevista de GameSpot a Newman (inspeccionar la herida, estado intermedio), las guías de Twinfinite y la de Game8.

## Cómo lee el jugador la detección (comparativa)

### Conclusión
Los juegos que mejor funcionan ponen en pantalla **la causa**, no solo el resultado: Mark of the Ninja dibuja el alcance exacto del sonido (incluso antes de actuar), Chaos Theory muestra tu ruido frente al ambiente y Thief traduce la luz a una gema. También muestran **el estado del guardia**: el ritmo cardiaco y el estado de ánimo en Arkham, las tres alertas visibles de Mark of the Ninja y los pulsos, nombres y silbidos de TLOU2. Los medidores en tramos que no son lineales se critican, y Klei eligió un estado binario.

### Hallazgos con fuente
- **Mark of the Ninja.** Círculo de sonido [Wikipedia](https://en.wikipedia.org/wiki/Mark_of_the_Ninja) [verificado: https://en.wikipedia.org/wiki/Mark_of_the_Ninja]; que coincide exactamente con el radio del ruido [Game Informer](https://www.gameinformer.com/b/features/archive/2012/10/15/afterwords-mark-of-the-ninja.aspx) [verificado: https://www.gameinformer.com/b/features/archive/2012/10/15/afterwords-mark-of-the-ninja.aspx]; luz binaria [PC Gamer](https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/) [verificado: https://www.pcgamer.com/stealth-game-design-mark-of-the-ninja/]; tres niveles de alerta con su causa visible [Game Developer](https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules) [verificado: https://www.gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules].
- **Chaos Theory.** Medidor de ruido frente al ambiente [Wikipedia](https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory) [verificado: https://en.wikipedia.org/wiki/Tom_Clancy%27s_Splinter_Cell:_Chaos_Theory]; la «marca blanca» y el medidor de visibilidad en cuatro tramos, criticado por no ser lineal [Backloggd](https://www.backloggd.com/u/Uni/review/91469/) [sin verificar: la web rechaza peticiones automáticas].
- **Thief.** Gema de luz [Thief Wiki](https://thief.fandom.com/wiki/Light_Gem) [sin verificar: la web rechaza peticiones automáticas]; de negro a amarillo y rojo en 2014 [Prima](https://primagames.com/eguides/thief-eguide/how-to-play/interface) [sin verificar: la web rechaza peticiones automáticas]; la gema dice si estás a oscuras, pero la luz puede cambiar [GamePressure](https://www.gamepressure.com/thief/the-basics-of-operating-in-shadows/zb5daa) [verificado: https://www.gamepressure.com/thief/the-basics-of-operating-in-shadows/zb5daa].
- **Arkham.** Ritmo cardiaco y estado de ánimo de los enemigos [GamesRadar](https://gamesradar.com/batman-arkham-asylum-hands-on/2) [verificado: https://www.gamesradar.com/batman-arkham-asylum-hands-on/2/].
- **TLOU2.** Información que se propaga entre enemigos [GamesRadar](https://www.gamesradar.com/16-exclusive-things-we-learned-about-the-last-of-us-part-2-from-the-co-game-directors/) [verificado: https://www.gamesradar.com/16-exclusive-things-we-learned-about-the-last-of-us-part-2-from-the-co-game-directors/]; pulso que cambia sus sonidos [Game Informer](https://gameinformer.com/preview/2020/06/01/the-last-of-us-part-ii-interview-adding-depth-staying-grounded-and-weighing-the) [verificado: https://gameinformer.com/preview/2020/06/01/the-last-of-us-part-ii-interview-adding-depth-staying-grounded-and-weighing-the]; estado intermedio de consciencia [GameSpot](https://www.gamespot.com/articles/the-last-of-us-2s-upgraded-enemy-ai-will-make-for-/1100-6470119/) [sin verificar: la web rechaza peticiones automáticas].
- **Iluminación moderna.** Con la luz difusa moderna cuesta saber qué es seguro, según el director de Chaos Theory [PC Gamer](https://pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read) [verificado: https://www.pcgamer.com/games/sim/the-director-of-the-best-splinter-cell-game-reckons-that-modern-lighting-engines-are-making-stealth-games-so-much-harder-to-read/].
- **Klei sobre la luz.** «Mover una sola luz un par de casillas puede convertir un encuentro aburrido en interesante»; en las pruebas con jugadores cambiaban la posición de las luces para que se entendiera la mecánica [postmortem, PDF](https://media.gdcvault.com/GD_Mag_Archives/GDM_February_2013.pdf) [verificado: https://media.gdcvault.com/GD_Mag_Archives/GDM_February_2013.pdf].

### Inferencias
- Mistborn ya tiene el anillo de arcos, el `?` y el `!` (TLOU2). Faltan dos lecturas de la causa, las dos baratas en la HD 620:
  - **el anillo de ruido de la moneda**, del tamaño exacto del alcance real;
  - **un indicador de luz del jugador** sin tramos engañosos: binario como Mark of the Ninja, o de tres estados si cada estado es seguro de verdad.
- La luz realista de la noche con bruma puede volver ilegible qué zona está iluminada; Hocking lo dice de los motores modernos. Conviene que el radio de cada farola se lea con claridad, por ejemplo con un círculo de luz nítido en el suelo, y que coincida con la regla de 10 m que usa el código. La posición de cada farola es una decisión de diseño de nivel tan fina como dice Klei.

### Lagunas
- Sin datos de pruebas con jugadores sobre qué indicador funciona mejor; solo opiniones de diseño, el postmortem de Klei (pruebas dos veces por semana, sin cifras) y reseñas.

## Síntesis: reglas que conviene adoptar y trampas que evitar

### Conclusión
El Acero sirve al sigilo si la moneda tiene **dos usos claros** (ruido cerca, impacto en el cuerpo), **límites que salen del mundo** (te ven lanzarla, la recogen, la luz se vuelve a encender o se registra con bengala o farol) y **consecuencias legibles** (cadáver → alarma que se propaga → búsqueda que incluye mirar arriba). Además, la ventaja de estar arriba necesita contramedidas progresivas, como en Arkham.

### Hallazgos con fuente
Cada fila remite a hallazgos citados en las secciones anteriores. La columna «Referente» dice si su apoyo está verificado.

| # | Regla que conviene adoptar | Referente (fuente arriba) | Aplicación a Mistborn (Acero) |
|---|---|---|---|
| A1 | El ruido de un impacto se dibuja como anillo de su alcance exacto, incluso antes de actuar; si toca a un guardia, este va a mirar | Mark of the Ninja (verificado: Game Informer, Game Developer, Wikipedia) | Anillo en el suelo al chocar la moneda (8–20 m, valores actuales); previsualizarlo al apuntar |
| A2 | Si el guardia ve el lanzamiento, no es una distracción: sospecha de ti | Hitman 2 (guía, sin verificar); el caso contrario en Blood Money (verificado) | Lanzamiento visto → sospecha hacia el jugador, no hacia el impacto |
| A3 | El guardia que acude recoge el objeto y vuelve a su puesto | Hitman (Kotaku, verificado, un caso) | El guardia se guarda la moneda: limita repetir y gasta las 100 monedas |
| A4 | En combate, el objeto lanzado ya no distrae; solo aturde si da en la cabeza | TLOU2 (guía, sin verificar); MGSV: cargador a la cabeza en modo reflejo = KO (verificado) | Moneda a la cabeza en combate = aturdimiento 1,2–3 s y remate con Peltre |
| A5 | La luz apagada o rota atrae a un guardia; la oscuridad se registra o se vuelve a encender | Mark of the Ninja (guardia que investiga, verificado), Chaos Theory (notan luces disparadas y encienden bengalas, verificado), Thief (reencienden, sin verificar) | Lámpara rota = evento: un guardia va a mirarla y registra con su farol o la enciende; la oscuridad es una ventana, no algo permanente |
| A6 | Romper una luz a la vista de otro guardia provoca alerta | Chaos Theory (guía, sin verificar) | Si alguien ve romperse la lámpara, pasa a sospecha mirando hacia la trayectoria |
| A7 | El ruido ambiente tapa el ruido propio y se ve en el HUD | Chaos Theory (verificado) | Fundiciones y muelle reducen el alcance del tintineo y de los pasos; mostrar el umbral |
| A8 | Un cuerpo solo da la alarma cuando alguien lo ve; un inconsciente provoca búsqueda o puede ser reanimado | Chaos Theory (verificado), Hitman 3 (verificado), Arkham Knight (médicos, verificado) | Cadáver visto → alarma (decisión del director); aturdido visto → el compañero lo despierta y ambos registran la zona |
| A9 | La alarma por cadáver se propaga de enemigo en enemigo y la búsqueda se organiza | TLOU2 (silbidos y propagación, verificado); examinar la herida (entrevista a Newman, sin verificar) | Grito o silbato que pasa de guardia en guardia; una moneda clavada indica la dirección del tiro |
| A10 | Consecuencia a medio plazo por muertes y cadáveres que cambia el mundo | Dishonored (Caos: menos del 20 % de muertes = Caos bajo, post oficial verificado) | Contador por zona o noche (más patrullas, más faroles); dejarlo para la progresión |
| A11 | El enemigo adapta su equipo a tu estilo, y se ve | MGSV (cascos por tiros a la cabeza, tres niveles en el mapa, verificado), Chaos Theory (armadura según la alarma, verificado) | Muchas muertes por la cabeza → cascos (metal que se puede empujar); muchas lámparas rotas → faroles en mano; mucho posarse → vigías |
| A12 | Las secuelas responden a posarse con enemigos y trampas especiales, no prohibiéndolo | Arkham City (gafas térmicas, sin verificar) y Knight (minas en los puntos altos, escáneres, médicos; verificado) | Escalera: búsqueda que mira arriba → farol o ballesta en zonas importantes → «médico» que despierta a los aturdidos → trampas en farolas |
| A13 | Enemigos cada vez más nerviosos al ser cazados, y se ve | Arkham Asylum (verificado) | Guardias nerviosos tras encontrar cuerpos: patrullan en pareja, lo dicen en voz alta y quizá disparan a ciegas |
| A14 | Fallar sin un castigo duro, con una segunda oportunidad corta | MGSV (modo reflejo, verificado), Mark of the Ninja (puntos de control, verificado) | Breve ralentización al pasar a `!`, quizá ligada al Foco (Ctrl); hay que probar la duración |
| A15 | Separar la distracción para guardias de la que atrae a civiles | AC Unity (petardos frente a bolsa de dinero; los 15 s, sin verificar) | La moneda es para los guardias; los skaa (R29) se atraen con otra acción |
| A16 | Alarma física que se puede sabotear antes de entrar | AC Origins (brasero que trae Phylakes, verificado) | Gong o campana de metal que se atasca con Acero o Hierro |

| # | Trampa que conviene evitar | Referente (fuente arriba) | Riesgo en Mistborn |
|---|---|---|---|
| T1 | Una distracción tan barata y fiable que resuelve todo | Hitman (la moneda «muy rota» del speedrun de Blood Money, verificado) | Con 100 monedas y tintineo de 8–20 m, sin A2 ni A3 la moneda trivializa a los guardias |
| T2 | Guardias que nunca miran arriba: la altura es invulnerable | Dishonored (un usuario de foro, no consenso), Arkham antes de Knight | Hoy, a más de 2,5 m, el guardia solo mira; con posarse como verbo central, toda la ciudad se vuelve segura desde las farolas |
| T3 | Un medidor por tramos que da a entender seguridad cuando no la hay | Chaos Theory (reseña, sin verificar); Klei eligió lo binario (verificado) | Si el indicador de luz tiene tramos, el más oscuro debe ser seguro de verdad a cierta distancia |
| T4 | Un ruido que lleva al guardia hacia el tirador, no hacia el impacto | Chaos Theory (reseña de las ventanas, sin verificar) | La moneda debe atraer al punto del choque salvo que vean el lanzamiento |
| T5 | Contar muertes o cadáveres de forma opaca | Dishonored 1 (ratas que se comen inconscientes: cuenta como muerte, post oficial verificado; en D2, foros contradictorios) | Si una caída o un tercero mata a un aturdido, el jugador debe ver qué se contó |
| T6 | Oscuridad permanente tras un solo disparo | Thief (guardias que reencienden, sin verificar); Chaos Theory (bengalas, verificado) | Romper todas las farolas de una calle la deja segura para siempre |
| T7 | Contramedidas que dejan inútil una herramienta sin respuesta | Arkham City (gafas térmicas antes de tener la mejora, sin verificar); Knight (el inhibidor anula el modo detective hasta eliminar a quien lo lleva, verificado) | Una contramedida contra posarse debe poder contrarrestarse con Acero (empujar el farol, desarmar) |
| T8 | Una iluminación realista que no se puede leer | Director de Chaos Theory (verificado) | Bruma y luz nocturna sin radio de luz legible |

### Inferencias
- **Prioridad sugerida para `01_ACERO.md`** (por impacto en el sigilo y coste bajo): A1, A2, A5, A8, A12 primero. Después A3, A4, A6, A9 y A7. Más tarde, con la progresión, A10, A11, A13, A14, A15 y A16.
- **Coste en la HD 620** (estimado, sin medir):
  - A1 y el indicador de luz son elementos de interfaz o decals: coste mínimo;
  - A5 con reencendido no necesita luces dinámicas si las lámparas siguen siendo emisivas, igual que el farol del cinto;
  - A11 con faroles en mano que den luz real sí cuesta: limitar cuántas luces dinámicas hay a la vez.
- **Métricas candidatas** sacadas de los referentes:
  - porcentaje de cadáveres encontrados por noche (Dishonored, Hitman);
  - porcentaje de guardias muertos por noche (la regla del 20 % de Dishonored);
  - distracciones con moneda que funcionan frente a las vistas (Hitman 2);
  - tiempo medio posado antes de una contramedida (Arkham).

  El director elige.

### Lagunas
- Casi no hay **números** en las fuentes encontradas. Verificados:
  - la regla oficial de Dishonored 1: menos del 20 % de muertes por misión mantiene el Caos bajo;
  - el segundo para que se enciendan las gafas térmicas en Arkham City (guía de un usuario en Steam);
  - hasta cinco enemigos en el derribo múltiple por miedo de Arkham Knight (Wikipedia);
  - el tamaño de un encuentro en Mark of the Ninja: la pantalla más 0,5–0,75 pantallas (Anderson);
  - 15 m de alcance del golpe del brazo en MGSV y los 20 000 / 50 000 puntos de demonio;
  - dos cuerpos como máximo por armario en Hitman 3.

  Sin verificar: los 15 s de la bolsa de dinero en Unity (Prima), los +6 cada 5 cadáveres o alarmas y el umbral de 390 de Dishonored (wiki de fandom) y los cuatro niveles de alarma de Chaos Theory (wiki de fandom). Los radios de ruido, las duraciones de aturdimiento y los tiempos de búsqueda de los referentes no aparecieron. Los valores de Mistborn tendrán que salir de pruebas.
- **Fuentes primarias:** ya se leyeron el resumen de la charla de Nels Anderson, el postmortem de Game Developer Magazine (febrero de 2013), el post oficial de Dishonored (copia de PC Gamer), la entrevista a Harvey Smith y las de los codirectores de TLOU2 (GamesRadar, Game Informer). Siguen sin leer los vídeos de las dos charlas GDC de Mark of the Ninja y la entrevista de GameSpot a Newman (GameSpot rechaza peticiones automáticas).
- Sin fuentes para: distracciones de Dishonored, sigilo de Black Flag, gárgolas derribadas a tiros en Arkham y si los guardias de Mark of the Ninja o Chaos Theory vuelven a encender una luz rota. **Ya tienen fuente:** romper luces en Mark of the Ninja, trampas en los puntos altos (Arkham Knight) y cómo trata MGSV lo no letal.
