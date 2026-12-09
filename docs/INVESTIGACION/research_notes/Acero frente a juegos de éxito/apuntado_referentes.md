# Apuntado de precisión para Acero: qué hacen los referentes (cámara, ralentización, partes, feedback, ayuda, accesibilidad)

Fecha: 2026-12-09. Solo investigación: no se tocó el repositorio.
Se apoya en notas previas que no se repiten aquí: `movimiento_apuntado.md` (§13 accesibilidad, §14 métricas, §15 tabla de modos), `controles_contextuales.md` (teclas de cada referente) y `empujar_o_moneda_referentes.md` (tabla de letalidad por juego: Hitman, Mark of the Ninja, Dishonored, Thief…).

Etiquetas: **[verificado: URL]** = página leída y lo dice. **[sin verificar: motivo]** = no leída o no lo dice. **[nota previa]** = ya verificado en las notas citadas. **[cálculo propio]** = cuenta hecha aquí, no es dato de ningún juego.

---

## 0. El problema en números (cálculo propio)

Supuesto: radio del casco 0,13 m, que da los ~5 px a 1080p del encargo (FOV vertical 60°, cámara 4,2 m detrás, guardia a 20 m). A 720p salen 3,3 px, no 3,6 px; la diferencia viene del radio supuesto.

| Cámara | Distancia | Radio del casco 1080p / 720p | Imán 0,07 de la altura de pantalla abarca | 1 px a 720p equivale a |
|---|---|---|---|---|
| Exploración: FOV 60°, 4,2 m detrás | 10 m | 8,6 / 5,7 px | 1,15 m | 2,3 cm |
| Exploración: FOV 60°, 4,2 m detrás | 20 m | 5,0 / 3,3 px | 1,96 m | 3,9 cm |
| Hombro: FOV 45°, 2,0 m detrás | 20 m | 7,7 / 5,1 px | 1,28 m | 2,5 cm |
| Hombro: FOV 40°, 1,5 m detrás | 20 m | 9,0 / 6,0 px | 1,10 m | 2,2 cm |
| Hombro: FOV 30°, 1,5 m detrás | 10 m | 22,8 / 15,2 px | 0,43 m | 0,9 cm |
| Hombro: FOV 30°, 1,5 m detrás | 20 m | 12,2 / 8,1 px | 0,81 m | 1,6 cm |
| Zoom: FOV 20°, 1,5 m detrás | 20 m | 18,5 / 12,3 px | 0,53 m | 1,1 cm |

Conclusión del cálculo: acercar la cámara y bajar el FOV a la mitad (60° → 30°) multiplica por ~2,4 el tamaño en pantalla del casco a 20 m. Ni así basta un imán de 0,07 de la pantalla: a 20 m sigue abarcando 0,8 m, más que la cabeza entera. **El imán no debe medirse en fracción de pantalla, sino en metros alrededor de la pieza, o escalarse con el FOV.** Halo lo hace así: «al hacer zoom, el ángulo en que se aplica el autoapuntado se reduce» [sin verificar: solo en el resumen del buscador de https://www.halopedia.org/Auto_aim; la página de Aim assist leída no da ese dato].

---

## 1. Modo de apuntado en tercera persona (cámara al hombro)

### Hallazgos
- **Origen del patrón.** Resident Evil 4 (2005) popularizó la cámara al hombro; Gears y Uncharted la tomaron de ahí, según relatos de desarrolladores (Takeuchi, Huxley) — [VGC](https://www.videogameschronicle.com/news/shinji-mikami-says-resident-evil-4s-camera-wasnt-meant-to-be-groundbreaking) [sin verificar: solo resumen del buscador]; [Wikipedia, Third-person shooter](https://en.wikipedia.org/wiki/Third-person_shooter) [sin verificar: solo resumen del buscador].
- **Uncharted, TLOU y RDR2 acercan la cámara al apuntar y la alejan al moverse.** Es la práctica estándar — [Animation Mentor](https://www.animationmentor.com/?p=101654) [sin verificar: solo resumen del buscador].
- **Zelda: Tears of the Kingdom pone la cámara justo detrás de Link, no al hombro.** Así la línea de vuelo de la flecha coincide con la de la mirada; el autor lo interpreta como «claridad antes que impacto cinematográfico» — [verificado: https://80.lv/articles/tears-of-the-kingdom-s-bow-aiming-camera-explained]. No da números.
- **Ghost of Tsushima: el zoom al apuntar el arco es mínimo y la cabeza es pequeña.** Según Red Bull, la precisión es el reto — [Red Bull](https://www.redbull.com/gb-en/ghost-of-tsushima-combat-tips-guide) [sin verificar: WebFetch devolvió la página vacía; solo resumen del buscador].
- **Camera Assist (TLOU2):** «reorienta la cámara automáticamente en la dirección del movimiento»; opciones On, Off, Horizontal o Vertical — [verificado: https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/].
- **Cambio de hombro:** el texto de las páginas leídas no lo documenta. En los tutoriales de aficionados es cambiar el signo del desplazamiento lateral — [Godot SpringArm3D (aficionado)](https://uhiyama-lab.com/en/notes/godot/springarm3d-third-person-camera/) [sin verificar: solo resumen del buscador].
- **Números de cámara (offset, FOV de apuntado, tiempo de transición) de juegos comerciales: no se encontró ninguno publicado.** Las únicas cifras que aparecieron son de aficionados o mods: FOV de apuntado 40–70 (mod de cámara de Fallout 4); FOV 90 → 45 al apuntar y 20 con mira telescópica (proyecto en Unreal); FOV 75 → ~60 al ir al hombro (tutorial de Godot) — [sin verificar: solo resumen del buscador; no son juegos comerciales]. La página de Epic «Six ingredients for a dynamic third person camera» habla de volúmenes de cámara con «tiempo de transición» — [sin verificar: 403].
- **Charla de Insomniac sobre Resistance 3 (GDC 2012):** primero se ajustó la cámara, luego la aceleración y deceleración y, al final, la ayuda al apuntado. Buen apuntado es «equilibrado, firme y con corrección rápida» («con un golpe de stick»). Se probaba cambiar de objetivo, objetivos fuera de pantalla, objetivos en movimiento y apuntar en movimiento. Tenían los controles base 18–19 meses antes de lanzar — [verificado: https://gamedeveloper.com/design/gdc-2012-nailing-the-core-aiming-controls-of-i-resistance-3-i-].
- **Sensibilidad reducida al apuntar:** ningún referente leído publica la proporción. XAG 107 pide que la sensibilidad de cada eje analógico, ratón incluido, se pueda ajustar en al menos ±50 % del valor por defecto — [verificado: https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107].

### Inferencias para Mistborn
- Un modo «Apuntar Acero» con cámara al hombro y FOV vertical de 30–40° es lo mínimo para que el casco pase de ~3 px a 6–8 px de radio a 720p (tabla §0). Con 20° llega a 12 px, pero el sigilo pierde visión periférica.
- No hay valores comerciales que copiar. Hay que exponerlos como parámetros (offset lateral, distancia, FOV, tiempo de mezcla) y ajustarlos en pruebas. Un punto de partida razonable, sin fuente: transición de 0,15–0,25 s y sensibilidad de apuntado igual a 0,5–0,7 × FOV_apuntado / FOV_normal.

---

## 2. Ralentización al apuntar

| Juego | Qué se ralentiza / cuánto | Cuánto dura | Coste | ¿Se aplica en sigilo? | Fuente |
|---|---|---|---|---|---|
| **Mark of the Ninja** | Tiempo **parado** al usar objetos o dardos (lo da el tatuaje); la Senda del Poder lo quita | Mientras apuntas | Nada; el traje que lo quita compensa con otras ventajas | Sí; la IA queda congelada | [nota previa: empujar_o_moneda_referentes.md, honestgamers]; la vista previa del ruido al apuntar [verificado: https://www.pcgamer.com/review/mark-of-the-ninja-review/ — «ver las ondas de sonido por adelantado al apuntar herramientas»]; la Senda del Poder [sin verificar: TV Tropes 403] |
| **Horizon Zero Dawn** (Concentración) | Ralentiza el tiempo al apuntar el arco; un indicador se vacía junto a la retícula | Máximo 12 s con Concentración+ (que suma 6 s ⇒ base implícita de 6 s); más duración = más recarga | Indicador propio | No consta | [verificado: https://horizonzerodawn.wiki.fextralife.com/Concentration]; cuánto ralentiza: [sin verificar: ninguna fuente lo da] |
| **Horizon Forbidden West** | Opción de alargar la Concentración; **Concentración automática** si queda indicador; ajuste de cuánto se ralentiza el juego con la rueda de armas | — | — | — | [verificado: https://blog.playstation.com/2022/02/10/accessibility-features-in-horizon-forbidden-west/] (sin cifras) |
| **Ghost of Tsushima** (Concentración) | «Ralentiza brevemente el tiempo al apuntar para mejorar la precisión»; R3 mientras se apunta; 1 punto de técnica | La armadura de Tadayori añade 2 s y devuelve el 50 % del indicador con cada tiro a la cabeza | Indicador | No consta | Descripción y coste [verificado: https://ghostoftsushima.wiki.fextralife.com/Concentration]; Tadayori [sin verificar: solo resumen del buscador de GamerGuides] |
| **Zelda BotW / TotK** | Sacar el arco en el aire (salto o planeo) ralentiza el tiempo | Hasta agotar la resistencia; disparos ilimitados mientras dure | **Resistencia** | Sí (los enemigos también van lentos) | «Mientras planeas, equipa el arco y ralentizará el tiempo»; la duración depende de la resistencia [verificado: https://www.gamerguides.com/the-legend-of-zelda-breath-of-the-wild/guide/the-basics/controls/combat-controls]; TotK: de pie, siempre a velocidad normal [sin verificar: Prima 403] |
| **Red Dead Redemption 2** (Dead Eye) | «El tiempo pasa más despacio y el héroe recibe menos daño»; se marcan objetivos con R1/RB | 10 niveles de indicador que alargan la duración (8 por experiencia, 2 por equipo) | Indicador que se consume | — | Lentitud y marcas [verificado: https://shacknews.com/article/108143/combat-guide-weapons-stealth-melee-and-dead-eye-red-dead-redemption-2]; rangos y niveles [verificado: https://www.shacknews.com/article/114815/how-to-upgrade-dead-eye-in-red-dead-redemption-2] |
| **Max Payne 3** (tiempo bala) | Indicador finito que se recarga al matar y poco a poco | — | Indicador | No aplica | [sin verificar: el soporte de Rockstar dio 503] |
| **Fallout 4** (VATS) | Pasa de congelar (F3/NV) a **cámara muy lenta**: «verás cambiar los porcentajes porque la persona se mueve detrás de una pared» | Mientras se elige | Puntos de acción | Sí | [verificado: https://www.gamesradar.com/fallout-4-vats-info/ — cita de Todd Howard] |
| **MGSV** (Modo Reflejo) | Cámara lenta **al ser descubierto**: la vista salta al guardia que te vio y, si lo neutralizas a tiempo con arma silenciosa, no hay alerta | «Muchísimo tiempo» (sin cifra) | Nada; se puede desactivar en opciones | Es el colchón de sigilo | [verificado: https://www.pcgamer.com/metal-gear-solids-failure-spectrum/]; que se puede desactivar [verificado: https://www.metalgearinformer.com/metal-gear-solid-v-slow-motion-mechanic-can-be-switched-off/] |
| **Sniper Elite 3** (Pulmón vacío) | Contener la respiración **muestra el punto de impacto**; solo con ≤ 80 lpm (agachado o tumbado < 65, corriendo > 90) | Breve | Ritmo cardiaco | Sí | [verificado: https://digitaltrends.com/gaming/sniper-elite-3-guide] (no dice que ralentice el tiempo) |
| **Dishonored** (Doblar el tiempo) | Ralentiza o para el tiempo | — | Maná | Sí | [sin verificar: no se leyó la fuente; la wiki da 403] |
| **TLOU2** (accesibilidad) | «Reduce la velocidad del juego»: Off, Al apuntar, Alternar | Sin límite | Ninguno | Sí | [verificado: https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/] |
| **Star Wars Jedi: Survivor** (accesibilidad) | Modo lento con deslizador de velocidad; opción de activarlo solo al entrar en combate | — | — | — | [verificado: https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor] |
| **Ratchet & Clank: Rift Apart / Spider-Man 2** (accesibilidad) | Velocidad del juego 70 / 50 / 30 % en un botón | Hasta volver a pulsar | Ninguno | — | [verificado: https://sonyinteractive.com/en/news/blog/inside-the-accessibility-features-of-ratchet-clank-rift-apart/]; Spider-Man 2 [nota previa] |

### Inferencias
- Hay dos familias. (a) **Recurso de juego**: Horizon y Ghost con indicador de 6–12 s, BotW con resistencia, RDR2 con indicador por niveles. (b) **Accesibilidad sin coste**: TLOU2 «al apuntar», velocidad del juego al 70/50/30 % de Insomniac. Mark of the Ninja es el único juego de sigilo en que **parar el tiempo es la norma**, y lo convierte en decisión de construcción del personaje (la Senda del Poder lo quita).
- Para Mistborn, encaja bien que el **Foco** (Peltre/Estaño, o el mismo Acero) ralentice al apuntar con un indicador de ~6 s, y que la accesibilidad ofrezca «ralentizar al apuntar» sin coste, como TLOU2. MGSV enseña que la cámara lenta también sirve de **colchón de sigilo** (el Modo Reflejo) y que debe poder desactivarse.

---

## 3. Elegir partes del cuerpo u objetos pequeños

- **Horizon Zero Dawn: el Foco resalta las piezas que se pueden arrancar.** «Los componentes naranjas brillantes son las partes funcionales y desmontables» — [verificado: https://www.digitaltrends.com/gaming/horizon-zero-dawn-beginners-guide/]. Shacknews: máquinas en azul y componentes vulnerables en «amarillo brillante contrastado»; las flechas Tearblast arrancan varios componentes de un tiro; un arma arrancada se puede recoger y usar como arma pesada — [verificado: https://www.shacknews.com/article/99122/horizon-zero-dawn---how-to-exploit-machine-weaknesses]. Las dos fuentes no coinciden en el color.
  - Detalle clave para Acero: en Forbidden West, la ayuda al apuntado, «incluso en su nivel más fuerte, solo sigue a un enemigo cuando el Foco de Aloy está activo», y Can I Play That la juzga «en gran parte ineficaz» — [verificado: https://caniplaythat.com/2022/03/31/horizon-forbidden-west-review/].
- **RDR2 Dead Eye**, rangos: 1 marca automática; 2 marcar varios a mano; 3 seguir en Dead Eye tras disparar; **4 resalta los puntos letales; 5 resalta los críticos** — [verificado: https://www.shacknews.com/article/114815/how-to-upgrade-dead-eye-in-red-dead-redemption-2]. Es una progresión de «qué se ve» muy aprovechable (Estaño → ver piezas).
- **Fallout (VATS):** el porcentaje de acierto por parte depende de la distancia, de lo visible que esté la parte y de la habilidad — [sin verificar: solo resumen del buscador; Fandom y UESP dan 403]. En Fallout 4 los porcentajes **cambian en vivo** mientras el objetivo se mueve en cámara lenta — [verificado: https://www.gamesradar.com/fallout-4-vats-info/].
- **TLOU2, Lock-On Aim:** «apunta al centro del cuerpo por defecto; usa el stick derecho para apuntar a la cabeza o a las piernas» — [verificado: https://www.naughtydog.com/blog/THE_LAST_OF_US_PART_II_ACCESSIBILITY_FEATURES_DETAILED]. Es el patrón que más se parece a «fijar al guardia y luego ciclar la pieza».
- **Ghost of Tsushima, Aim Assist:** encaja la mira en el enemigo y se puede mover el stick para ir a la cabeza — [verificado: https://pushsquare.com/guides/ghost-of-tsushima-all-accessibility-options]. Que apunte al estómago por defecto: [sin verificar: Gamepur/TheGamer, solo resumen del buscador].
- **MGSV:** se pueden quitar cascos a tiros para rematar con un tiro a la cabeza — [sin verificar: Giant Bomb 403]. Quiet quita siempre el casco primero — [sin verificar: TV Tropes, solo resumen]. En Peace Walker, quitar el casco alerta al guardia — [sin verificar: entrada cortada en el resumen].
- **Hitman:** que el objeto lanzado mate o deje KO depende del objeto, no de la zona [nota previa]. **Todos los objetos lanzados se curvan hacia el objetivo fijado**: «me informan de que todos los objetos lanzados hacen esto» (el «maletín teledirigido») — [verificado: https://www.pcgamer.com/hitman-2-homing-briefcase/]. Un jugador del foro dice que las monedas **no** fijan objetivo; los objetos que sí lo fijan son los pensados para golpear — [verificado: https://www.hitmanforum.com/t/food-contracts-in-hitman-iii/11231 (testimonio de jugador sobre un fallo)]. Que aparezca un círculo blanco al fijar y que mover mucho el stick lo suelte: [sin verificar: Attack of the Fanboy 403].
- **Sniper Elite:** cámara de rayos X que sigue la bala y muestra huesos y órganos; desde la 4, también en trampas y cuerpo a cuerpo — [sin verificar: solo resumen del buscador]. Pulmón vacío muestra el punto de impacto [verificado: Digital Trends, arriba].
- **Dead Space, desmembramiento estratégico:** la cortadora de plasma dispara una línea que se gira 90° con el disparo secundario; la mira láser ayuda a la precisión — [sin verificar: Giant Bomb 403; GamesRadar vacío].
- **Arkham:** batarang rápido (tocar el gatillo) frente a apuntado (mantener gatillo izquierdo y disparar con el derecho); en Arkham Knight, mejoras para fijar 2–3 objetivos antes de lanzar — [sin verificar: StrategyWiki/Prima, solo resumen]. Ninguna fuente dice que apuntar el batarang ralentice el tiempo.

### Inferencias
- El patrón que mejor resuelve «elegir pieza» sin exigir precisión de píxel es **fijar al guardia y luego ciclar o deslizar a la pieza** (TLOU2 cabeza/piernas, Ghost «stick para la cabeza», AoT2 [nota previa]), más **resaltar las piezas con el sentido** (Foco de Horizon, rangos 4–5 de Dead Eye).
- El Hitman «teledirigido» es el modelo para la **moneda no letal**: una vez fijado el blanco, el proyectil corrige su trayectoria. Para la moneda letal a la cabeza, lo contrario: sin curvado, o con el curvado solo hacia la zona que muestra la etiqueta.

---

## 4. Feedback antes de disparar

| Juego | Qué ves antes de soltar | Fuente |
|---|---|---|
| Hitman | Arco de trayectoria y punto de caída al mantener el gatillo izquierdo con una moneda; el inventario dice si el lanzamiento es letal o no | Arco: [sin verificar: Twinfinite, solo resumen]. Etiqueta letal o no letal en el inventario: [sin verificar: Attack of the Fanboy 403] |
| TLOU2 | Lanzables con **Arc-Throw Lock-On** (On/Off) y fuerza 1–10 | [verificado: https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/] |
| Mark of the Ninja | Círculo de ruido visible **mientras apuntas** | [verificado: https://www.pcgamer.com/review/mark-of-the-ninja-review/] |
| AC Valhalla (arco depredador) | La retícula pasa de blanco a rojo con el tiro alineado | [sin verificar: foro de Steam, solo resumen]; tres niveles de ayuda para el arco [verificado: https://news.ubisoft.com/en-us/article/5Rys9UeXZh9bAjnHBZN4pC/assassins-creed-valhalla-bringing-accessibility-to-a-viking-epic] |
| Halo | Retícula roja = autoapuntado activo y dentro del alcance | [verificado: https://www.halopedia.org/Aim_assist] |
| Sniper Elite 3 | Marcador del punto de impacto al vaciar el pulmón | [verificado: https://digitaltrends.com/gaming/sniper-elite-3-guide] |
| Fallout 4 | Porcentaje por parte que cambia en vivo | [verificado: https://www.gamesradar.com/fallout-4-vats-info/] |
| Horizon | Piezas desmontables resaltadas en naranja o amarillo con el Foco | [verificado: Digital Trends y Shacknews, §3] |
| RDR2 | Puntos letales y críticos resaltados (rangos 4–5); marcas X rojas | [verificado: Shacknews, §3] |
| Jedi Survivor | Colores configurables para «Force Target» y «Force Target Blocked» | [sin verificar: solo resumen del buscador; la página general no lo menciona] |
| Dishonored 2 | Círculo giratorio del tamaño del objeto al fijarlo con Alcance | [nota previa] |
| Sekiro | Icono de estado del punto de gancho | [nota previa] |

Inferencia: el estándar es **retícula con estado** (blanco → rojo o «fijado») más una **vista previa de la consecuencia** (arco, ruido, punto de impacto, porcentaje). Para Mistborn: silueta de la pieza elegida + etiqueta «LETAL / KO / RUIDO» (ya propuesta en el anexo de 01_ACERO) + círculo de ruido al estilo Mark of the Ninja.

---

## 5. Ayuda al apuntado

### Vocabulario documentado
- **Fricción / slowdown:** «tendencia de la sensibilidad a bajar cuando la retícula pasa sobre un objetivo»; **solo con mando** — [verificado: https://d2.destinygamewiki.com/wiki/Aim_Assistance].
- **Magnetismo de la retícula:** también **solo con mando** (Destiny, misma fuente). En Halo, el «magnetismo» se usa «exclusivamente con mando»: baja el giro dentro de un radio y empuja un poco la retícula para seguir a enemigos en movimiento — [verificado: https://www.halopedia.org/Aim_assist].
- **Magnetismo de bala / autoapuntado:** desvía el disparo hacia el objetivo cercano a la retícula; tiene un **cono** y un **alcance** («red reticle range»). En Destiny no se marca como «solo mando» — [verificado: d2.destinygamewiki y halopedia, arriba]. Que el ratón tenga valores mayores en Destiny es un testimonio de foro [sin verificar].
- **Snap / encaje:** Ghost of Tsushima «encaja la mira en enemigos» al apuntar el arco [verificado: Push Square, §3]. «Zoom snapping» = fuerza invisible que lleva la retícula del mando a la cabeza o el cuerpo — [verificado: https://en.wikipedia.org/wiki/Aim_assist]. Wikipedia: por defecto no se aplica al ratón.
- **Charla de GDC:** Nick Weihs (Insomniac), «Techniques for Building Aim Assist in Console Shooters» (GDC 2013, Resistance 3): aceleración, zonas muertas, **magnetismo, centrado y fricción** — [verificado: https://www.gdcvault.com/play/1017942/Techniques-for-Building-Aim-Assist (solo el resumen; el vídeo no se vio, así que no hay valores)].
- **Rift Apart:** Aim Assist «ajusta la velocidad de la cámara y la retícula para mantener el objetivo en el centro» (Default/Strong); Auto Aim gira la cámara hacia el enemigo más cercano al disparar — [sin verificar: soporte de Insomniac 403; GameSpot 403; solo resumen del buscador].
- **Apex Legends (Respawn), único número oficial encontrado:** en la temporada 22, la fuerza del aim assist con mando en salas de PC bajó un **25 %** (18 % o 22 % para consolas en juego cruzado). «La ayuda al apuntado nunca se quitará porque es una función de accesibilidad crítica» — [verificado: https://www.pcgamesn.com/apex-legends/aim-assist-nerf-season-22]. El valor absoluto 0,4 → 0,3 es una aproximación de Beebom [sin verificar].
- Ningún estudio publica **grados ni radios** de fricción o magnetismo en las fuentes leídas.

### Inferencias para Mistborn
- Con **ratón**, el consenso es **no** poner fricción ni magnetismo de retícula (Destiny, Halo y Wikipedia los limitan al mando). La ayuda que se da con ratón es del lado del **resultado** (magnetismo de bala o «curvado» al estilo Hitman). Acero puede hacer lo mismo: la retícula del ratón es libre y la **elección de pieza** usa histéresis y radio en metros (§0).
- Con **mando**: fricción al pasar sobre una pieza + encaje a la pieza más cercana al centro al entrar en apuntado (Ghost/TLOU2) + stick para ciclar de pieza. Fuerza en un deslizador de 1 a 10 (TLOU2).

---

## 6. Accesibilidad

- **TLOU2:** Lock-On Aim (Off / On / Auto-Target; fuerza 1–10); Arc-Throw Lock-On (On/Off; fuerza 1–10); Slow Motion (Off / Al apuntar / Alternar); modo de apuntado **Mantener (por defecto) o Alternar**; Camera Assist; Enhanced Listen Mode con alcance de 10–30 m y tiempo de 1–5 s; High Contrast Display con 3 ajustes — [verificado: https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/]. El fijado de objetivo y la ayuda de cámara vienen de Uncharted 4 — [verificado: https://www.naughtydog.com/blog/THE_LAST_OF_US_PART_II_ACCESSIBILITY_FEATURES_DETAILED].
- **Uncharted 4:** apuntado de pulsar en vez de mantener, fijado de objetivo y cámara asistida — [sin verificar: gameaccessibilityguidelines.com y Family Gaming Database (403), solo resumen del buscador].
- **Ghost of Tsushima:** 8 opciones, entre ellas Aim Assist, Toggle Button Holds y Projectile Indicator — [verificado: https://pushsquare.com/guides/ghost-of-tsushima-all-accessibility-options].
- **AC Valhalla:** 3 niveles de ayuda para el arco; «Aim toggle»; duración de mantener para interactuar ajustable entre **100 y 1000 ms** — [verificado: https://news.ubisoft.com/en-us/article/5Rys9UeXZh9bAjnHBZN4pC/assassins-creed-valhalla-bringing-accessibility-to-a-viking-epic].
- **Rift Apart:** Mantener o Alternar para apuntar, rueda de armas y balanceo; velocidad 70/50/30 %; sombreadores de alto contraste (héroe, aliados, enemigos, interactuables, peligros, coleccionables; 10 colores) — [verificado: https://sonyinteractive.com/en/news/blog/inside-the-accessibility-features-of-ratchet-clank-rift-apart/].
- **Jedi Survivor:** cambio automático de objetivo (Off / Solo visibles / Siempre); fijado automático en combate; mantener Atraer con una sola pulsación; modo lento con deslizador — [verificado: https://www.ea.com/able/resources/star-wars/star-wars-jedi-survivor].
- **Horizon Forbidden West:** Aim Assist; duración de la Concentración; Concentración automática; ralentización de la rueda de armas — [verificado: blog de PlayStation, §2]. Crítica: la ayuda solo funciona con el Foco y es «en gran parte ineficaz» [verificado: Can I Play That, §3].
- **Control:** Assist Mode con mejoras de la ayuda al apuntado [sin verificar: Kotaku/Syfy, solo resumen]. **Control Resonant:** «Enhanced Aim Assist» y «Aim Snapping» [sin verificar: solo resumen].
- **Spider-Man (Miles Morales / 2):** «Enhanced Auto Aim» para encajar en objetivos en modo apuntar; apuntado de Alternar o Mantener — [sin verificar: soporte de Insomniac 403; GameSpot 403].
- **XAG 107 (Microsoft):** evitar mantener pulsado mucho tiempo (2–3 s o más) y las pulsaciones simultáneas; ofrecer alternar o «auto»; permitir **controlar la velocidad del juego**; sensibilidad de cada entrada analógica, ratón incluido, ajustable en al menos ±50 %; remapear **acciones**, no solo botones; que la acción se ejecute al **soltar** y se pueda cancelar apartando el puntero (con la salvedad de que disparar puede ir al pulsar) — [verificado: https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/107].

Inferencia: la regla de XAG «se ejecuta al soltar y se cancela apartándose» encaja con el anexo de 01_ACERO (cancelar sin coste antes de soltar). La moneda letal debería salir al **soltar** y cancelarse con clic derecho o apartando la mira.

---

## 7. Tabla final de números

| Parámetro | Valor | Juego | Estado |
|---|---|---|---|
| FOV vertical al apuntar (comercial) | **No publicado** | — | Hueco |
| FOV al apuntar (aficionados) | 40–70; 90 → 45 (→ 20 con mira); 75 → 60 | Mod de Fallout 4 / proyecto Unreal / tutorial Godot | sin verificar |
| Offset al hombro / distancia | No publicado | — | Hueco |
| Tiempo de transición al apuntar | No publicado | — | Hueco |
| Cámara del arco | Justo detrás, no al hombro | TotK | verificado |
| Concentración, duración | Base implícita 6 s; 12 s con mejora; más recarga | Horizon ZD | verificado |
| Concentración, extra | +2 s y 50 % del indicador por tiro a la cabeza | Ghost (Tadayori) | sin verificar |
| Ralentización en el aire | Hasta agotar la resistencia; disparos ilimitados | BotW | verificado |
| Dead Eye | 10 niveles de duración; 5 rangos (4 = letales, 5 = críticos) | RDR2 | verificado |
| VATS | Pasa de congelar a cámara «muy, muy lenta» | Fallout 4 | verificado |
| Modo Reflejo | Cámara lenta al ser descubierto; se puede desactivar | MGSV | verificado |
| Pulmón vacío | ≤ 80 lpm; < 65 agachado; > 90 corriendo | Sniper Elite 3 | verificado |
| Velocidad del juego (accesibilidad) | 70 / 50 / 30 % | Rift Apart, Spider-Man 2 | verificado |
| Ralentizar al apuntar (accesibilidad) | Off / Al apuntar / Alternar | TLOU2 | verificado |
| Fuerza del fijado / Arc-Throw | Deslizador 1–10 | TLOU2 | verificado |
| Fijar y elegir parte | Centro del cuerpo + stick a cabeza o piernas | TLOU2 | verificado |
| Alcance / tiempo del escaneo | 10–30 m / 1–5 s | TLOU2 Enhanced Listen | verificado |
| Mantener para interactuar | 100–1000 ms ajustable | AC Valhalla | verificado |
| Sensibilidad ajustable | ≥ ±50 % del valor por defecto | XAG 107 | verificado |
| Mantener pulsado «largo» | 2–3 s o más (evitar) | XAG 107 | verificado |
| Fuerza del aim assist | −25 % con mando en PC (−18 / −22 % para consola en cruzado) | Apex T22 | verificado |
| Fricción / magnetismo de retícula | Solo mando | Destiny, Halo | verificado |
| Grados / radio del imán | **No publicado** | — | Hueco |
| Casco a 20 m, 720p (FOV 60 / 40 / 30 / 20) | 3,3 / 6,0 / 8,1 / 12,3 px de radio | Mistborn | cálculo propio |
| Imán 0,07 de pantalla a 20 m (FOV 60 / 30) | 1,96 m / 0,81 m | Mistborn | cálculo propio |

---

## 8. Sin verificar (resumen)

- Cifras de cámara de Uncharted, TLOU, Gears, Control, Hitman y AC (offset, FOV, transición): no se encontraron publicadas. La página de Epic sobre la cámara dio 403.
- Valores de la charla de Weihs (GDC 2013): solo se leyó el resumen.
- Cuánto ralentiza (en %) la Concentración de Horizon o Ghost; duración del Modo Reflejo de MGSV; tiempo bala de Max Payne (Rockstar dio 503); Doblar el tiempo de Dishonored.
- Hitman: círculo blanco al fijar y etiqueta letal o no letal en el inventario (Attack of the Fanboy 403); arco de la moneda (Twinfinite, solo resumen).
- MGSV, cascos (Giant Bomb y TV Tropes 403). Dead Space (Giant Bomb 403). Arkham (StrategyWiki). VATS por partes (Fandom/UESP 403).
- Rift Apart y Spider-Man, Aim Assist / Auto Aim (soporte de Insomniac y GameSpot 403). Control y Control Resonant (solo resumen).
- Uncharted 4, opciones (Family Gaming Database 403).
- Que el magnetismo de bala de Destiny sea mayor con ratón (foro). Apex 0,4 → 0,3 (Beebom).
- Mark of the Ninja: la Senda del Poder quita la parada de tiempo (TV Tropes 403).
