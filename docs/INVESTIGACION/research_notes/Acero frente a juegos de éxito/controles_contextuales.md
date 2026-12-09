# Controles contextuales en teclado y ratón (y su paso a mando) para Acero, monedas y atraer enemigos

Nota de método (léase antes de usar estas notas). La primera versión (2026-12-08) salió de los
**resúmenes del buscador**, porque la descarga de páginas no funcionaba. **Revisión del 2026-12-09:** se
descargaron las páginas completas y se comprobó cada dato importante. Cada dato lleva ahora una marca:
`[verificado: URL]` (la página leída lo dice), `[corregido: URL — qué cambia]` (la página dice otra cosa;
el texto ya está arreglado) o `[sin verificar: motivo]`. Webs que rechazan peticiones automáticas (403) y
no se intentaron esquivar: magicgameworld.com, primagames.com, strategywiki.org, gamefaqs.gamespot.com,
gamepur.com, supercheats.com, destructoid.com, gameskinny.com, gamefront.com, wbgamessupport.wbgames.com,
en.namu.wiki y fandom.com. Otras no dieron texto: gamenguides.com (error 526), ungeek.ph (error 406) y
defkey.com (la lista de teclas no está en el HTML). Etiquetas de fuente: **(oficial)** = editor,
portador o plataforma; **(guía)** = web de guías de terceros; **(wiki)** = wiki comunitaria; **(foro)** =
hilo o guía de usuarios de Steam u otro foro; **(reseña)** = prensa.

Esquema actual de Mistborn (leído en `scripts/input_setup.gd`): WASD, Espacio salto y Espacio×2 moneda,
Shift correr, C agacharse, clic izq./Q Acero, clic der./E Hierro, botones laterales del ratón también
Acero/Hierro, clic central fijar, rueda cambia objetivo, X limpiar, V vista, Ctrl Foco, R Peltre, Tab
rueda de metales, F escuchar, G frasco. Encargo del director (`docs/INVESTIGACION/00_DECISIONES.md`):
Shift + clic izq. lanza moneda, Shift + clic der. atrae enemigo, «al estilo Assassin's Creed»; vale que
choque con correr si el esquema contextual está bien hecho; con Estaño, Ctrl mantenido = escuchar.

## 1. Assassin's Creed: cómo funciona el modificador de «perfil alto» en PC y qué opinan los jugadores

### Takeaway
En Assassin's Creed el «perfil alto» es **un modificador mantenido que cambia el sentido de las demás
teclas**: con él, moverse pasa a correr/escalar y los botones de manos pasan a sus versiones ruidosas. En
PC empezó en clic derecho (AC1, AC2) y en juegos posteriores el correr está en Shift (AC III Remastered,
Unity según guías de jugadores, Black Flag Resynced); en mando es el gatillo derecho. Que «correr» y
«acción agresiva» compartan el modificador **no es un choque en AC, es la idea**. Las quejas en PC son por
tener que mantenerlo sin opción de alternar en el menú, por compartir tecla con otro contexto (cañón
giratorio) y por las combinaciones de varias teclas mantenidas.

### Cited Findings
- **AC1 (PC):** el perfil alto va en **clic derecho** (gatillo derecho en mando); Espacio/A es la tecla de
  «piernas». — [GamePressure, controles AC1 (guía)](https://gamepressure.com/assassinscreedpc/controls/z31198)
  [verificado: https://gamepressure.com/assassinscreedpc/controls/z31198];
  [StrategyWiki, Assassin's Creed/Controls (wiki)](https://strategywiki.org/wiki/Assassin's_Creed/Controls)
  [sin verificar: StrategyWiki rechaza peticiones automáticas]
- **AC1:** activar el perfil alto (clic derecho) en un asesinato lo hace más vistoso pero «seguro que
  atrae a los guardias cercanos»: el modificador cambia a la vez el verbo y el ruido. — [GamePressure, controles AC1 (guía)](https://gamepressure.com/assassinscreedpc/controls/z31198)
  [verificado: https://gamepressure.com/assassinscreedpc/controls/z31198]
- **AC2 (PC), queja:** un jugador dice que no hay forma de alternar el perfil alto, así que «hay que
  mantener el clic derecho TODO EL RATO» para correr, y clic derecho + Espacio para esprintar y saltar a
  edificios; dice que en AC1 sí se podía alternar. Después encuentra un ajuste de alternar en el archivo
  `.ini` y se queja de que no esté en el menú; otro usuario recomienda pasar el perfil alto a Shift,
  «la tecla de correr de los FPS», porque el clic derecho cuesta mantenerlo. — [Quarter To Three, hilo AC2 PC (foro)](https://forum.quartertothree.com/t/assassins-creed-2-the-pc-edition/57941?page=3)
  [corregido: https://forum.quartertothree.com/t/assassins-creed-2-the-pc-edition/57941?page=3 — el ajuste del `.ini` lo encuentra el mismo usuario; se añade que AC1 permitía alternar]
- **AC2:** mantener la tecla de piernas mientras se va en perfil alto hace esprintar (dos teclas
  mantenidas). — [Fandom, «Animus Control & Feedback» (wiki)](https://assassinscreed.fandom.com/wiki/Animus_Control_%26_Feedback_(Updated).txt)
  [sin verificar: Fandom rechaza peticiones automáticas; el hilo de Quarter To Three dice algo parecido (clic derecho + Espacio)]
- **AC III Remastered:** «para esprintar pulsas adelante (W) y Shift a la vez», equivalente a apretar el
  gatillo derecho a fondo; no hay acción de «correr» ni «esprintar» en el menú de remapeo; el clic derecho
  es «apuntado de precisión». En otro hilo, un jugador no consigue «mantener Shift y pulsar Espacio para
  saltar lejos» y otro arregla su problema pasando el perfil alto al clic derecho (y el apuntado de
  precisión a Shift). — [Steam, AC III R (foro)](https://steamcommunity.com/app/911400/discussions/1/3185738120264274551);
  [Steam, AC III R (foro)](https://steamcommunity.com/app/911400/discussions/1/2962769352277514592)
  [corregido: https://steamcommunity.com/app/911400/discussions/1/3185738120264274551 — el esprint es W + Shift, no W + Shift + Espacio; Shift + Espacio es el salto largo]
- **Black Flag (PC):** **Shift** = correr libre a pie y = cañón giratorio en el barco. — [Prima Games, controles PC AC4 (guía)](https://primagames.com/tips/assassins-creed-4-black-flag-pc-keyboard-controls);
  [Magic Game World, AC4 (guía)](https://www.magicgameworld.com/assassins-creed-iv-black-flag-all-controls-list-for-pc/)
  [sin verificar: Prima y Magic Game World rechazan peticiones automáticas; el hilo de Steam de abajo confirma que el cañón giratorio usa por defecto la misma tecla que el perfil alto]
- **Black Flag, queja:** `HighProfileToggle=1` en el archivo de configuración funcionaba «en todos los AC
  desde AC2», pero en Black Flag es «muy poco fiable»; el usuario lo resuelve con un script de AutoHotKey y
  avisa de que el cañón giratorio usa por defecto la misma tecla que el perfil alto, así que el script
  puede interferir. — [Steam, AC IV (foro)](https://steamcommunity.com/app/242050/discussions/0/666827315642338195)
  [verificado: https://steamcommunity.com/app/242050/discussions/0/666827315642338195]
- **Black Flag Resynced (2026):** Esprintar = Shift (mando: clic del stick izq.); «Apuntar/disparar cañón
  giratorio» = **mantener Shift** (mantener RB). En mando, mantener RT o LT cambia lo que hacen los
  botones frontales (X no es lo mismo que RT + X). — [Shacknews, Resynced (prensa/guía)](https://www.shacknews.com/article/149927/assassins-creed-black-flag-resynced-controls)
  [corregido: https://www.shacknews.com/article/149927/assassins-creed-black-flag-resynced-controls — no dice que esprintar sea en modo alternar; Shift sigue siendo a la vez esprintar y cañón giratorio];
  [Wiki Resynced (wiki)](https://assassinscreedblackflagresynced.wiki/game-info/controls/)
  [corregido: https://assassinscreedblackflagresynced.wiki/game-info/controls/ — esta wiki no oficial da Shift = esprintar, Ctrl = agacharse, E = interactuar; no habla de alternar]
- **Syndicate (PC):** Shift = correr libre; **Shift + Espacio** = parkour arriba; **Shift + E** = parkour
  abajo. — [Steam, AC Syndicate (foro)](https://steamcommunity.com/app/368500/discussions/0/451848855018556738/)
  [corregido: https://steamcommunity.com/app/368500/discussions/0/451848855018556738/ — el hilo no da esas teclas; da Espacio = romper la guardia, E = contraataque, F = esquivar balas / disparo rápido, C = modo sigilo, V = vista de águila. El Shift + Espacio / E de la nota corresponde a Unity (ver abajo)]
- **Syndicate (PC), otras teclas por defecto:** correr Shift izq., interactuar E, sigilo C, lanzacuerdas
  R. — [Magic Game World, AC Syndicate (guía)](https://www.magicgameworld.com/assassins-creed-syndicate-pc-keyboard-controls/)
  [sin verificar: Magic Game World rechaza peticiones automáticas; C = sigilo sí lo confirma el hilo de Steam]
- **Unity (mando):** mantener **R2/RT** entra en perfil alto para correr «a costa de ser detectado»; R2 +
  Círculo / RT + B baja rápido desde cualquier sitio y pasa por encima o por debajo de mesas y ventanas.
  — [GamerGuides, movimiento en AC Unity (guía)](https://gamerguides.com/assassins-creed-unity/guide/gameplay/game-features/movement-navigation)
  [verificado: https://gamerguides.com/assassins-creed-unity/guide/gameplay/game-features/movement-navigation]
- **Unity (mando):** RT + A sube y RT + B baja (dos modificadores de dirección sobre el perfil alto);
  objetivo: que ya no te metas sin querer en una pared al correr. — [Inquisitr (prensa)](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/)
  [verificado: https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/]
- **Unity (diseño):** el diseñador jefe Alexandre Pedneault explica que con «parkour arriba» Arno salta a
  la viga más alta de dos, y la más baja solo se elige si se mantiene «parkour abajo». — [GameSpot (prensa)](https://www.gamespot.com/articles/assassins-creed-unity-completely-rebuilds-the-seri/1100-6421616/)
  [sin verificar: GameSpot rechaza peticiones automáticas]
- **Unity (PC):** parkour abajo = **E** en teclado (Círculo en mando), parkour arriba = Espacio, correr =
  **Shift**; para bajar rápido, «mantén tu botón de esprintar + parkour abajo»; la guía avisa de no
  abusar del salto porque Arno «trepa cosas que no querías». — [Steam, guía «Parkour Down» (foro)](https://steamcommunity.com/sharedfiles/filedetails/?id=3680902912)
  [verificado: https://steamcommunity.com/sharedfiles/filedetails/?id=3680902912]
- **Unity (PC), ergonomía:** una guía avanzada recomienda «pasar interactuar y parkour abajo a Alt y el
  perfil alto al clic derecho» y avisa de que entonces Shift queda para el disparo rápido; también: perfil
  alto + parkour arriba para subir, solo perfil alto para ir de lado, perfil alto + agacharse para correr
  sin encaramarse a nada. Es una sola guía, no consenso. — [Steam, guía avanzada AC Unity (foro)](https://steamcommunity.com/sharedfiles/filedetails/?id=3449327026)
  [verificado: https://steamcommunity.com/sharedfiles/filedetails/?id=3449327026]
- **Unity:** controles de teclado remapeables. — [PC Gamer, reseña AC Unity (reseña)](https://www.pcgamer.com/uk/assassins-creed-unity-review)
  [corregido: https://www.pcgamer.com/uk/assassins-creed-unity-review — la reseña no menciona el remapeo; dato retirado (las guías de Steam sí lo dan por hecho)]
- **Shadows (2025):** Ubisoft intercambia agacharse y esquivar y fusiona esquivar con «parkour abajo», para
  pasar de esquivar a parkour directamente. — [Notebookcheck (prensa)](https://www.notebookcheck.net/Ubisoft-teases-Assassin-s-Creed-Shadows-parkour-with-ninja-like-traversal-and-a-grappling-hook.943354.0.html)
  [verificado: https://www.notebookcheck.net/Ubisoft-teases-Assassin-s-Creed-Shadows-parkour-with-ninja-like-traversal-and-a-grappling-hook.943354.0.html]
- **Odyssey (PC):** **Shift + clic izq. = ataque fuerte**; Ctrl = andar; habilidades en 1-4 y ` (tecla a
  la izquierda del 1) cambia de juego de habilidades; R = ataque de sobrecarga (*overpower*); Shift =
  subir; C = bajar / agacharse; Espacio = esquivar; Q = parar; F = asesinar; E = noquear; clic der. =
  apuntar; clic central = fijar objetivo. — [Shacknews, Odyssey PC (prensa/guía)](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey)
  [corregido: https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey — el ataque de sobrecarga es R, no Shift + F];
  [Magic Game World, Odyssey (guía)](https://www.magicgameworld.com/assassins-creed-odyssey-pc-keyboard-controls/)
  [sin verificar: Magic Game World rechaza peticiones automáticas]
- **Odyssey:** dos juegos de atajos (cuerpo a cuerpo y a distancia) en las mismas teclas 1-4; el juego
  elige según si se apunta. — [NamuWiki, habilidades de Odyssey (wiki)](https://en.namu.wiki/w/%EC%96%B4%EC%8C%94%EC%8B%A0%20%ED%81%AC%EB%A6%AC%EB%93%9C:%20%EC%98%A4%EB%94%94%EC%84%B8%EC%9D%B4/%EB%8A%A5%EB%A0%A5)
  [sin verificar: NamuWiki rechaza peticiones automáticas; Shacknews solo confirma 1-4 y la tecla ` para cambiar de juego]
- **Odyssey (mando):** L2 = apuntar el arco; R1 = disparar. — [Gamepur, controles Odyssey (guía)](https://www.gamepur.com/guides/controls-layout-assassins-creed-odyssey)
  [sin verificar: Gamepur rechaza peticiones automáticas]
- **Odyssey, conflicto de fuentes:** Shacknews da Shift = subir, Espacio = esquivar y Q = parar; la guía de
  Magic Game World no se pudo leer, así que el conflicto ya no se puede comprobar. — [Shacknews](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey)
  [corregido: https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey — esquivar es Espacio y parar es Q según la fuente leída]

### Inferences
- El «estilo Assassin's Creed» que pide el director es el **modificador de intención**: una tecla
  mantenida que no es un verbo propio sino que dice «ahora actúo en perfil alto (rápido, ruidoso,
  agresivo)». Aplicado a Mistborn: **Shift = perfil alto**; Shift + WASD corre, Shift + clic izq. lanza
  moneda (letal, ruidosa), Shift + clic der. atrae a un enemigo. Sin Shift, los clics son el Acero/Hierro
  «de perfil bajo» sobre anclas. Así el choque con correr desaparece por diseño.
- El precedente exacto de Shift + clic en PC es Odyssey (Shift + clic izq. = ataque fuerte, verificado). En
  Odyssey y AC el modificador se lee como «versión fuerte del mismo botón», no como «otro sistema».
- El patrón de Unity (RT + A sube, RT + B baja) es una regla de prioridad explícita: la tecla de intención
  decide entre candidatos. Sirve para Mistborn: con Shift el clic izq. solo apunta a enemigos y lámparas;
  sin Shift, solo a anclas.
- El riesgo documentado es mantener el modificador mucho rato sin opción de alternar en el menú (AC2,
  Black Flag) y que la misma tecla signifique dos cosas en contextos que se mezclan (Shift = correr y cañón
  giratorio, todavía en Resynced). Si Shift = correr se ofrece en modo alternar, hay que decidir si
  «correr» alternado sigue contando como perfil alto.

### Gaps
- Sigue sin aparecer la lista **oficial** de teclas por defecto de Unity en PC. Dos guías de Steam leídas
  dan Shift = correr/esprintar, Espacio = parkour arriba y E = parkour abajo, y una propone mover el perfil
  alto al clic derecho, lo que indica que por defecto no está ahí.
- No encontré una lista fiable de **Origins** en PC.
- No encontré entrevistas de Ubisoft sobre por qué movieron el perfil alto de clic derecho a Shift.
- Las teclas de Syndicate (Shift + Espacio / E) quedan sin fuente: el hilo citado no las da.

## 2. Cómo resuelven muchos verbos con pocas entradas los demás referentes (teclado y mando)

### Takeaway
Hay cinco recetas y cada juego mezcla varias: (a) **mantener para apuntar y clic para ejecutar** (Hitman,
Arkham Origins con el apaño de la comunidad), (b) **modificador mantenido + tecla** (AC, Odyssey, Jedi:
Survivor con su Foco en Ctrl, Arkham en mando con LT + botón, Black Flag Resynced con RT/LT + botón), (c)
**una tecla contextual con prioridades** (Shadow of War con Espacio para correr y escalar), (d) **teclas
directas 1-0** con rueda de respaldo en clic central mantenido (Dishonored, Arkham Knight), (e) **acordes de
dos botones** en mando que en PC reciben su propia tecla o un acorde de ratón (Jedi: Survivor, Spider-Man,
Sekiro). Las quejas en PC se concentran en (c) cuando una tecla hace demasiado y en (e) cuando el acorde se
lleva tal cual al teclado.

### Cited Findings

#### Tabla 1. Teclas por defecto relevantes, PC y mando

| Juego | Verbo | PC por defecto | Mando | Fuente y verificación |
|---|---|---|---|---|
| Hitman (2016) | Apuntar / lanzar objeto | Mantener clic der. (sale una línea blanca con el arco) + clic izq. lanza; con arma blanca, apuntar a la cabeza hace que el arco «se fije» | — (no encontrado) | [Manual Feral (oficial)](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/) [verificado: https://www.feralinteractive.com/en/manuals/hitman/latest/linux/] |
| Hitman (2016) | Instinto | Ctrl | — | [Manual Feral (oficial)](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/) [verificado: https://www.feralinteractive.com/en/manuals/hitman/latest/linux/]; [Supercheats (guía)](https://www.supercheats.com/hitman/walkthrough/controls-pc) [sin verificar: rechaza peticiones automáticas] |
| Hitman (2016) | Interactuar / recoger / usar objeto / soltar / acción ágil / colocar | E / F / G (mantener) / G / X / Alt izq. (mantener); además Shift izq. correr, C agacharse, Espacio cobertura, Q cuerpo a cuerpo, B arrastrar, T disfraz, Bloq Mayús enfundar, V hombro de cámara | — | [Manual Feral (oficial)](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/) [verificado: https://www.feralinteractive.com/en/manuals/hitman/latest/linux/]; Hitman 3: [Keyboardista (guía)](https://www.keyboardista.com/en/shortcuts/hitman-3-game/) [verificado: https://www.keyboardista.com/en/shortcuts/hitman-3-game/ — da E, F y G y «recoger (mantener)»] |
| Hitman: Blood Money | Lanzar | Mantener G para preparar, apuntar con el ratón, soltar G para lanzar | — | [Manual PC Blood Money (oficial)](https://support.na.square-enix.com/document/manual/996/Hitman_Blood_Money_PC.pdf) [verificado: https://support.na.square-enix.com/document/manual/996/Hitman_Blood_Money_PC.pdf] |
| The Last of Us Part I | Apuntar | Clic der. | — | [Destructoid (prensa)](https://www.destructoid.com/the-last-of-us-part-1-all-controls-list-for-pc/); [Magic Game World (guía)](https://www.magicgameworld.com/the-last-of-us-part-i-pc-keyboard-controls-and-key-bindings/) [sin verificar: ambas rechazan peticiones automáticas] |
| The Last of Us Part I | Recargar / lanzamiento rápido / usar (una tecla contextual) | Clic izq. (o R) | — | [Magic Game World (guía)](https://www.magicgameworld.com/the-last-of-us-part-i-pc-keyboard-controls-and-key-bindings/) [sin verificar: rechaza peticiones automáticas] |
| The Last of Us Part I | Modo escucha | Mantener Q (por defecto) | — | [Steam, TLOU I (foro)](https://steamcommunity.com/app/1888930/discussions/0/3827537848342654760/) [corregido: https://steamcommunity.com/app/1888930/discussions/0/3827537848342654760/ — el hilo confirma «mantener Q», pero no habla de una opción mantener/alternar] |
| Star Wars Jedi: Survivor | Empujar / Atraer (Fuerza) | 2 / 3 | Empujar RT, Atraer LT | [EA ABLE (oficial)](https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller) [verificado: https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller — «Push: RT or 2», «Pull: LT or 3»]; [PCGamesN (prensa)](https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers) [verificado: https://www.pcgamesn.com/star-wars-jedi-survivor/force-powers]; [GameSkinny (guía)](https://www.gameskinny.com/tips/star-wars-jedi-survivor-controls-guide/) [sin verificar: rechaza peticiones automáticas] |
| Jedi: Survivor | Foco / poderes con Foco | **Ctrl** (Foco) + teclas de poderes que se desbloquean («B o Z», «Y o F», «4») | **RB** (Foco) | [EA ABLE (oficial)](https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller) [corregido: https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller — Foco = RB o Ctrl; la página oficial no da Espacio para ningún poder]; [Prima Games (guía)](https://primagames.com/gaming/star-wars-jedi-survivor-how-to-use-force-powers) [sin verificar: rechaza peticiones automáticas] |
| Jedi: Survivor | Empujar y atraer a la vez («wrenching pull») | Tecla 1 (no aparece en el menú y no se puede desasignar, según un usuario) | LT + RT a la vez | [Steam, Jedi: Survivor (foro)](https://steamcommunity.com/app/1774580/discussions/0/755052476150885916/) [verificado: https://steamcommunity.com/app/1774580/discussions/0/755052476150885916/] |
| Jedi: Survivor | Fijar objetivo / modo lento | Clic central / tecla «=» alterna el «Slow Mode» | Clic del stick der. | [EA ABLE (oficial)](https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller) [verificado: https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller] |
| Control | Lanzar (telequinesis) / Escudo / Esquivar / Agarrar | E / Q (mantener) / Ctrl / F | Lanzar RB (mantener), Escudo LB (mantener), Esquivar B, Apuntar LT, Disparar RT | [ShortcutPosters (guía)](https://shortcutposters.com/games/control/) [verificado: https://shortcutposters.com/games/control/]; [GameAccess / SpecialEffect (accesibilidad)](https://gameaccess.info/control-controls-walkthrough-video/) [verificado: https://gameaccess.info/control-controls-walkthrough-video/ — da el mando]; [DefKey (guía)](https://defkey.com/control-game-pc-shortcuts) [sin verificar: la lista no está en el HTML] |
| Spider-Man Remastered | Balancearse | **Mantener Shift** (o alternar en opciones) | Mantener R2 (en suelo R2 = correr) | [Can I Play That (reseña de accesibilidad)](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/) [verificado: https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/]; mando: [Newsweek (prensa)](https://www.newsweek.com/entertainment/video-games/spiderman-ps4-beginners-guide-tips-tricks-1110064) [verificado: https://www.newsweek.com/entertainment/video-games/spiderman-ps4-beginners-guide-tips-tricks-1110064]; [Magic Game World (guía)](https://www.magicgameworld.com/marvels-spider-man-remastered-pc-controls/), [StrategyWiki (wiki)](https://strategywiki.org/wiki/Marvel's_Spider-Man/Controls) [sin verificar: ambas rechazan peticiones automáticas] |
| Spider-Man Remastered | Otras teclas de movimiento | X picado, Espacio salto, C *zip* a cornisa, T trucos aéreos | — | [Can I Play That](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/) [verificado: https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/] |
| Spider-Man Remastered | Usar artilugio / rueda | E / mantener clic central; rueda del ratón cambia | R1 / mantener L1 | PC: [GamenGuides (guía)](https://www.gamenguides.com/marvels-spider-man-remastered-controls-and-shortcuts-guide) [sin verificar: error 526]; mando: [Newsweek (prensa)](https://www.newsweek.com/entertainment/video-games/spiderman-ps4-beginners-guide-tips-tricks-1110064) [verificado: https://www.newsweek.com/entertainment/video-games/spiderman-ps4-beginners-guide-tips-tricks-1110064] |
| Spider-Man | Acorde: lanzar objeto del entorno / ir a un punto | — | **L1 + R1** / **L2 + R2** | L1 + R1: [Newsweek (prensa)](https://www.newsweek.com/entertainment/video-games/spiderman-ps4-beginners-guide-tips-tricks-1110064) [verificado: https://www.newsweek.com/entertainment/video-games/spiderman-ps4-beginners-guide-tips-tricks-1110064]; L2 + R2: [Diapositivas GDC 2019 (oficial)](https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf) [verificado: https://media.gdcvault.com/gdc2019/presentations/Sheahan_Doug_ConcreteJungleGym.pdf]; [StrategyWiki](https://strategywiki.org/wiki/Marvel's_Spider-Man/Controls) [sin verificar: rechaza peticiones automáticas] |
| Batman: Arkham Knight | Rueda de artilugios / selección directa | Mantener clic central / teclas numéricas | Mantener cruceta abajo | [SegmentNext (guía)](https://segmentnext.com/batman-arkham-knight/items/gadgets) [verificado: https://segmentnext.com/batman-arkham-knight/items/gadgets] |
| Arkham Knight | Disparo rápido de artilugio | **Doble toque de la tecla numérica** (1 batarang, 2 batgarra, 3 gel explosivo, 4 carga eléctrica remota); bomba de humo «cuando lo indica»: clic der. | Toque de LT = batarang; **mantener LT + botón**: Y batgarra, X gel, B carga eléctrica remota; humo «cuando lo indica»: Y | [SegmentNext (guía)](https://segmentnext.com/batman-arkham-knight/items/gadgets) [corregido: https://segmentnext.com/batman-arkham-knight/items/gadgets — B es la carga eléctrica remota, no abrojos; el clic der. es la bomba de humo cuando hay aviso]; [GottaBeMobile (guía)](https://www.gottabemobile.com/every-batman-arkham-knight-gadget-how-to-use-it/) [verificado: https://www.gottabemobile.com/every-batman-arkham-knight-gadget-how-to-use-it/ — LT + Y batgarra rápida; LT y RT a la vez lanzan un batarang al frente]; [Arkham City Wiki (wiki)](https://arkhamcity.fandom.com/wiki/Command_list) [sin verificar: Fandom rechaza peticiones automáticas] |
| Arkham Knight | Combos especiales | Alt + 1/2/3/4 (según el manual, cita un usuario) | — | [Steam, Arkham Knight (foro)](https://steamcommunity.com/app/208650/discussions/0/523890046878327616) [verificado: https://steamcommunity.com/app/208650/discussions/0/523890046878327616] |
| Dishonored (1) | Poder o artilugio de la mano izq. / rueda / atajos | Clic der. / mantener clic central (rueda), rueda del ratón para elegir / 1-0 para asignar y usar atajos; rueda arriba/abajo = atajo siguiente/anterior; Shift (mantener) esprintar; Ctrl bloquear o estrangular | — | [Manual de Dishonored en Steam (oficial)](https://store.steampowered.com/manual/205100) [verificado: https://store.steampowered.com/manual/205100 — es el manual del primer juego, no del 2] |
| Dishonored 2 | Rueda de acceso rápido | Botón 3 del ratón (clic central) por defecto; remapeable | — | [Steam, Dishonored 2 (foro)](https://steamcommunity.com/app/403640/discussions/0/1726450077663947757/) [verificado: https://steamcommunity.com/app/403640/discussions/0/1726450077663947757/]; [Dishonored Wiki (wiki)](https://dishonored-archive.fandom.com/wiki/Controls) [sin verificar: Fandom rechaza peticiones automáticas; «o Bloq Mayús» queda sin fuente]; [Magic Game World (guía)](https://www.magicgameworld.com/dishonored-2-pc-keyboard-controls-guide/) [sin verificar: rechaza peticiones automáticas] |
| Mark of the Ninja | Espada / gancho / interactuar / herramienta secundaria / foco | Clic izq. / clic der. / E / Alt izq. + clic izq. o Q / Ctrl izq.; Espacio salta o se suelta del techo | — | [Steam, MotN (foro)](https://steamcommunity.com/app/214560/discussions/0/864961175327977963/) [corregido: https://steamcommunity.com/app/214560/discussions/0/864961175327977963/ — la fila antes decía «1-4 y rueda» para herramientas; el hilo leído da Alt + clic izq. o Q. El otro hilo citado (https://steamcommunity.com/app/214560/discussions/0/846938350987050458) trata de un fallo de mando y no da teclas]; [GameFAQs (foro)](https://gamefaqs.gamespot.com/boards/686689-mark-of-the-ninja/66513628) [sin verificar: rechaza peticiones automáticas] |
| Mark of the Ninja | Muerte silenciosa | Clic izq. ralentiza el tiempo y enseña una flecha; mantener y deslizar el ratón en esa dirección; si no, mata con ruido | — | [Steam, MotN (foro)](https://steamcommunity.com/app/214560/discussions/0/864961175327977963/) [verificado: https://steamcommunity.com/app/214560/discussions/0/864961175327977963/] |
| Sekiro | Usar prótesis / cambiarla / gancho | Ctrl / Z / F; clic izq. atacar, clic der. desviar | R2/RT / Triángulo/Y / L2/LT | PC: [EzzyGameStats (guía)](https://ezzygamestats.com/games/digital-games/2019-games/sekiro-shadows-die-twice/guides/sekiro-controls-guide.html) [verificado: https://ezzygamestats.com/games/digital-games/2019-games/sekiro-shadows-die-twice/guides/sekiro-controls-guide.html]; mando: [GosuNoob (guía)](https://www.gosunoob.com/sekiro-shadows-die-twice/controls-list-playstation-4-xbox-one-pc/) [verificado: https://www.gosunoob.com/sekiro-shadows-die-twice/controls-list-playstation-4-xbox-one-pc/]; [Magic Game World (guía)](https://www.magicgameworld.com/sekiro-shadows-die-twice-pc-keyboard-controls/) [sin verificar: rechaza peticiones automáticas] |
| Sekiro | Arte de combate | Mantener clic der. + clic izq. (según un usuario) | **L1 + R1** | Mando: [GosuNoob (guía)](https://www.gosunoob.com/sekiro-shadows-die-twice/controls-list-playstation-4-xbox-one-pc/) [verificado: https://www.gosunoob.com/sekiro-shadows-die-twice/controls-list-playstation-4-xbox-one-pc/]; teclado: [Steam, Sekiro (foro)](https://steamcommunity.com/app/814380/discussions/0/4747300038103915230/) [corregido: https://steamcommunity.com/app/814380/discussions/0/4747300038103915230/ — antes «no encontrado en teclado»] |
| Ghost of Tsushima | Desafío / elegir arma rápida / usarla / esquivar / apuntar | X / R / F / Ctrl izq. / Alt izq. | — | [Yandere Games (guía)](https://yandere.games/ghost-of-tsushima-pc-controls/) [verificado: https://yandere.games/ghost-of-tsushima-pc-controls/]; [DefKey (guía)](https://defkey.com/ghost-of-tsushima-pc-shortcuts) [sin verificar: la lista no está en el HTML; el conflicto Alt/Ctrl entre guías no se pudo comprobar] |
| Shadow of War | Mundo espectral / poderes | V (y también Bloq Mayús, según un usuario) / E, R, T, C, F | — | [Steam, Shadow of War (foro)](https://steamcommunity.com/app/356190/discussions/0/3148556875508123001/) [verificado: https://steamcommunity.com/app/356190/discussions/0/3148556875508123001/ — solo lo de la visión]; [WB Games (oficial)](https://wbgamessupport.wbgames.com/hc/en-us/articles/360002000607-Middle-Earth-Shadow-of-War-Starter-Guide), [Magic Game World (guía)](https://www.magicgameworld.com/middle-earth-shadow-of-war-pc-controls/) [sin verificar: ambas rechazan peticiones automáticas] |
| Shadow of War | Correr y escalar en una tecla | Espacio («la MISMA función») | — | [Steam, Shadow of War (foro)](https://steamcommunity.com/app/356190/discussions/0/3148556875508123001/) [verificado: https://steamcommunity.com/app/356190/discussions/0/3148556875508123001/]; agarrar Ctrl izq. [sin verificar: Magic Game World rechaza peticiones automáticas] |
| AC Unity | Correr / arriba / abajo | Shift / Espacio / E (bajar rápido: correr + E) | RT / RT + A / RT + B | [Steam, guía Unity (foro)](https://steamcommunity.com/sharedfiles/filedetails/?id=3680902912) [verificado: https://steamcommunity.com/sharedfiles/filedetails/?id=3680902912]; [Inquisitr (prensa)](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/) [verificado: https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/] |
| AC Odyssey | Ataque fuerte / habilidades / fijar | Shift + clic izq. / 1-4 (` cambia de juego) / clic central | R2 / L2 apuntar arco | [Shacknews (prensa/guía)](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey) [verificado: https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey]; mando: [Gamepur (guía)](https://www.gamepur.com/guides/controls-layout-assassins-creed-odyssey) [sin verificar: rechaza peticiones automáticas] |

(Las casillas «—» son datos que no encontré; ver Gaps. La fila de Syndicate se quitó: el hilo citado no
daba esas teclas. La de Dishonored 2 «poder equipado: clic der.» se cambió por el manual de Dishonored 1.)

#### Hallazgos sobre conflictos y quejas
- **Mark of the Ninja (PC):** una reseña titula «gran sigilo lastrado por los controles» y habla de lanzar
  al ninja contra los guardias sin querer. — [GameFront (reseña)](https://www.gamefront.com/news/mark-of-the-ninja-pc-review-great-stealth-hampered-by-controls)
  [sin verificar: GameFront rechaza peticiones automáticas]. En Steam, un jugador se queja de que el juego
  enseña los botones de Xbox en vez de las teclas; otro dice que con teclado y ratón «es más fácil apuntar
  el gancho y el teletransporte». — [Steam, MotN (foro)](https://steamcommunity.com/app/214560/discussions/0/864961175327977963/)
  [verificado: https://steamcommunity.com/app/214560/discussions/0/864961175327977963/]
- **Arkham Knight (PC):** un usuario se queja de que Batman hace el disparo rápido normal en vez del
  artilugio de combo (dos verbos en la misma tecla según el momento). — [Steam, Arkham Knight (foro)](https://steamcommunity.com/app/208650/discussions/0/523890046878327616)
  [verificado: https://steamcommunity.com/app/208650/discussions/0/523890046878327616]
- **Arkham Origins (PC):** no había teclas de disparo rápido en el menú; el apaño de la comunidad fue
  **mantener clic der. y tocar de 1 a =**, es decir, copiar en teclado el «mantener apuntar + botón» del
  mando. Otro usuario dice que en Asylum y City funcionaban combinaciones como **Shift + clic der.** para
  movimientos especiales y que en Origins ya no se reconocían. — [Steam, Arkham Origins (foro)](https://steamcommunity.com/app/209000/discussions/0/792924952445431006)
  [verificado: https://steamcommunity.com/app/209000/discussions/0/792924952445431006]
- **Arkham Knight, mando:** en planeo, el disparo rápido pide LT + botón y además mantener el stick izq. — [Steam, Arkham Knight (foro)](https://steamcommunity.com/app/208650/discussions/0/3186865169877948599/)
  [corregido: https://steamcommunity.com/app/208650/discussions/0/3186865169877948599/ — el hilo es una charla general «¿teclado o mando?»; un usuario dice que le costaba planear con mando y otro aclara que todos los disparos rápidos son «LT + un botón»; nadie habla del stick izq.]
- **Sekiro (PC):** un usuario dice que es «básicamente imposible» hacer el arte de combate de forma fiable
  con teclado y ratón (lo hace a veces bloquear en vez del ataque) y que el gancho al jinete falla; otro
  responde que es «mantener clic der. y pulsar clic izq.» y que los controles le funcionan
  «perfectamente». — [Steam, Sekiro (foro)](https://steamcommunity.com/app/814380/discussions/0/4747300038103915230/)
  [corregido: https://steamcommunity.com/app/814380/discussions/0/4747300038103915230/ — el hilo no dice que no se pueda reasignar]. En otro hilo, un jugador con 2.500 h en teclado y ratón dice que basta para completarlo y otro que se pueden **remapear todos los botones** y cambiar los avisos a teclado. — [Steam, Sekiro (foro)](https://steamcommunity.com/app/814380/discussions/0/3592212630599012823)
  [corregido: https://steamcommunity.com/app/814380/discussions/0/3592212630599012823 — este hilo no menciona poner esquivar/correr en un botón lateral]
- **Shadow of War (PC):** hilo «¿Los controles de teclado son una broma?»: Bloq Mayús y V vienen asignados a
  la vez a la visión espectral; correr y escalar van en Espacio como **la misma función**, y el usuario se
  encarama sin querer a bordes y objetos y tiene que pulsar E para bajar. — [Steam, Shadow of War (foro)](https://steamcommunity.com/app/356190/discussions/0/3148556875508123001/)
  [verificado: https://steamcommunity.com/app/356190/discussions/0/3148556875508123001/]
- **Jedi: Survivor (PC):** la tecla 1 hace empujar y atraer a la vez aunque se desasigne todo, y no aparece
  en el menú; otro usuario explica que es el «wrenching pull», que en mando son los dos gatillos a la vez, y
  que el teclado tiene pocos modificadores. — [Steam, Jedi: Survivor (foro)](https://steamcommunity.com/app/1774580/discussions/0/755052476150885916/)
  [corregido: https://steamcommunity.com/app/1774580/discussions/0/755052476150885916/ — no es «el mismo usuario» quien dice que 2 atrae y 3 empuja; es otro usuario, como ejemplo hipotético. La página oficial de EA da 2 = empujar, 3 = atraer]
- **Dishonored 2 (PC):** a un usuario la rueda dejó de abrirse con el botón 3 del ratón (su valor por
  defecto); dice que probará a pasarla a Q. — [Steam, Dishonored 2 (foro)](https://steamcommunity.com/app/403640/discussions/0/1726450077663947757/)
  [corregido: https://steamcommunity.com/app/403640/discussions/0/1726450077663947757/ — el hilo no confirma que lo arreglara]
- **The Last of Us Part I (PC):** a un jugador el modo escucha (mantener Q) no le respondía; la solución
  que da otro fue salir al escritorio y reiniciar el juego. — [Steam, TLOU I (foro)](https://steamcommunity.com/app/1888930/discussions/0/3827537848342654760/)
  [corregido: https://steamcommunity.com/app/1888930/discussions/0/3827537848342654760/ — no lo resolvieron cambiando mantener/alternar]
- **Spider-Man Remastered (PC):** por defecto hay que mantener Shift para seguir balanceándose, lo que
  cansa en trayectos largos; la opción de alternar balanceo y parkour lo arregla pero quita el control del
  momento de saltar desde la cuerda; se puede remapear casi todo, y Esc no se puede remapear como tecla
  principal pero sí como secundaria. — [Can I Play That (reseña de accesibilidad)](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/)
  [verificado: https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/ — la frase es de Can I Play That];
  [Ungeek, teclado frente a mando (reseña)](https://www.ungeek.ph/2022/08/marvels-spider-man-remastered-on-pc-keyboard-and-mouse-vs-controller/)
  [sin verificar: error 406]; [GamenGuides (guía)](https://www.gamenguides.com/marvels-spider-man-remastered-controls-and-shortcuts-guide)
  [sin verificar: error 526]
- **Control:** las opciones permiten alternar en vez de mantener el escudo, el lanzamiento y el apuntado;
  hay ayuda al apuntado y «stickiness» (la cámara va más lenta al apuntar); el «Assist Mode» llegó el 27 de
  agosto de 2020. — [GameAccess (accesibilidad)](https://gameaccess.info/control-controls-walkthrough-video/)
  [verificado: https://gameaccess.info/control-controls-walkthrough-video/]

### Inferences
- **Hitman** usa «mantener clic der. para apuntar y clic izq. para lanzar», con un arco visible que se fija
  a la cabeza. En Mistborn el clic der. ya es Hierro, así que esa receta no cabe sin quitarle el clic der.
  al Hierro; por eso el modificador Shift (receta AC/Odyssey) es la vía que respeta el esquema actual.
- **Jedi: Survivor** es el precedente más cercano a Mistborn: empujar y atraer como dos verbos hermanos en
  teclas propias (2/3, RT/LT en mando, verificado en la página oficial de EA), y un **Foco en Ctrl** (RB en
  mando) que da acceso a otros poderes. Encaja con «Ctrl = Foco con Acero/Hierro, Ctrl = escuchar con
  Estaño».
- **Q + E a la vez:** hay precedentes de «empujar y atraer juntos» como verbo propio (Jedi: Survivor,
  «wrenching pull»; Spider-Man L1 + R1, lanzar objetos). En PC, Jedi: Survivor le da una **tecla propia**
  (1) en vez de pedir las dos a la vez, pero sin dejar remapearla, y eso genera quejas. Si Mistborn
  conserva Q + E, debería tener también una tecla sola remapeable y un acorde en mando.
- **Arkham** resuelve el paso a mando así: en mando es «mantener LT + botón»; en teclado es «doble toque de
  la tecla numérica». Arkham Asylum y City ya usaban **Shift + clic der.** para movimientos especiales
  (según un usuario): es el precedente más cercano a «Shift + clic der. = atraer enemigo».
- Las quejas más repetidas (Shadow of War, Arkham Knight y, sin verificar, Mark of the Ninja) son de **una
  tecla que hace dos cosas y el juego elige la equivocada**. El modificador explícito (el jugador dice qué
  quiere) evita eso mejor que una prioridad oculta.

### Gaps
- No encontré la tecla de lanzar en Hitman en mando, ni teclas de mando fiables de Mark of the Ninja, Ghost
  of Tsushima y Shadow of War. Resuelto: el mando de Control (GameAccess) y el de Jedi: Survivor (EA ABLE).
- No encontré las teclas de **Shadow of Mordor** (solo Shadow of War) ni de **Dishonored 2** para
  inclinarse, Guiño y lanzar objetos; la tecla de poder de Dishonored 2 solo está confirmada para el
  primer juego.
- No encontré la tecla de **lanzar** en Mark of the Ninja.
- Las teclas de The Last of Us Part I (apuntar, recargar/usar) quedan sin verificar: sus fuentes rechazan
  peticiones automáticas.
- Ninguna fuente de esta tabla es PCGamingWiki (rechaza peticiones automáticas; no se intentó).

## 3. Qué patrones se alaban o critican en teclado, y qué dicen las guías de accesibilidad

### Takeaway
Las guías de accesibilidad (Xbox XAG 107, Game Accessibility Guidelines, Accessible Games Initiative)
coinciden en tres cosas: **no exigir pulsaciones simultáneas** (o dar una alternativa), **no exigir
mantener mucho rato** (ofrecer alternar, pulsar una vez o doble pulsación) y **remapeo completo por
acción**, dentro del juego. Las quejas de jugadores apuntan a lo mismo. La evidencia ergonómica «dura»
sobre el meñique es pobre (blogs de fabricantes con modelos propios); pasar esquivar o correr a un botón
lateral del ratón es práctica de jugadores, con un contrapunto: mueve el ratón al pulsar.

### Cited Findings
- **XAG 107 (Xbox):** «Evitar mecánicas en las que el jugador tenga que pulsar dos botones a la vez para
  activar una función» y, si no se puede evitar, dar una alternativa menos exigente o permitir saltarse
  esa parte. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
  [verificado: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107]
- **XAG 107:** evitar mantener una tecla mucho rato antes de que cuente; revisar los puntos donde hay que
  mantener «2-3 segundos o más»; ejemplo de una puerta que pide mantener RT 3 s. Como alternativa a gestos
  complejos acepta una pulsación, doble pulsación o una pulsación larga **de menos de 3 s**. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
  [verificado: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107]
- **XAG 107:** los controles que se mantienen mucho, como **acelerar, esprintar o disparar**, son
  candidatos a activarse de forma permanente («toggles and auto holds»; ejemplo: el salto automático de
  Minecraft). Esa sección se añadió en la **versión 3.0 (9 de mayo de 2022)**. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107);
  [Historial de versiones XAG (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xag-version-history)
  [corregido: https://learn.microsoft.com/en-us/xbox/accessibility/xag-version-history — no fue la 3.1 (7 de octubre de 2022), que añadió las pautas de entrada táctil en móvil]
- **XAG 107:** permitir **remapear acciones** (ejemplo: si recoger objetos pide A + B, dejar asignar
  «recoger» solo a X), dar remapeo completo dentro del juego aunque la plataforma tenga el suyo (incluida
  la tecla Esc en PC) y que los avisos, consejos y tutoriales enseñen la tecla remapeada. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
  [verificado: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107];
  [devdocs Xbox, XAG 107 (oficial)](https://devdocs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-107-input.md)
  [sin verificar: la página cargó pero no se revisó a fondo; learn.microsoft.com basta]
- **XAG 107, ejemplos útiles:** The Long Dark tiene «interacciones accesibles» que convierten toda acción de
  mantener en pulsar; Gears 5 deja elegir entre mantener y pulsar rápido en los momentos de pulsaciones
  repetidas; en Call of Duty: Mobile el apuntado se puede activar con «tocar y mantener», «tocar»,
  «híbrido» o «doble toque»; un botón se activa al **soltarlo**, no al pulsarlo, para poder cancelar. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
  [verificado: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107]
- **Game Accessibility Guidelines (Motor, nivel intermedio):** «Evitar / dar alternativas a mantener
  botones pulsados». La frase «un botón de alternar hace la vida mucho más fácil» es la cita de un jugador
  (cyusha, Reddit) que recoge la guía. La guía añade que jugar alternando es «algo más lento» que mantener
  y que lo automático da menos control, así que lo ideal es una opción para que el jugador elija. — [GAG, mantener botones](https://gameaccessibilityguidelines.com/avoid-provide-alternatives-to-requiring-buttons-to-be-held-down/)
  [corregido: https://gameaccessibilityguidelines.com/avoid-provide-alternatives-to-requiring-buttons-to-be-held-down/ — la frase es de un jugador citado, no de la guía; se añade el matiz de velocidad]
- **Game Accessibility Guidelines (Motor, intermedio):** las acciones simultáneas no deben ser obligatorias,
  solo un método alternativo o complementario; combinar mantener y mover con precisión «multiplica el
  problema». — [GAG, acciones simultáneas](https://gameaccessibilityguidelines.com/ensure-that-multiple-simultaneous-actions-eg-click-drag-or-swipe-are-not-required-and-included-only-as-a-supplementary-alternative-input-method/)
  [verificado: https://gameaccessibilityguidelines.com/ensure-that-multiple-simultaneous-actions-eg-click-drag-or-swipe-are-not-required-and-included-only-as-a-supplementary-alternative-input-method/]
- **Game Accessibility Guidelines (Motor, avanzado):** pausa de 0,5 s entre entradas como opción (contra
  pulsaciones repetidas sin querer por temblores). — [GAG, cool-down entre entradas](https://gameaccessibilityguidelines.com/include-a-cool-down-period-post-acceptance-delay-of-0-5-seconds-between-inputs/)
  [verificado: https://gameaccessibilityguidelines.com/include-a-cool-down-period-post-acceptance-delay-of-0-5-seconds-between-inputs/]
- **Game Accessibility Guidelines (Motor, básico):** remapeo de controles; lo ideal son perfiles más una
  opción personalizada de remapeo completo, dentro del juego aunque la consola ya lo ofrezca (así los avisos
  enseñan la tecla correcta). — [GAG, remapeo](https://gameaccessibilityguidelines.com/allow-controls-to-be-remapped-reconfigured/)
  [verificado: https://gameaccessibilityguidelines.com/allow-controls-to-be-remapped-reconfigured/]
- **Accessible Games Initiative (julio de 2025), etiqueta «Playable without Button Holds»:** como
  alternativa a una entrada digital mantenida valen una pulsación sola, alternar, una doble pulsación o
  pasar la pulsación mantenida a una entrada analógica; no se aplica a mantener que no bloquee el juego
  (saltar una escena). La etiqueta «Full Input Remapping» pide remapear por acción. — [AGI, criterios (oficial del consorcio)](https://accessiblegames.com/wp-content/uploads/2025/07/Accessible-Games-Initiative-Tags-and-Criteria_July-2025.pdf)
  [verificado: https://accessiblegames.com/wp-content/uploads/2025/07/Accessible-Games-Initiative-Tags-and-Criteria_July-2025.pdf]
- **Unity (blog):** dejar remapear acciones («saltar», «recoger»), no solo intercambiar dos botones; evitar
  mantener mucho rato, machacar o pulsar varios botones a la vez, y si no se puede, dar una alternativa como
  alternar en vez de mantener. — [Unity, accesibilidad básica (oficial del motor)](https://unity.com/blog/video-game-accessibility-basics)
  [verificado: https://unity.com/blog/video-game-accessibility-basics]
- **Ejemplos de alternar en referentes:** Spider-Man Remastered en PC (balanceo y parkour, con icono);
  Control (escudo, lanzar, apuntar); Dishonored 2 (correr y asomarse); AC1 lo tenía en el juego, y AC2/AC IV
  solo en el archivo de configuración (`HighProfileToggle`, que falla en AC IV). — [Can I Play That](https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/)
  [verificado: https://caniplaythat.com/2022/08/10/marvels-spider-man-remastered-accessibility-review-can-i-play-that/];
  [GameAccess](https://gameaccess.info/control-controls-walkthrough-video/)
  [verificado: https://gameaccess.info/control-controls-walkthrough-video/];
  [Family Gaming Database](https://www.familygamingdatabase.com/accessibility/Dishonored)
  [verificado: https://www.familygamingdatabase.com/accessibility/Dishonored];
  [Steam, AC IV (foro)](https://steamcommunity.com/app/242050/discussions/0/666827315642338195)
  [verificado: https://steamcommunity.com/app/242050/discussions/0/666827315642338195];
  [Quarter To Three (foro)](https://forum.quartertothree.com/t/assassins-creed-2-the-pc-edition/57941?page=3)
  [verificado: https://forum.quartertothree.com/t/assassins-creed-2-the-pc-edition/57941?page=3].
  Retirados: correr «en modo alternar» en Black Flag Resynced y el mantener/alternar del modo escucha de
  TLOU [corregido: https://www.shacknews.com/article/149927/assassins-creed-black-flag-resynced-controls y https://steamcommunity.com/app/1888930/discussions/0/3827537848342654760/ — ninguna de las dos páginas lo dice]
- **Meñique en Shift/Ctrl:** un blog de fabricante recomienda pasar el Ctrl izq. a Bloq Mayús (el meñique
  recorre «unos 2,5 cm» menos) y dice que una configuración «subóptima» llega a un índice de Moore-Garg de
  ~48; esas cifras salen de su propio «modelado de escenarios», no de un estudio publicado. Una guía de
  Genshin llama «tortura ergonómica» al esprint en Shift izq. y propone pasar esquivar a los botones
  laterales. No encontré estudios revisados por pares. — [Attack Shark (blog de fabricante)](https://attackshark.com/blogs/knowledges/software-mapping-health-comfort-gaming?shpxid=a7c271e8-4e19-4de6-b942-61a379b50202)
  [verificado: https://attackshark.com/blogs/knowledges/software-mapping-health-comfort-gaming];
  [Attack Shark, modificadores (blog de fabricante)](https://attackshark.com/blogs/knowledges/ergonomic-multi-modifier-key-layout-macro-strategies?shpxid=599827b8-e7ea-4c78-86b9-4dadadc45253)
  [verificado: https://attackshark.com/blogs/knowledges/ergonomic-multi-modifier-key-layout-macro-strategies];
  [BitTopup, Genshin (guía)](https://news.bittopup.com/news/genshin-impact-pc-controls-best-keybind-setup-guide-2025)
  [verificado: https://news.bittopup.com/news/genshin-impact-pc-controls-best-keybind-setup-guide-2025]
- **Botón lateral, a favor y en contra:** en un hilo de Black Myth: Wukong varios jugadores piden poder
  poner esquivar en el botón 4 del ratón, como hacen en otros juegos (uno dice que le salvó en Ghost of
  Tsushima); otro avisa de que esquivar con el ratón **mueve el ratón** al pulsar y quita precisión. — [Steam, Black Myth: Wukong (foro)](https://steamcommunity.com/app/2358720/discussions/0/4852155975767401877)
  [corregido: https://steamcommunity.com/app/2358720/discussions/0/4852155975767401877 — el hilo no dice que los botones laterales sean «más lentos que las teclas»; dice que mueven el puntero; y es también la fuente a favor]
- **Sekiro:** el cambio que más ayudó a un jugador fue esquivar/correr en un botón lateral del ratón. — [Steam, Sekiro (foro)](https://steamcommunity.com/app/814380/discussions/0/3592212630599012823)
  [corregido: https://steamcommunity.com/app/814380/discussions/0/3592212630599012823 — el hilo no lo dice; dato retirado]

### Inferences

#### Lista 2. Reglas y patrones, con pros y contras (para Mistborn)
1. **Modificador de intención mantenido (AC, Odyssey, Jedi: Survivor).** Shift = perfil alto; cambia el
   sentido de los clics.
   - Pros: dos verbos más sin teclas nuevas; el jugador declara la intención (menos objetivos no
     deseados); se pasa a mando como «mantener botón + gatillo» (Arkham, Unity, Black Flag Resynced).
   - Contras: mantener mucho rato cansa (XAG 107, GAG); choca con correr si correr se alterna; el meñique
     queda ocupado mientras la otra mano apunta.
   - Regla: el modificador solo cambia los **clics del ratón**; Q/E y los botones laterales siguen siendo
     Acero/Hierro puros, para poder empujar un ancla mientras se corre (Shift + W + botón lateral).
2. **Mantener para apuntar y clic para ejecutar (Hitman, Arkham Origins).**
   - Pros: muestra el arco o el objetivo antes de soltar; Hitman además fija el arco a la cabeza.
   - Contras: gasta el clic der., que en Mistborn ya es Hierro.
   - Regla: no usarlo para monedas salvo que el clic der. deje de ser Hierro. Sí sirve **dentro** del
     modo Shift: mantener Shift ya enseña el objetivo de moneda (lámpara, cabeza) antes del clic.
3. **Una tecla contextual con prioridades (Shadow of War con Espacio, Arkham Knight con el disparo
   rápido).**
   - Pros: pocas teclas.
   - Contras: es la fuente principal de quejas de activación accidental (Shadow of War, Arkham Knight).
   - Regla: si una tecla hace dos cosas, que se distingan por **estado del jugador** (en el aire / en
     suelo, metal elegido), no por lo que haya cerca; y enseñar en el HUD qué hará antes de pulsar.
4. **Teclas directas + rueda de respaldo (Dishonored, Arkham Knight).** Rueda en clic central mantenido;
   números 1-0.
   - Pros: rápido en teclado; la rueda se pasa a mando tal cual.
   - Contras: en Mistborn el clic central ya es fijar objetivo y Tab es la rueda de metales.
5. **El mismo modificador cambia según el metal (Jedi Foco; Odyssey 1-4 con ` para cambiar de juego).**
   Ctrl = Foco con Acero/Hierro y = escuchar con Estaño.
   - Pros: una tecla, dos usos que nunca coinciden (solo un metal elegido a la vez).
   - Contras: si se queman varios metales a la vez, hay que decidir quién gana; el HUD debe decirlo.
   - Regla: Ctrl con opción mantener/alternar (como el escudo y el apuntado de Control).
6. **Acordes (dos botones a la vez).** Spider-Man L1 + R1, Sekiro L1 + R1, Jedi LT + RT.
   - Pros: en mando son naturales (dos dedos índices).
   - Contras: en teclado dan quejas (Sekiro, opiniones divididas); las guías piden alternativa (XAG 107,
     GAG, AGI).
   - Regla: todo acorde de mando tiene una tecla sola **remapeable** en teclado (Jedi: Survivor da la tecla
     1, pero no deja remapearla).
7. **Remapeo por acción, mantener/alternar por acción** (XAG 107, AGI, Unity): incluir Shift-perfil alto,
   Ctrl-Foco/escuchar y correr, y que el HUD enseñe la tecla remapeada.

#### Lista 3. Trampas ergonómicas documentadas
- **Meñique en Shift (o Ctrl) mientras se hace otra cosa:** AC2 obligaba a mantener el perfil alto para
  correr todo el rato (foro); Spider-Man pide mantener Shift para balancearse (Can I Play That). La
  solución común es alternar o pasarlo a un botón del pulgar (blogs, hilo de Black Myth), con el coste de
  mover el ratón. Evidencia ergonómica formal: no encontrada.
- **Shift + Ctrl a la vez:** ambos los pulsa el meñique izquierdo; en Mistborn Shift (perfil alto) + Ctrl
  (Foco) sería un acorde de meñique. Inferencia mía, sin fuente directa: evitar que algún verbo pida los
  dos.
- **Demasiados mantenidos a la vez:** W + Shift para esprintar y Shift + Espacio para el salto largo en
  AC III, que a un jugador no le salía; correr + E para bajar rápido en Unity; una guía de Unity propone
  mover parkour abajo a Alt y el perfil alto al clic der. (foro, sin consenso).
- **Activaciones accidentales por tecla sobrecargada:** Shadow of War (correr = escalar en Espacio) y
  Arkham Knight (disparo rápido frente a combo) en foros; Mark of the Ninja (reseña sin verificar).
- **La misma tecla en dos contextos que se mezclan:** perfil alto y cañón giratorio en Black Flag (foro),
  todavía en Shift en Resynced; visión espectral en dos teclas a la vez en Shadow of War (foro).
- **Acordes llevados tal cual al teclado:** Sekiro (mantener clic der. + clic izq., opiniones divididas) y
  el apaño de Arkham Origins (mantener clic der. + números).
- **Mantener sin opción de alternar en el menú:** AC2 y AC IV (foro); las guías piden alternar (XAG 107,
  GAG, AGI).

### Gaps
- XAG 107 no usa numeración tipo 107.x en la página leída: los puntos son pautas sin número.
- No encontré reseñas de accesibilidad (Can I Play That) de los juegos de sigilo de la lista que hablen de
  modificadores mantenidos en teclado.
- No encontré ningún estudio de ergonomía con datos sobre el meñique en juegos; solo blogs de fabricantes
  con modelos propios.

## 4. Qué esquema contextual conviene a Mistborn para Acero, monedas y atraer enemigos

### Takeaway
La propuesta que mejor encaja con lo encontrado es el **modificador de intención de Assassin's Creed**:
Shift = «perfil alto» (corre con WASD; con clic izq. lanza moneda; con clic der. atrae a un enemigo),
mientras Q/E y los botones laterales siguen siendo Acero/Hierro sin modificar. En mando: gatillos =
Acero/Hierro (como empujar RT / atraer LT en Jedi: Survivor), un botón mantenido = perfil alto. Correr
debe poder alternarse, y Ctrl (Foco/escuchar) debe tener mantener/alternar.

### Cited Findings
- Modificador de intención mantenido que cambia el sentido de los botones de manos y de movimiento: AC1
  (clic der.), Unity en mando (RT + A / RT + B) y en PC (Shift + E para bajar), Black Flag Resynced en mando
  (RT/LT + botón). — [GamePressure AC1 (guía)](https://gamepressure.com/assassinscreedpc/controls/z31198)
  [verificado: https://gamepressure.com/assassinscreedpc/controls/z31198];
  [Inquisitr (prensa)](https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/)
  [verificado: https://www.inquisitr.com/how-assassins-creed-unity-improves-parkour-for-ps4-xbox-one-and-pc/];
  [Steam, guía Unity (foro)](https://steamcommunity.com/sharedfiles/filedetails/?id=3680902912)
  [verificado: https://steamcommunity.com/sharedfiles/filedetails/?id=3680902912];
  [Shacknews, Resynced](https://www.shacknews.com/article/149927/assassins-creed-black-flag-resynced-controls)
  [verificado: https://www.shacknews.com/article/149927/assassins-creed-black-flag-resynced-controls];
  Syndicate (Shift) [corregido: https://steamcommunity.com/app/368500/discussions/0/451848855018556738/ — el hilo no da esa tecla; se cambia por Unity]
- Shift + clic izq. como «versión fuerte» del clic: Odyssey. — [Shacknews (prensa/guía)](https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey)
  [verificado: https://www.shacknews.com/article/107665/pc-controls-and-key-bindings-in-assassins-creed-odyssey]
- Shift + clic der. para movimientos especiales en Arkham Asylum y City (según un usuario). — [Steam, Arkham Origins (foro)](https://steamcommunity.com/app/209000/discussions/0/792924952445431006)
  [verificado: https://steamcommunity.com/app/209000/discussions/0/792924952445431006]
- Ctrl como modificador de poderes: Jedi: Survivor (Foco = Ctrl / RB). — [EA ABLE (oficial)](https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller)
  [corregido: https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor/pc/controller — la fuente pasa de Prima (403) a la página oficial de EA]
- En mando, «mantener un botón + otro» para la versión alternativa: Arkham Knight (LT + botón). — [SegmentNext (guía)](https://segmentnext.com/batman-arkham-knight/items/gadgets)
  [corregido: https://segmentnext.com/batman-arkham-knight/items/gadgets — la fuente pasa de la wiki de Fandom (403) a SegmentNext]
- Ofrecer alternar para lo que se mantiene mucho (correr) y evitar acordes obligatorios. — [Microsoft Learn, XAG 107 (oficial)](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107)
  [verificado: https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/107]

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

  El botón de perfil alto en mando podría ser LB mantenido o el clic del stick izq. (L3, que es el esprint
  de Black Flag Resynced); elegir con prueba. Fuente para RT/LT empujar/atraer: Jedi: Survivor (página
  oficial de EA).
- **Regla de prioridad con Shift:** con Shift el clic izq. **solo** apunta a enemigos y lámparas; sin
  Shift, **solo** a anclas. Nunca cambia de categoría según lo que haya cerca. Esto sigue el RT + A / RT + B
  de Unity y el *zip* a pared que Spider-Man sacó del botón compartido «para que su selección no chocara».
- **Correr alternado:** si el jugador elige correr en modo alternar, Shift tocado una vez activa el perfil
  alto y los clics pasan a moneda/atraer enemigo hasta que deje de correr o vuelva a tocar Shift. El HUD
  debe mostrar el modo con un icono fijo, como el de Spider-Man Remastered en PC. Si eso confunde en
  pruebas, separar «correr» y «perfil alto» en dos acciones remapeables con la misma tecla por defecto.
- **Q + E a la vez:** solo si aporta un verbo propio (como el «wrenching pull» de Jedi o el lanzar objetos
  de Spider-Man); en ese caso, tecla propia remapeable en teclado y acorde en mando.
- **Peligro principal:** correr + Acero sobre ancla es un combo de movimiento. Con el esquema de arriba
  se hace con Q o botón lateral mientras se mantiene Shift. Hay que medir en prueba si a los jugadores
  les sale natural o lanzan monedas sin querer al correr y hacer clic.

### Gaps
- No hay datos de prueba con jugadores; todo lo de esta sección es inferencia a partir de los referentes.
- No encontré cómo resuelven AC o Jedi: Survivor el caso «correr + acción de movimiento con el ratón»
  cuando el modificador está alternado; habría que probarlo en Mistborn.
- Para «Shift + clic der. = agarrar/atraer a un enemigo» el precedente más cercano es el Shift + clic der.
  de Arkham Asylum y City para movimientos especiales, que solo afirma un usuario de Steam; no encontré la
  lista oficial de esos juegos.
