# Controles contextuales en teclado y ratón (y su paso a mando) para Acero, monedas y atraer enemigos

Nota de método (léase antes de usar estas notas). En esta sesión la herramienta de descarga de páginas
no pudo entrar en ningún sitio (fallaron gamepressure.com, learn.microsoft.com y strategywiki.org por
red). Todo lo de abajo sale de los **resúmenes del buscador** sobre las páginas citadas, no de leer la
página entera. Las citas entre comillas son las que devolvió el buscador; conviene comprobarlas antes de
copiarlas al informe final. Etiquetas de fuente: **(oficial)** = editor, portador o plataforma;
**(guía)** = web de guías de terceros; **(wiki)** = wiki comunitaria; **(foro)** = hilo o guía de
usuarios de Steam u otro foro; **(reseña)** = prensa.

Esquema actual de Mistborn (leído en `scripts/input_setup.gd`): WASD, Espacio salto y Espacio×2 moneda,
Shift correr, C agacharse, clic izq./Q Acero, clic der./E Hierro, botones laterales del ratón también
Acero/Hierro, clic central fijar, rueda cambia objetivo, X limpiar, V vista, Ctrl Foco, R Peltre, Tab
rueda de metales, F escuchar, G frasco. Encargo del director (`docs/INVESTIGACION/00_DECISIONES.md`):
Shift + clic izq. lanza moneda, Shift + clic der. atrae enemigo, «al estilo Assassin's Creed»; vale que
choque con correr si el esquema contextual está bien hecho; con Estaño, Ctrl mantenido = escuchar.

## 1. Assassin's Creed: cómo funciona el modificador de «perfil alto» en PC y qué opinan los jugadores

### Takeaway
En Assassin's Creed el «perfil alto» es **un modificador mantenido que cambia el sentido de las demás
teclas**: con él, moverse pasa a correr/escalar y los botones de manos pasan a sus versiones ruidosas
(empujar, asesinato abierto). En PC empezó en clic derecho (AC1, AC2) y luego pasó a Shift (Syndicate,
Black Flag); en mando siempre es el gatillo derecho. Que «correr» y «acción agresiva» compartan el
modificador **no es un choque en AC, es la idea**: ambos son «perfil alto». Las quejas en PC son por
tener que mantenerlo todo el rato sin opción de alternar, por compartir tecla con otro contexto y por la
postura de dedos con Shift + Espacio/E.

### Cited Findings
- **AC1 (PC):** el perfil alto va en **clic derecho** y habilita correr y el parkour; Espacio es la tecla
  de «piernas». — [GamePressure, controles AC1 (guía)](https://gamepressure.com/assassinscreedpc/controls/z31198);
  [StrategyWiki, Assassin's Creed/Controls (wiki)](https://strategywiki.org/wiki/Assassin's_Creed/Controls)
- **AC1:** activar el perfil alto (clic derecho) en un asesinato lo hace más vistoso pero «seguro que
  atrae a los guardias cercanos»: el modificador cambia a la vez el verbo y el ruido. — [GamePressure, controles AC1 (guía)](https://gamepressure.com/assassinscreedpc/controls/z31198)
- **AC2 (PC), queja:** un jugador dice que «hay que mantener el clic derecho TODO EL RATO si quieres
  correr» porque no hay opción de alternar; otros responden que existe un ajuste de alternar en el
  archivo de configuración y proponen pasar el perfil alto a Shift. — [Quarter To Three, hilo AC2 PC (foro)](https://forum.quartertothree.com/t/assassins-creed-2-the-pc-edition/57941?page=3)
- **AC2:** mantener la tecla de piernas mientras se va en perfil alto hace esprintar (el sprint es
  perfil alto + piernas, dos teclas mantenidas). — [Fandom, «Animus Control & Feedback» (wiki)](https://assassinscreed.fandom.com/wiki/Animus_Control_%26_Feedback_(Updated).txt)
- **AC III Remastered:** un jugador describe el sprint como **W + Shift + Espacio**; otro arregla un
  problema de sprint pasando el perfil alto al clic derecho. — [Steam, AC III R (foro)](https://steamcommunity.com/app/911400/discussions/1/3185738120264274551);
  [Steam, AC III R (foro)](https://steamcommunity.com/app/911400/discussions/1/2962769352277514592)
- **Black Flag (PC):** **Shift** = correr libre a pie y = cañón giratorio en el barco (la misma tecla
  cambia de verbo según el contexto a pie/barco). — [Prima Games, controles PC AC4 (guía)](https://primagames.com/tips/assassins-creed-4-black-flag-pc-keyboard-controls);
  [Magic Game World, AC4 (guía)](https://www.magicgameworld.com/assassins-creed-iv-black-flag-all-controls-list-for-pc/)
- **Black Flag, queja:** el ajuste `HighProfileToggle=1` funcionaba en juegos anteriores pero en Black
  Flag «parece muy poco fiable»; el usuario lo resuelve con un script de AutoHotKey y avisa de que el
  cañón giratorio usa la misma tecla que el perfil alto, así que el script interfiere. — [Steam, AC IV (foro)](https://steamcommunity.com/app/242050/discussions/0/666827315642338195)
- **Black Flag Resynced (2026):** Sprint en Shift con modo **alternar**; cañón giratorio en Shift con
  modo mantener. — [Shacknews, Resynced (prensa/guía)](https://www.shacknews.com/article/149927/assassins-creed-black-flag-resynced-controls);
  [Wiki Resynced (wiki)](https://assassinscreedblackflagresynced.wiki/game-info/controls/)
- **Syndicate (PC):** Shift = correr libre; **Shift + Espacio** = parkour arriba; **Shift + E** =
  parkour abajo; soltar Shift con Espacio mantenido sigue escalando. — [Steam, AC Syndicate (foro)](https://steamcommunity.com/app/368500/discussions/0/451848855018556738/)
- **Syndicate (PC), otras teclas por defecto:** correr Shift izq., interactuar E, sigilo C, lanzacuerdas
  R. — [Magic Game World, AC Syndicate (guía)](https://www.magicgameworld.com/assassins-creed-syndicate-pc-keyboard-controls/)
- **Unity (mando):** perfil alto en **R2/RT**. — [GamerGuides, movimiento en AC Unity (guía)](https://gamerguides.com/assassins-creed-unity/guide/gameplay/game-features/movement-navigation)
- **Unity (mando):** RT + A sube y RT + B baja (dos modificadores de dirección sobre el perfil alto). — [Inquisitr (prensa)](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/)
- **Unity (diseño):** el diseñador jefe Alexandre Pedneault explica que con «parkour arriba» Arno salta a
  la viga más alta de dos, y la más baja **solo se elige si se mantiene «parkour abajo»**: el jugador
  declara la intención en vez de que el juego adivine. Descender suavemente manteniendo «abajo» fue el
  cambio principal. — [GameSpot (prensa)](https://www.gamespot.com/articles/assassins-creed-unity-completely-rebuilds-the-seri/1100-6421616/)
- **Unity (PC):** parkour abajo = **E** en teclado (Círculo en mando) y parkour arriba = Espacio. — [Steam, guía «Parkour Down» (foro)](https://steamcommunity.com/sharedfiles/filedetails/?id=3680902912)
- **Unity (PC), queja de ergonomía:** una guía avanzada recomienda **pasar interactuar y parkour abajo a
  Alt y el perfil alto al clic derecho** para mejorar el movimiento. Es una sola guía, no consenso. — [Steam, guía avanzada AC Unity (foro)](https://steamcommunity.com/sharedfiles/filedetails/?id=3449327026)
- **Unity:** controles de teclado remapeables. — [PC Gamer, reseña AC Unity (reseña)](https://www.pcgamer.com/uk/assassins-creed-unity-review)
- **Shadows (2025):** Ubisoft fusiona esquivar con «parkour abajo». — [Notebookcheck (prensa)](https://www.notebookcheck.net/Ubisoft-teases-Assassin-s-Creed-Shadows-parkour-with-ninja-like-traversal-and-a-grappling-hook.943354.0.html)
- **Odyssey (PC):** **Shift + clic izq. = ataque fuerte**; Shift + F = ataque de sobrecarga; habilidades
  en 1-4; Ctrl = andar. — [Shacknews, Odyssey PC (prensa/guía)](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey);
  [Magic Game World, Odyssey (guía)](https://www.magicgameworld.com/assassins-creed-odyssey-pc-keyboard-controls/)
- **Odyssey:** hay **dos juegos de atajos** (cuerpo a cuerpo y a distancia al apuntar con el arco), 4 + 4
  = 8 habilidades en las **mismas teclas 1-4**; el juego elige el juego según si se apunta. Algunas
  habilidades se usan manteniendo la tecla. — [NamuWiki, habilidades de Odyssey (wiki)](https://en.namu.wiki/w/%EC%96%B4%EC%8C%94%EC%8B%A0%20%ED%81%AC%EB%A6%AC%EB%93%9C:%20%EC%98%A4%EB%94%94%EC%84%B8%EC%9D%B4/%EB%8A%A5%EB%A0%A5)
- **Odyssey (mando):** L2 = apuntar el arco / rueda de habilidades a distancia; R1 = disparar. — [Gamepur, controles Odyssey (guía)](https://www.gamepur.com/guides/controls-layout-assassins-creed-odyssey)
- **Conflicto de fuentes (Odyssey):** una guía pone Shift = «subir/escalar» y otra no da tecla de sprint;
  esquivar/parar aparece en X o en E según la guía. — [Shacknews](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey) frente a [Magic Game World](https://www.magicgameworld.com/assassins-creed-odyssey-pc-keyboard-controls/)

### Inferences
- El «estilo Assassin's Creed» que pide el director es el **modificador de intención**: una tecla
  mantenida que no es un verbo propio sino que dice «ahora actúo en perfil alto (rápido, ruidoso,
  agresivo)». Correr es solo lo que hace ese modificador sobre WASD. Aplicado a Mistborn: **Shift = perfil
  alto**; Shift + WASD corre, Shift + clic izq. lanza moneda (letal, ruidosa), Shift + clic der. atrae a
  un enemigo. Sin Shift, los clics son el Acero/Hierro «de perfil bajo» sobre anclas (moverse, sigilo).
  Así el choque con correr desaparece por diseño: correr y lanzar monedas son el mismo «perfil».
- El precedente exacto de Shift + clic en PC es Odyssey (Shift + clic izq. = ataque fuerte). En Odyssey
  y AC el modificador se lee como «versión fuerte del mismo botón», no como «otro sistema».
- El patrón de Unity (mantener «abajo» para elegir el objetivo bajo) es una regla de prioridad explícita:
  la tecla de intención decide entre dos candidatos. Sirve para Mistborn: con Shift el clic izq. solo
  apunta a enemigos y lámparas; sin Shift, solo a anclas. Eso reduce los objetivos no deseados (métrica
  fija < 1/min).
- El riesgo documentado es mantener el modificador mucho rato (AC2) y que la misma tecla signifique dos
  cosas en contextos que se mezclan (Black Flag: perfil alto y cañón giratorio). Si Shift = correr se
  ofrece en modo alternar, Shift + clic deja de ser un acorde fácil: hay que decidir si «correr» alternado
  sigue contando como perfil alto (sí, en ese caso Shift tocado una vez cambia el modo de los clics).

### Gaps
- No encontré la lista oficial de teclas por defecto de **Unity** en PC ni una fuente que confirme si el
  perfil alto es Shift o clic derecho por defecto; la guía de Steam sugiere que no es clic derecho. La
  página de GamePressure de Unity no cargó.
- No encontré una lista fiable de **Origins** en PC.
- No encontré entrevistas de Ubisoft sobre por qué movieron el perfil alto de clic derecho a Shift, ni
  hilos con consenso amplio sobre la comodidad de Shift + Espacio/E (solo opiniones sueltas).

## 2. Cómo resuelven muchos verbos con pocas entradas los demás referentes (teclado y mando)

### Takeaway
Hay cinco recetas y cada juego mezcla varias: (a) **mantener para apuntar y clic para ejecutar** (Hitman,
The Last of Us, Arkham), (b) **modificador mantenido + tecla** (AC, Odyssey, Jedi: Survivor con su Foco en
Ctrl, Arkham en mando con LT + botón), (c) **una tecla contextual con prioridades** (TLOU, Mark of the
Ninja, Shadow of War con Espacio), (d) **teclas directas 1-0** con rueda de respaldo en clic central
mantenido (Dishonored 2, Arkham Knight, Spider-Man), (e) **acordes de dos botones** en mando que en PC
suelen recibir su propia tecla (Jedi: Survivor, Spider-Man, Sekiro). Las quejas en PC se concentran en
(c) cuando una tecla hace demasiado y en (e) cuando el acorde se lleva tal cual al teclado.

### Cited Findings

#### Tabla 1. Teclas por defecto relevantes, PC y mando

| Juego | Verbo | PC por defecto | Mando | Fuente |
|---|---|---|---|---|
| Hitman (2016-3) | Apuntar / lanzar objeto | Mantener clic der. (sale el arco de tiro) + clic izq. lanza; con arma blanca el arco se fija a la cabeza | — (no encontrado) | [Manual Feral (oficial)](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/) |
| Hitman | Instinto | Ctrl | — | [Manual Feral (oficial)](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/); [Supercheats (guía)](https://www.supercheats.com/hitman/walkthrough/controls-pc) |
| Hitman | Interactuar / recoger / usar objeto / acción ágil | E / F / G (mantener) / X | — | [Keyboardista (guía)](https://www.keyboardista.com/en/shortcuts/hitman-3-game/) |
| Hitman: Blood Money | Lanzar | Mantener G para preparar, soltar para lanzar | — | [Manual PC Blood Money (oficial)](https://support.na.square-enix.com/document/manual/996/Hitman_Blood_Money_PC.pdf) |
| The Last of Us Part I | Apuntar | Clic der. | — | [Destructoid (prensa)](https://www.destructoid.com/the-last-of-us-part-1-all-controls-list-for-pc/); [Magic Game World (guía)](https://www.magicgameworld.com/the-last-of-us-part-i-pc-keyboard-controls-and-key-bindings/) |
| The Last of Us Part I | Recargar / lanzamiento rápido / usar (una tecla contextual) | Clic izq. (o R) | — | [Magic Game World (guía)](https://www.magicgameworld.com/the-last-of-us-part-i-pc-keyboard-controls-and-key-bindings/) |
| The Last of Us Part I | Modo escucha | Q (comparte con cambiar arma); opción mantener/alternar en el menú | — | [Steam, TLOU I (foro)](https://steamcommunity.com/app/1888930/discussions/0/3827537848342654760/) |
| Star Wars Jedi: Survivor | Empujar / Atraer (Fuerza) | 2 / 3 | Empujar RT/R2, Atraer LT/L2 (según guías; la página de EA dice «Pull: LT o 3») | [PCGamesN (prensa)](https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers); [GameSkinny (guía)](https://www.gameskinny.com/tips/star-wars-jedi-survivor-controls-guide/); [EA ABLE (oficial)](https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller) |
| Jedi: Survivor | Elevar / Estampar (poderes con Foco) | **Mantener Ctrl izq. (Foco)** + F o Espacio | — | [Prima Games (guía)](https://primagames.com/gaming/star-wars-jedi-survivor-how-to-use-force-powers) |
| Jedi: Survivor | Empujar y atraer a la vez (aturdir) | Tecla 1 (no se puede desasignar, según un usuario) | — | [Steam, Jedi: Survivor (foro)](https://steamcommunity.com/app/1774580/discussions/0/755052476150885916/) |
| Control | Lanzar (telequinesis) / Escudo / Esquivar | E / Q (mantener) / Ctrl | Apuntar LT, disparar RT; Lanzar y Escudo no confirmados | [DefKey (guía)](https://defkey.com/control-game-pc-shortcuts); [ShortcutPosters (guía)](https://shortcutposters.com/games/control/); [GameAccess / SpecialEffect (accesibilidad)](https://gameaccess.info/control-controls-walkthrough-video/) |
| Spider-Man Remastered | Balancearse | **Mantener Shift izq.** | Mantener R2 (en suelo R2 = correr) | [Magic Game World (guía)](https://www.magicgameworld.com/marvels-spider-man-remastered-pc-controls/); [StrategyWiki (wiki)](https://strategywiki.org/wiki/Marvel's_Spider-Man/Controls) |
| Spider-Man Remastered | Usar artilugio / rueda | E / mantener clic central; rueda del ratón cambia (sentido según guía) | R1 / mantener L1 + stick der. | [GamenGuides (guía)](https://www.gamenguides.com/marvels-spider-man-remastered-controls-and-shortcuts-guide); [Magic Game World PS4 (guía)](https://www.magicgameworld.com/marvels-spider-man-ps4-controls/) |
| Spider-Man | Acorde: tirar y lanzar objeto del entorno / impulso a punto | — | **L1 + R1** / **L2 + R2** | [StrategyWiki (wiki)](https://strategywiki.org/wiki/Marvel's_Spider-Man/Controls); [Newsweek (prensa)](https://www.newsweek.com/entertainment/video-games/spiderman-ps4-beginners-guide-tips-tricks-1110064) |
| Batman: Arkham Knight | Rueda de artilugios / selección directa | Mantener clic central / teclas numéricas | Mantener cruceta abajo | [SegmentNext (guía)](https://segmentnext.com/batman-arkham-knight/items/gadgets) |
| Arkham Knight | Disparo rápido de artilugio | **Doble toque de la tecla numérica** (1 = batarang, 4 = carga eléctrica); clic der. si hay aviso | **Mantener LT + botón** (Y gancho, X gel, B abrojos); toque de LT = batarang | [SegmentNext (guía)](https://segmentnext.com/batman-arkham-knight/items/gadgets); [Arkham City Wiki, lista de comandos (wiki)](https://arkhamcity.fandom.com/wiki/Command_list); [GottaBeMobile (guía)](https://www.gottabemobile.com/every-batman-arkham-knight-gadget-how-to-use-it/) |
| Arkham Knight | Derribos especiales en combo | Alt + 1/2/3 (según un usuario) | — | [Steam, Arkham Knight (foro)](https://steamcommunity.com/app/208650/discussions/0/523890046878327616) |
| Dishonored 2 | Poder equipado (mano izq.) | Clic der. | — | [Dishonored Wiki (wiki)](https://dishonored-archive.fandom.com/wiki/Controls); [Magic Game World (guía)](https://www.magicgameworld.com/dishonored-2-pc-keyboard-controls-guide/) |
| Dishonored 2 | Rueda de acceso rápido / atajos | Mantener clic central (o Bloq Mayús); se asigna 1-0 desde la rueda; rueda del ratón cicla | — | [Dishonored Wiki (wiki)](https://dishonored-archive.fandom.com/wiki/Controls); [Manual de Steam de Dishonored (oficial)](https://store.steampowered.com/manual/205100) |
| Mark of the Ninja | Matar / distraer / herramientas / foco | Ratón / ratón / 1-4 y rueda / Ctrl izq. | — | [GameFAQs (foro)](https://gamefaqs.gamespot.com/boards/686689-mark-of-the-ninja/66513628); [Steam, MotN (foro)](https://steamcommunity.com/app/214560/discussions/0/846938350987050458) |
| Mark of the Ninja | Clic der. contextual (gancho, esconderse, disparar, interactuar, cargar cuerpos) | Clic der.; botones del ratón no remapeables (según usuario) | — | [Steam, MotN (foro)](https://steamcommunity.com/app/214560/discussions/0/864961175327977963/) |
| Sekiro | Herramienta prostética / cambiarla | Ctrl / Z | — | [Magic Game World (guía)](https://www.magicgameworld.com/sekiro-shadows-die-twice-pc-keyboard-controls/); [GosuNoob (guía)](https://www.gosunoob.com/sekiro-shadows-die-twice/controls-list-playstation-4-xbox-one-pc/) |
| Sekiro | Arte de combate | — (no encontrado en teclado) | **L1 + R1** | [EzzyGameStats (guía)](https://ezzygamestats.com/games/digital-games/2019-games/sekiro-shadows-die-twice/guides/sekiro-controls-guide.html) |
| Ghost of Tsushima | Desafío / elegir arma rápida / usarla | X / R / F (las guías chocan en esquivar Alt o Ctrl y apuntar Ctrl o Alt) | — | [DefKey (guía)](https://defkey.com/ghost-of-tsushima-pc-shortcuts); [Yandere Games (guía)](https://yandere.games/ghost-of-tsushima-pc-controls/) |
| Shadow of War | Mundo espectral / poderes | V / E, R, T, C, F | — | [WB Games, guía de inicio (oficial)](https://wbgamessupport.wbgames.com/hc/en-us/articles/360002000607-Middle-Earth-Shadow-of-War-Starter-Guide); [Magic Game World (guía)](https://www.magicgameworld.com/middle-earth-shadow-of-war-pc-controls/) |
| Shadow of War | Esquivar, correr y escalar en una tecla / agarrar | Espacio / Ctrl izq. | — | [Magic Game World (guía)](https://www.magicgameworld.com/middle-earth-shadow-of-war-pc-controls/) |
| AC Syndicate | Perfil alto / arriba / abajo | Shift / Shift + Espacio / Shift + E | RT / RT + A / RT + B (Unity) | [Steam, Syndicate (foro)](https://steamcommunity.com/app/368500/discussions/0/451848855018556738/); [Inquisitr (prensa)](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/) |
| AC Odyssey | Ataque fuerte / habilidades | Shift + clic izq. / 1-4 (dos juegos: normal y apuntando) | R2 / mantener R1 + botón; L2 rueda a distancia | [Shacknews (prensa/guía)](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey); [Gamepur (guía)](https://www.gamepur.com/guides/controls-layout-assassins-creed-odyssey) |

(Las casillas «—» son datos que no encontré; ver Gaps. El mando de Odyssey «mantener R1 + botón» no
salió confirmado en las búsquedas: Gamepur da L2 y R1 como arco; tómese como pendiente.)

#### Hallazgos sobre conflictos y quejas
- **Mark of the Ninja (PC):** una reseña titula «gran sigilo lastrado por los controles» y dice que con
  teclado hay «muchos errores irritantes», como lanzar al ninja contra los guardias sin querer cuando se
  quería saltar o mirar por un conducto. Es el caso típico de una tecla contextual sobrecargada. — [GameFront (reseña)](https://www.gamefront.com/news/mark-of-the-ninja-pc-review-great-stealth-hampered-by-controls)
- **Arkham Knight (PC):** un usuario se queja de que Batman hace el disparo rápido normal en vez del
  artilugio de combo (dos verbos en la misma tecla según el momento). — [Steam, Arkham Knight (foro)](https://steamcommunity.com/app/208650/discussions/0/523890046878327616)
- **Arkham Origins (PC):** el apaño de la comunidad para el disparo rápido con teclado fue **mantener clic
  der. y tocar 1 a =**, es decir, copiar en teclado el «mantener apuntar + botón» del mando. — [Steam, Arkham Origins (foro)](https://steamcommunity.com/app/209000/discussions/0/792924952445431006)
- **Arkham Knight, mando:** en planeo, el disparo rápido pide LT + botón y además mantener el stick izq.;
  varios usuarios dicen que no les salía. — [Steam, Arkham Knight (foro)](https://steamcommunity.com/app/208650/discussions/0/3186865169877948599/)
- **Sekiro (PC):** un usuario dice que es «básicamente imposible» hacer el ataque especial de forma fiable
  con teclado y ratón y que no se puede reasignar; otro dice que el gancho al jinete falla; otros dicen
  que va «de maravilla» con teclado. No hay consenso. Un jugador dice que lo que más le ayudó fue poner
  esquivar/correr en un botón lateral del ratón. — [Steam, Sekiro (foro)](https://steamcommunity.com/app/814380/discussions/0/4747300038103915230/);
  [Steam, Sekiro (foro)](https://steamcommunity.com/app/814380/discussions/0/3592212630599012823)
- **Shadow of War (PC):** existe un hilo titulado «¿Los controles de teclado son una broma?»; un usuario
  dice que Bloq Mayús y V vienen asignados a la vez a la visión espectral. — [Steam, Shadow of War (foro)](https://steamcommunity.com/app/356190/discussions/0/3148556875508123001/)
- **Jedi: Survivor (PC):** la tecla 1 (empujar + atraer a la vez) no se puede desasignar, según un
  usuario; el mismo usuario dice que en su equipo 2 atrae y 3 empuja, al revés que las guías. — [Steam, Jedi: Survivor (foro)](https://steamcommunity.com/app/1774580/discussions/0/755052476150885916/)
- **Dishonored 2 (PC):** a un usuario la rueda dejó de abrirse con clic central y lo arregló pasándola a
  Q; todo es remapeable. — [Steam, Dishonored 2 (foro)](https://steamcommunity.com/app/403640/discussions/0/1726450077663947757/)
- **The Last of Us Part I (PC):** jugadores a los que Q (escucha) «no respondía» lo resolvieron cambiando
  mantener/alternar en el menú de controles. — [Steam, TLOU I (foro)](https://steamcommunity.com/app/1888930/discussions/0/3827537848342654760/)
- **Spider-Man Remastered (PC):** todas las teclas son remapeables salvo Esc; una reseña de PC comenta que
  por defecto hay que mantener Shift para seguir balanceándose. — [GamenGuides (guía)](https://www.gamenguides.com/marvels-spider-man-remastered-controls-and-shortcuts-guide);
  [Ungeek, teclado frente a mando (reseña)](https://www.ungeek.ph/2022/08/marvels-spider-man-remastered-on-pc-keyboard-and-mouse-vs-controller/)
  (el buscador no dejó claro si la frase es de Ungeek o de [Can I Play That (reseña de accesibilidad)](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/)).

### Inferences
- **Hitman y TLOU** usan «mantener clic der. para apuntar y clic izq. para lanzar». En Mistborn el clic
  der. ya es Hierro, así que esa receta no cabe sin quitarle el clic der. al Hierro; por eso el
  modificador Shift (receta AC/Odyssey) es la vía que respeta el esquema actual.
- **Jedi: Survivor** es el precedente más cercano a Mistborn: empujar y atraer como dos verbos hermanos
  en teclas propias, y un **Foco en Ctrl mantenido** que convierte otras teclas en poderes extra. Encaja
  con «Ctrl = Foco con Acero/Hierro, Ctrl = escuchar con Estaño»: el modificador Ctrl cambia de efecto
  según el metal elegido, igual que las teclas 1-4 de Odyssey cambian de juego según se apunte o no.
- **Q + E a la vez:** hay precedentes de «empujar y atraer juntos» como verbo propio (Jedi: Survivor,
  aturdir; Spider-Man L1 + R1, tirar y lanzar). En PC, Jedi: Survivor le da una **tecla propia** en vez de
  pedir las dos a la vez. Si Mistborn conserva Q + E, debería tener también una tecla sola y un acorde en
  mando (LB + RB o LT + RT), y no pedir el acorde en teclado.
- **Arkham** resuelve el paso a mando así: en mando es «mantener LT + botón»; en teclado es «tecla directa
  o doble toque». Para Mistborn, Shift + clic en teclado puede ser «mantener un botón + gatillo» en mando
  (por ejemplo, mantener LB = perfil alto y RT/LT = moneda/atraer enemigo), con RT/LT solos = Acero/Hierro.
- Las quejas más repetidas (Mark of the Ninja, Arkham Knight) son de **una tecla que hace dos cosas y el
  juego elige la equivocada**. El modificador explícito (el jugador dice qué quiere) evita eso mejor que
  una prioridad oculta.

### Gaps
- No encontré las teclas de mando de Lanzar y Escudo en **Control**, ni la tecla de lanzar en Hitman 3
  en mando, ni teclas de mando fiables de Mark of the Ninja, Ghost of Tsushima y Shadow of War.
- No encontré las teclas de **Shadow of Mordor** (solo Shadow of War) ni de **Dishonored 2** para
  inclinarse, Guiño y lanzar objetos.
- El mapeo de mando de Jedi: Survivor (RT empujar, LT atraer) sale de guías y de una página de EA cuyo
  resumen solo dice «Pull: LT o 3»; no lo pude contrastar con un manual.
- No encontré la tecla de **lanzar** en Mark of the Ninja.
- Ninguna fuente de esta tabla es PCGamingWiki: el buscador no devolvió entradas útiles de PCGamingWiki
  para estos juegos (solo una de Syndicate sin datos de teclas).

## 3. Qué patrones se alaban o critican en teclado, y qué dicen las guías de accesibilidad

### Takeaway
Las guías de accesibilidad (Xbox XAG 107, Game Accessibility Guidelines, Accessible Games Initiative)
coinciden en tres cosas: **no exigir pulsaciones simultáneas** (o dar una alternativa), **no exigir
mantener mucho rato** (ofrecer alternar) y **remapeo completo por acción**. Las quejas de jugadores
apuntan a lo mismo: modificadores mantenidos sin opción de alternar, teclas con dos verbos que fallan, y
dedo meñique en Shift/Ctrl mientras se hacen otras cosas. La evidencia ergonómica «dura» sobre el meñique
es pobre (blogs de fabricantes); la práctica de pasar correr a un botón lateral sí es muy repetida.

### Cited Findings
- **XAG 107 (Xbox):** «Evitar exigir pulsaciones simultáneas. Donde sea inevitable, dar una alternativa
  menos exigente o permitir saltarse ese contenido.» — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107)
- **XAG 107:** «Evitar exigir mantener teclas/botones durante periodos largos»; revisar los puntos donde
  hay que mantener 2-3 s o más; ejemplo de puerta que pide mantener RT 3 s. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107)
- **XAG 107:** los controles que se mantienen mucho, como **correr o disparar**, son candidatos a poder
  activarse de forma permanente (alternar / auto-sprint, auto-fire). La sección de alternar y mantener
  automático se añadió en la versión 3.1 (octubre de 2022). — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107);
  [Historial de versiones XAG (oficial)](https://learn.microsoft.com/ar-sa/xbox/accessibility/xag-version-history);
  [devdocs Xbox, XAG 107 (oficial)](https://devdocs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-107-input.md)
- **XAG 107:** permitir **remapear acciones**, no solo intercambiar botones, y dar remapeo completo dentro
  del juego aunque la plataforma ya tenga el suyo; los gestos de varios dedos a la vez figuran entre lo que
  conviene poder remapear. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107);
  [devdocs Xbox, XAG 107 (oficial)](https://devdocs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-107-input.md)
- **Game Accessibility Guidelines:** «Evitar / dar alternativas a mantener botones pulsados»; «un botón de
  alternar hace la vida mucho más fácil». — [GAG, mantener botones](https://gameaccessibilityguidelines.com/avoid-provide-alternatives-to-requiring-buttons-to-be-held-down/)
- **Game Accessibility Guidelines:** las acciones simultáneas no deben ser obligatorias, solo un método
  alternativo o complementario; combinar dos acciones difíciles «multiplica el problema». — [GAG, acciones simultáneas](https://gameaccessibilityguidelines.com/ensure-that-multiple-simultaneous-actions-eg-click-drag-or-swipe-are-not-required-and-included-only-as-a-supplementary-alternative-input-method/)
- **Game Accessibility Guidelines:** pausa de 0,5 s entre entradas como opción (contra pulsaciones
  accidentales repetidas). — [GAG, cool-down entre entradas](https://gameaccessibilityguidelines.com/include-a-cool-down-period-post-acceptance-delay-of-0-5-seconds-between-inputs/embed)
- **Accessible Games Initiative (2025):** como alternativa a una entrada mantenida valen alternar, una
  pulsación sola o una doble pulsación, o quitar la necesidad de mantener. — [AGI, criterios (oficial del consorcio)](https://accessiblegames.com/wp-content/uploads/2025/07/Accessible-Games-Initiative-Tags-and-Criteria_July-2025.pdf)
- **Unity (blog):** ofrecer alternar en vez de mantener y remapear acciones («saltar», «recoger»), no solo
  intercambiar dos botones. — [Unity, accesibilidad básica (oficial del motor)](https://unity.com/blog/video-game-accessibility-basics)
- **Ejemplos de alternar en referentes:** Black Flag Resynced trae correr en modo alternar; TLOU Part I
  deja elegir mantener o alternar el modo escucha; AC2/AC IV tenían `HighProfileToggle` solo en el
  archivo de configuración y fallaba en AC IV. — [Shacknews (prensa/guía)](https://www.shacknews.com/article/149927/assassins-creed-black-flag-resynced-controls);
  [Steam, TLOU I (foro)](https://steamcommunity.com/app/1888930/discussions/0/3827537848342654760/);
  [Steam, AC IV (foro)](https://steamcommunity.com/app/242050/discussions/0/666827315642338195);
  [Quarter To Three (foro)](https://forum.quartertothree.com/t/assassins-creed-2-the-pc-edition/57941?page=3)
- **Meñique en Shift/Ctrl:** blogs de fabricantes y guías recomiendan pasar agacharse (Ctrl) a Bloq Mayús
  o a un botón lateral, y correr (Shift) a un botón del pulgar; sus cifras de «tensión» no tienen fuente.
  No encontré estudios revisados por pares. — [Attack Shark (blog de fabricante)](https://attackshark.com/blogs/knowledges/software-mapping-health-comfort-gaming?shpxid=a7c271e8-4e19-4de6-b942-61a379b50202);
  [Attack Shark, modificadores (blog de fabricante)](https://attackshark.com/blogs/knowledges/ergonomic-multi-modifier-key-layout-macro-strategies?shpxid=599827b8-e7ea-4c78-86b9-4dadadc45253);
  [BitTopup, Genshin (guía)](https://news.bittopup.com/news/genshin-impact-pc-controls-best-keybind-setup-guide-2025)
- **Contrapunto:** un hilo dice que los botones laterales son más lentos que las teclas y pueden mover el
  puntero al pulsarlos (anecdótico). — [Steam, Black Myth: Wukong (foro)](https://steamcommunity.com/app/2358720/discussions/0/4852155975767401877)
- **Sekiro:** el cambio que más ayudó a un jugador fue esquivar/correr en un botón lateral del ratón. — [Steam, Sekiro (foro)](https://steamcommunity.com/app/814380/discussions/0/3592212630599012823)

### Inferences

#### Lista 2. Reglas y patrones, con pros y contras (para Mistborn)
1. **Modificador de intención mantenido (AC, Odyssey, Jedi: Survivor).** Shift = perfil alto; cambia el
   sentido de los clics.
   - Pros: dos verbos más sin teclas nuevas; el jugador declara la intención (menos objetivos no
     deseados); se pasa a mando como «mantener botón + gatillo» (Arkham, Unity).
   - Contras: mantener mucho rato cansa (XAG 107); choca con correr si correr se alterna; el meñique queda
     ocupado mientras la otra mano apunta.
   - Regla: el modificador solo cambia los **clics del ratón**; Q/E y los botones laterales siguen siendo
     Acero/Hierro puros, para poder empujar un ancla mientras se corre (Shift + W + botón lateral). Esto
     resuelve el choque «quiero correr y saltar con Acero a la vez».
2. **Mantener para apuntar y clic para ejecutar (Hitman, TLOU, Arkham).**
   - Pros: muestra el arco o el objetivo antes de soltar; muy claro para lanzar.
   - Contras: gasta el clic der., que en Mistborn ya es Hierro.
   - Regla: no usarlo para monedas salvo que el clic der. deje de ser Hierro. Sí sirve **dentro** del
     modo Shift: mantener Shift ya enseña el objetivo de moneda (lámpara, cabeza) antes del clic, como el
     arco de Hitman.
3. **Una tecla contextual con prioridades (TLOU clic izq., Mark of the Ninja clic der., Shadow of War
   Espacio).**
   - Pros: pocas teclas.
   - Contras: es la fuente principal de quejas de activación accidental (Mark of the Ninja, Arkham).
   - Regla: si una tecla hace dos cosas, que se distingan por **estado del jugador** (en el aire / en
     suelo, metal elegido), no por lo que haya cerca; y enseñar en el HUD qué hará antes de pulsar.
4. **Teclas directas + rueda de respaldo (Dishonored 2, Arkham Knight, Spider-Man).** Rueda en clic
   central mantenido; números 1-0.
   - Pros: rápido en teclado; la rueda se pasa a mando tal cual.
   - Contras: en Mistborn el clic central ya es fijar objetivo y Tab es la rueda de metales; no hacen
     falta más ruedas para Acero.
5. **El mismo modificador cambia según el metal (Odyssey 1-4 normal/apuntando; Jedi Foco).** Ctrl = Foco
   con Acero/Hierro y = escuchar con Estaño.
   - Pros: una tecla, dos usos que nunca coinciden (solo un metal elegido a la vez).
   - Contras: si se queman varios metales a la vez, hay que decidir quién gana; el HUD debe decirlo.
   - Regla: Ctrl con opción mantener/alternar (como el modo escucha de TLOU).
6. **Acordes (dos botones a la vez).** Spider-Man L1 + R1, Sekiro L1 + R1, Jedi push + pull.
   - Pros: en mando son naturales (dos dedos índices).
   - Contras: en teclado dan quejas (Sekiro); las guías piden alternativa (XAG 107, GAG).
   - Regla: todo acorde de mando tiene una tecla sola en teclado (Jedi: Survivor, tecla 1).
7. **Remapeo por acción, mantener/alternar por acción** (XAG 107, Unity): incluir Shift-perfil alto,
   Ctrl-Foco/escuchar y correr.

#### Lista 3. Trampas ergonómicas documentadas
- **Meñique en Shift (o Ctrl) mientras se hace otra cosa:** AC2 obligaba a mantener el perfil alto para
  correr todo el rato (queja en foro); Spider-Man pide mantener Shift para balancearse. La solución común
  es alternar o pasarlo a un botón del pulgar (blogs, Sekiro). Evidencia ergonómica formal: no
  encontrada.
- **Shift + Ctrl a la vez:** ambos los pulsa el meñique izquierdo; en Mistborn Shift (perfil alto) +
  Ctrl (Foco) sería un acorde de meñique. Inferencia mía, sin fuente directa: evitar que algún verbo pida
  los dos.
- **Demasiados mantenidos a la vez:** W + Shift + Espacio para esprintar en AC III y Shift + Espacio/E en
  Syndicate; una guía de Unity propone mover parkour abajo a Alt y el perfil alto al clic der. (foro, sin
  consenso).
- **Activaciones accidentales por tecla sobrecargada:** Mark of the Ninja (reseña) y Arkham Knight
  (foro).
- **La misma tecla en dos contextos que se mezclan:** perfil alto y cañón giratorio en Black Flag (foro);
  visión espectral en dos teclas a la vez en Shadow of War (foro).
- **Acordes llevados tal cual al teclado:** Sekiro (foro, opiniones divididas) y el apaño de Arkham
  Origins (mantener clic der. + números).
- **Mantener sin opción de alternar:** AC2 y AC IV (foro); las guías piden alternar (XAG 107, GAG, AGI).

### Gaps
- No pude leer las páginas de XAG 107 ni de GAG enteras (bloqueo de red); las citas son de resúmenes del
  buscador. No sé si XAG trae numeración tipo 107.x para cada punto.
- No encontré reseñas de accesibilidad (Can I Play That) de los juegos de sigilo de la lista que hablen
  de modificadores mantenidos en teclado.
- No encontré ningún estudio de ergonomía con datos sobre el meñique en juegos; solo blogs de fabricantes.

## 4. Qué esquema contextual conviene a Mistborn para Acero, monedas y atraer enemigos

### Takeaway
La propuesta que mejor encaja con lo encontrado es el **modificador de intención de Assassin's Creed**:
Shift = «perfil alto» (corre con WASD; con clic izq. lanza moneda; con clic der. atrae a un enemigo),
mientras Q/E y los botones laterales siguen siendo Acero/Hierro sin modificar. En mando: gatillos =
Acero/Hierro, un botón mantenido = perfil alto. Correr debe poder alternarse, y Ctrl (Foco/escuchar)
debe tener mantener/alternar.

### Cited Findings
- Modificador de intención mantenido que cambia el sentido de los botones de manos y de movimiento: AC1
  (clic der.), Syndicate (Shift), Unity en mando (RT). — [GamePressure AC1 (guía)](https://gamepressure.com/assassinscreedpc/controls/z31198);
  [Steam, Syndicate (foro)](https://steamcommunity.com/app/368500/discussions/0/451848855018556738/);
  [GamerGuides Unity (guía)](https://gamerguides.com/assassins-creed-unity/guide/gameplay/game-features/movement-navigation)
- Shift + clic izq. como «versión fuerte» del clic: Odyssey. — [Shacknews (prensa/guía)](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey)
- Ctrl como modificador mantenido de poderes: Jedi: Survivor (Foco). — [Prima Games (guía)](https://primagames.com/gaming/star-wars-jedi-survivor-how-to-use-force-powers)
- En mando, «mantener un botón + otro» para la versión alternativa: Arkham Knight (LT + botón). — [Arkham City Wiki (wiki)](https://arkhamcity.fandom.com/wiki/Command_list)
- Ofrecer alternar para lo que se mantiene mucho (correr) y evitar acordes obligatorios. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107)

### Inferences
- **Propuesta de teclado (para que el director elija; no es código):**

  | Entrada | Sin Shift (perfil bajo) | Con Shift mantenido (perfil alto) | Mando propuesto |
  |---|---|---|---|
  | WASD | andar | correr | stick izq. / mantener botón de perfil alto = correr |
  | Clic izq. | Acero sobre ancla (moverse) | lanzar moneda (enemigo, lámpara) | RT / perfil alto + RT |
  | Clic der. | Hierro sobre ancla (posarse, moverse) | atraer enemigo (por pieza) | LT / perfil alto + LT |
  | Q / E y botones laterales | Acero / Hierro | **igual** (no les afecta Shift) | — (en mando sobran) |
  | Ctrl | Foco (Acero/Hierro) o escuchar (Estaño) | no combinar con Shift | botón aparte, mantener/alternar |
  | Espacio ×2 | moneda bajo los pies (salto con Acero) | igual | botón de salto ×2 |

  El botón de perfil alto en mando podría ser LB mantenido o el clic del stick izq. (L3), como el sprint
  de muchos juegos; elegir con prueba. Fuente para RT/LT empujar/atraer: Jedi: Survivor (guías).
- **Regla de prioridad con Shift:** con Shift el clic izq. **solo** apunta a enemigos y lámparas; sin
  Shift, **solo** a anclas. Nunca cambia de categoría según lo que haya cerca. Esto sigue el «parkour
  abajo elige la viga baja» de Unity y ataca la métrica de < 1 objetivo no deseado por minuto.
- **Correr alternado:** si el jugador elige correr en modo alternar, Shift tocado una vez activa el perfil
  alto y los clics pasan a moneda/atraer enemigo hasta que deje de correr o vuelva a tocar Shift. El HUD
  debe mostrar el modo (icono de moneda en la retícula). Si eso confunde en pruebas, separar «correr» y
  «perfil alto» en dos acciones remapeables con la misma tecla por defecto.
- **Q + E a la vez:** solo si aporta un verbo propio (como el aturdir de Jedi o el tirar y lanzar de
  Spider-Man); en ese caso, tecla propia en teclado y acorde en mando.
- **Peligro principal:** correr + Acero sobre ancla es un combo de movimiento. Con el esquema de arriba
  se hace con Q o botón lateral mientras se mantiene Shift. Hay que medir en prueba si a los jugadores
  les sale natural o lanzan monedas sin querer al correr y hacer clic.

### Gaps
- No hay datos de prueba con jugadores; todo lo de esta sección es inferencia a partir de los referentes.
- No encontré cómo resuelven AC o Jedi: Survivor el caso «correr + acción de movimiento con el ratón»
  cuando el modificador está alternado; habría que probarlo en Mistborn.
- No encontré ningún juego que use Shift + clic der. en PC para atraer/agarrar a un enemigo; el
  precedente más cercano es el empuje con perfil alto de AC1 (con la mano vacía), que no pude confirmar
  con una fuente leída.
