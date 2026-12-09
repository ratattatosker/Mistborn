> **Nota de verificación (2026-12-09).** Corregido por `peltre_verificacion.md`, que manda sobre este texto: la fuente de Hitman es de Hitman III; de Elden Ring solo se confirman el máximo de 14 cargas y las semillas 1–5 («4 al inicio (3+1)» no aparece); Resynced: artículo de Ubisoft del 7 de julio de 2026, salida confirmada por PC Gamer el 9 de julio de 2026; el «knockout smash» de Arkham queda sin verificar (fandom, 403).

# Peltre: cómo lo resuelven juegos de éxito

Investigación del 2026-12-09. Solo investigación: no se ha tocado ningún repositorio.
Prioridad del juego: **sigilo > combate > moverse**.

## Leyenda de verificación

- **VERIFICADA**: leí la página (WebFetch) y la cita o el número aparece en ella.
- **SIN VERIFICAR**: la fuente devolvió 403 o 404, o solo la vi en el extracto del buscador, o es un foro sin consenso. No esquivé ningún 403 (fandom.com, primagames.com, trueachievements.com y Konami devolvieron 403). También rechacé usar espejos de fandom.
- **PROPUESTA**: es un número de diseño mío. No viene de ningún juego. Se ajusta probando en Godot.

**Aviso importante.** No encontré ni un solo número de frames ni de segundos publicado para estas cosas: la ventana de contraataque de AC, la duración del estrangulamiento de Dishonored, la duración del derribo de Arkham, la velocidad al arrastrar en Hitman ni el tiempo de beber Estus. Las guías no los publican. Las cifras que el encargo daba por conocidas (por ejemplo, «estrangular ~3 s» en Dishonored) quedan **SIN VERIFICAR**. Si hacen falta, el camino es medirlas en vídeo, fotograma a fotograma.

**Ambigüedad a resolver.** En julio de 2026 salió *Assassin's Creed Black Flag Resynced*, un remake con un combate distinto. Por eso «combate como AC IV Black Flag» puede significar dos cosas: el original de 2013 (contraataque largo y cadenas infinitas) o Resynced (barra de defensa, parada perfecta y cadena de hasta 4). El director tiene que elegir cuál de los dos quiere.

---

## Tabla resumen

| Tema | Juego | Lo esencial | Número | Estado |
|---|---|---|---|---|
| Contraataque | AC IV (2013) | «La ventana de contraataque es absurdamente larga y basta matar a un enemigo para encadenar remates a todos los demás.» | sin cifra | VERIFICADA ([PC Gamer](https://www.pcgamer.com/games/assassins-creed/black-flags-combat-may-have-been-a-total-cakewalk-but-at-least-it-had-its-novelty/)) |
| Contraataque, mejora que pide la crítica | AC IV (2013) | «Bastaba con quitar los remates en cadena infinitos y reducir la ventana de contraataque.» | — | VERIFICADA (misma URL) |
| Cadena | AC IV Resynced | Una parada perfecta abre el remate en cadena: hasta 4 enemigos, según la espada. Brutos y capitanes cortan la cadena; un disparo rápido de pistola rompe su guardia. | hasta 4 | VERIFICADA ([Ubisoft](https://www.ubisoft.com/en-us/game/assassins-creed/news/1A8XkbnvONciecEZm9my1C/assassins-creed-black-flag-resynced-combat-system-breakdown)) |
| Enemigos | AC IV Resynced | Soldado (defensa frágil), ágil (esquiva y para), bruto (ataques imparables, granadas), tirador (en alto), capitán (bloquea, para, dispara), demoledor (trabuco). | 6 tipos | VERIFICADA (Ubisoft) |
| Anti-repetición | AC IV Resynced | Si abusas del combo básico, los enemigos empiezan a bloquear; si repites patadas, esquivan o contraatacan. | — | VERIFICADA (Ubisoft) |
| Romper guardia, desarme, cadena | AC IV (2013) | Romper defensa, contraataque mortal (la forma más segura contra grupos), contraataque con desarme y rachas de muertes; algunos enemigos resisten la racha. | — | SIN VERIFICAR (Prima 403; solo extracto del buscador) |
| Enemigos que no se contraatacan | AC III | Los oficiales y los granaderos resisten el contraataque mortal. El granadero corta las rachas; dos golpes de arma lo tiran al suelo. | 2 golpes | SIN VERIFICAR (Prima, extracto del buscador) |
| Contraataque, origen | AC II | «Es muy difícil, aunque no imposible, morir en combate.» Bloquear es automático; el bucle es bloquear, contraatacar, bloquear. La IA «ridículamente simple» permite la coreografía «uno a uno». | — | VERIFICADA ([Game Developer](https://gamedeveloper.com/design/combat-is-choreography-in-assassin-s-creed-2)) |
| Crítica | Serie AC | El combate es «demasiado fácil»: los enemigos atacan de uno en uno y te limitas a esperar el aviso para contraatacar. | — | SIN VERIFICAR (resumen del buscador de [Kotaku](https://kotaku.com/assassins-creed-needs-to-be-more-difficult-5847009) y [Culture Vultures](https://culturedvultures.com/?p=155210)) |
| Contraataque con hoja oculta | AC Revelations | La espada da una ventana «muy generosa»; la hoja oculta, una «comparativamente diminuta». | — | SIN VERIFICAR (Prima) |
| Perfil alto y bajo | AC 1 a AC IV | Correr, saltar por los tejados y atacar llaman la atención; andar y matar en silencio no. | — | VERIFICADA ([Ubisoft, evolución del sigilo](https://news.ubisoft.com/en-us/article/1hges9IWLOmNAFpiavYmKl/)) |
| Arbustos y silbido | AC III, AC IV | Zonas de acecho con vegetación; silbar para atraer de uno en uno. En AC IV, según Prima, el objetivo muerto dentro de la zona queda escondido automáticamente y los asesinatos pasan inadvertidos salvo que haya enemigos «a pocos metros». | «a pocos metros» | AC III: VERIFICADA (Ubisoft). AC IV: SIN VERIFICAR (Prima) |
| Esconder cuerpos | AC II y AC Unity | En AC II, Ezio puede mover y esconder cuerpos en escondites. En Unity, Arno no puede. | — | VERIFICADA (Ubisoft) |
| Derribo silencioso frente a ruidoso | Arkham City | Pulsar golpear durante el derribo silencioso hace un *knockout smash*: instantáneo, pero ruidoso, y alerta a los cercanos. | sin cifra | SIN VERIFICAR (fandom 403) |
| Miedo de los guardias | Arkham Asylum | Estados: tranquilo; nervioso si ve a Batman o un cuerpo; aterrorizado (se giran 180° y van en parejas). Las gárgolas son «un poco demasiado fuertes». | — | VERIFICADA ([Game Developer](https://gamedeveloper.com/design/batman-arkham-design-analysis-part-1-)) |
| Derribo en el suelo | Arkham Asylum | Durante el derribo en el suelo, el enemigo más cercano siempre ataca y lo cancela. El derribo instantáneo pide combo x8 (mejorable a x5) y no se puede cancelar. | x8 / x5 | VERIFICADA (Game Developer) |
| Derribo invertido | Arkham | El guardia queda colgado gritando, lo que atrae a otros. En Asylum se puede cortar la cuerda con un batarang. | — | SIN VERIFICAR (guías, extracto del buscador) |
| Estrangular | Dishonored 1 y 2 | El letal es más rápido que estrangular. Se puede pasar del estrangulamiento a cargar sin corte. Si te ven estrangulando, atacan. | **sin cifra** (el «~3 s» no se pudo comprobar) | SIN VERIFICAR (Giant Bomb y Prima, extractos) |
| Cargar | Dishonored | Cargando se anda «mucho más lento». El amuleto *Undertaker* da algo más de velocidad. Lanzar cuerpos desde salientes. Los civiles que te ven con un cuerpo gritan. | — | SIN VERIFICAR (foro, fandom 403, Kotaku extracto) |
| Esconder | Hitman III | Armario o contenedor con capacidad de 2 cuerpos. Un cuerpo a la vista alerta a guardias, personal y civiles. Tirar un cuerpo fuera del mapa cuenta como escondido. Que no te vean escondiéndolo. | máx. 2 por contenedor | VERIFICADA ([GamePressure](https://www.gamepressure.com/hitman-iii/bodies-how-to-get-rid-of-them/zee225)) |
| Velocidad al arrastrar | Hitman | Ninguna fuente la publica. | — | SIN VERIFICAR |
| CQC | MGSV | Agarre por detrás para estrangular o matar. El desmayado se despierta «tarde o temprano» y puede dar la alarma. Fulton para sacarlo del mapa. | sin cifra | VERIFICADA ([GamePressure](https://www.gamepressure.com/mgs5thephantompain/ways-to-silently-eliminate-the-enemies/z37b19)) |
| Cuerpo encontrado | MGSV | El guardia que encuentra a un compañero inconsciente avisa por radio y salta la alerta. | — | SIN VERIFICAR (SuperCheats, extracto) |
| Oscuridad | Splinter Cell | Un cuerpo en la oscuridad sigue en riesgo si un guardia lo pisa. Otros guardias despiertan a los inconscientes. Se noquea y se carga con la misma pulsación mantenida (Double Agent). | — | SIN VERIFICAR (GameSpot extracto, fandom 403) |
| Asesinato en cadena | Ghost of Tsushima | Tras un asesinato sigiloso, 2 asesinatos más sobre enemigos «cercanos». El coste y la distancia salen vacíos en la wiki. | +2 | VERIFICADA ([Fextralife](https://ghostoftsushima.wiki.fextralife.com/Chain+Assassination)) |
| Cuerpo encontrado | Ghost of Tsushima | Según una crítica, el campamento entra en frenesí unos 45 s y luego ignora el cuerpo. | ~45 s | SIN VERIFICAR (extracto del buscador) |
| Golpe mortal sigiloso | Sekiro | En la hierba alta eres «prácticamente invisible» y matas al instante con un golpe mortal. Caer desde arriba también mata al instante. | — | VERIFICADA ([PC Gamer](https://www.pcgamer.com/uk/eliminate-your-enemies-with-stealth-in-sekiro-shadows-die-twice/)) |
| Esconder | Styx | Esconder en armarios o cofres, tirar por el borde, ácido que disuelve. | — | SIN VERIFICAR (guía y foro) |
| Claridad | Mark of the Ninja | Luz y oscuridad binarias. El ruido se dibuja como un anillo con su alcance. La IA es transparente: el jugador siempre sabe qué cambió al guardia. No hay medidor para el apuntado; un medidor previo se quitó porque estorbaba. | — | VERIFICADA ([Game Developer](https://gamedeveloper.com/design/-i-mark-of-the-ninja-i-s-five-stealth-design-rules)) |
| Estus | Dark Souls 1 | 5 cargas; cada «avivar» de hoguera suma 5, hasta 20. Cura 300 en +0 y 800 en +7. Se rellena al descansar. | 5→20; 300→800 | VERIFICADA ([wikidot](https://darksouls.wikidot.com/estus-flask)) |
| Estus | Dark Souls 3 | Empiezas con 3 Estus y encuentras 1 Ceniza al principio. Máximo 15 en total. Andre reparte cuántas son de Ceniza. Las esquirlas añaden cargas; los huesos, potencia. Cura 250→600 PV; Ceniza 80→200 PM. Beber es una animación completa y vulnerable. | 15 totales | VERIFICADA ([Estus](https://darksouls3.wiki.fextralife.com/Estus+Flask), [Ceniza](https://darksouls3.wiki.fextralife.com/Ash+Estus+Flask)) |
| Frascos | Elden Ring | Empiezas con 4 (3 rojos y 1 azul, según guías). Máximo 14 en un frasco si el otro tiene 0. El reparto se hace en un lugar de gracia. Semillas: 1, 2, 3, 4 y 5 por tramo (6, 8, 10, 12 y 14). Las cargas nuevas van al rojo por defecto. Cura 250→810. | 4→14 | VERIFICADA el máximo, el reparto y las semillas ([Fextralife](https://eldenring.wiki.fextralife.com/Flask+of+Crimson+Tears)); el inicio 3+1 SIN VERIFICAR |

---

## 1. AC IV Black Flag: qué aprendemos

- **El combate de AC es fácil a propósito.** Su lógica es la fantasía de «uno contra muchos que vienen de uno en uno» (AC II, VERIFICADA). Para un juego de sigilo eso tiene un coste: si el combate es seguro, el sigilo deja de importar. Es la crítica más repetida a la saga (SIN VERIFICAR como consenso formal, pero aparece en Kotaku, PC Gamer y Culture Vultures).
- **El propio dueño de la licencia lo corrigió.** Resynced (2026) quita las cadenas infinitas, limita la cadena a 4 y exige parada perfecta. Añade enemigos que la cortan (bruto, capitán), anti-repetición y una barra de defensa (VERIFICADA). Hasta la crítica que añora el original pide «ventana más corta y sin cadenas infinitas» (VERIFICADA).
- **Integración con el sigilo.** Mismo botón para matar en sigilo y en combate; perfil alto y bajo (correr = ser visto); arbustos con silbido; asesinato doble y aéreo. En Unity se quitó esconder cuerpos (VERIFICADA), así que AC no necesita cuerpos escondibles para funcionar. Nosotros sí los queremos.

## 2. Derribos silenciosos: qué aprendemos

- Todos los juegos ofrecen **dos variantes**: lenta y silenciosa, o rápida y ruidosa. Arkham tiene el derribo silencioso y el *knockout smash*; Dishonored, estrangular o matar. Lo que se paga es **tiempo o ruido**, nunca recurso.
- Si te ven durante el derribo, te atacan (Dishonored, SIN VERIFICAR; Arkham en combate, VERIFICADA).
- La cadena de derribos existe con un tope: Tsushima +2 (VERIFICADA), Resynced hasta 4 (VERIFICADA).

## 3. Cargar y esconder: qué aprendemos

- **El problema real es «cuerpo encontrado = alerta»** (Hitman VERIFICADA; MGSV y Splinter Cell SIN VERIFICAR). Esconder es la respuesta al problema, no un fin en sí.
- **Contenedores con tope de 2** (Hitman, VERIFICADA). Sirve como límite legible.
- **Cargar es lento y no deja correr** (Dishonored, foro, SIN VERIFICAR). Además te delata ante civiles.
- **Los inconscientes se despiertan** o los despiertan (MGSV VERIFICADA; Splinter Cell SIN VERIFICAR). Esto añade presión, pero complica el «sin consecuencias».
- **Mark of the Ninja:** cada regla tiene que leerse en pantalla, con anillos de ruido y estados del guardia visibles (VERIFICADA).

## 4. Estus: qué aprendemos para «cada metal su frasco»

- **Bolsa común que se reparte** (DS3 y Elden Ring, VERIFICADA). Hay un total de cargas y el jugador decide el reparto **solo en un punto de descanso**. Es exactamente el patrón de «Estus de vida y de maná». Con 2 frascos funciona. Con 4 a 8 metales, repartir puede volverse pesado: este es el riesgo.
- **Hay dos ejes de mejora separados:** cuántas cargas (esquirlas, semillas) y cuánto cura cada una (huesos, lágrimas) (VERIFICADA).
- **Beber es vulnerable** (DS3, VERIFICADA como texto, sin duración publicada). Nuestro 1,1 s actual cumple ese papel.

## 5. Poderes «sin coste» de fuerza y velocidad

- Los juegos de sigilo no cobran el poder físico con un recurso ni con un arrastre posterior. Lo cobran con **visibilidad y ruido**: el perfil alto de AC (VERIFICADA), los anillos de ruido de Mark of the Ninja (VERIFICADA). También con **tiempo de exposición**, como la animación del derribo o la de beber.
- **Ya lo tenemos medido:** con Peltre, correr pasa de 7,4 a 11,1 m/s y el ruido de los pasos de 18 a 24 m. Ese ruido ya es el coste. Basta con mantenerlo y dibujarlo en pantalla para sustituir el arrastre sin perder equilibrio.

---

## Qué aprendemos para el Peltre: propuestas numéricas (todas PROPUESTA)

### A. Derribo silencioso (núcleo del Peltre para el sigilo)

| Parámetro | Sin Peltre | Con Peltre | Por qué |
|---|---|---|---|
| Condición | guardia que no te ha detectado, por detrás o desde arriba | igual | AC, Sekiro, Arkham |
| Alcance del aviso | 1,5 m | 2,0 m | a más fuerza, menos precisión exigida |
| Estrangular, no letal | 3,0 s, ruido 2 m | 1,2 s, ruido 2 m | lento frente a rápido, como Dishonored y Arkham |
| Golpe seco, no letal | 0,6 s, ruido 10 m | 0,6 s, ruido 6 m | equivalente al *knockout smash* |
| Derribo aéreo desde ≥ 2,5 m | no | 0,8 s, ruido 4 m | el salto de 3,7 m del Peltre lo habilita |
| Cadena | — | +1 objetivo a ≤ 3 m, máx. 2 en total | tope prudente (Tsushima +2, Resynced 4) |
| Si te ven a mitad | se cancela y salta la alerta | igual | Dishonored, Arkham |

Comprobación: cualquier guardia que tenga **línea de visión** al derribo a ≤ 15 m lo ve, aunque el derribo no haga ruido.

### B. Cargar y esconder

| Parámetro | Valor | Nota |
|---|---|---|
| Sin Peltre | arrastrar a 1,5 m/s, ruido 4 m | posible, pero penoso |
| Con Peltre | a hombros a 3,5 m/s (~75 % del andar sin Peltre de 4,6), **sin correr ni saltar**; ruido igual al andar | el Peltre hace viable la acción, pero no la vuelve gratis |
| Coger y soltar | 0,6 s / 0,3 s | |
| Lanzar (con Peltre) | 5 m; el golpe del cuerpo hace ruido 8 m | el lanzamiento sirve de distracción |
| Escondites | contenedor (máx. 2), oscuridad total, caer al agua o fuera del mapa | Hitman, Splinter Cell |
| Detección del cuerpo | igual que a un jugador quieto, con la misma luz y el mismo cono de visión | Mark of the Ninja: legible |
| Cuerpo encontrado | estado de búsqueda de 45 s en un radio de 20 m; el guardia no vuelve a reaccionar a ese cuerpo | crítica a Tsushima (~45 s, SIN VERIFICAR) |
| Despertar | **no despiertan solos** (versión 1); un guardia que encuentra el cuerpo lo despierta en 5 s | encaja con «sin consecuencias» y aun así da presión |

### C. Combate cuerpo a cuerpo «estilo Black Flag», ajustado al sigilo

- **Ventana de contraataque:** 0,30 s antes del golpe enemigo (aviso visible a 0,6 s). Sin Peltre, 0,20 s. El original era «absurdamente largo»; esto la acorta, como piden la crítica y el propio Resynced.
- **Daño:** el contraataque contra un soldado mata o noquea en 1 golpe solo si llevas Peltre. Sin Peltre, desarma.
- **Cadena:** tras un contraataque con éxito, hasta 2 remates rápidos más, cada uno a ≤ 4 m. Así se evita la cadena infinita del original.
- **Fichas de ataque:** como máximo 2 enemigos atacan a la vez (el «uno a uno» de AC II, pero algo más duro).
- **Enemigos:**
  - Soldado: se puede contraatacar.
  - Bruto: no se contraataca; hay que esquivar o romper la guardia con 2 golpes cargados.
  - Capitán: corta la cadena y para tu combo si lo repites más de 3 veces.
  - Tirador: a distancia, lo resuelve el Acero.

  Todo ello sale de AC III y de Resynced.
- **Romper guardia:** golpe cargado de 0,5 s. Con Peltre, el golpe rompe la guardia de cualquiera salvo del bruto.
- **Regla de diseño:** el combate abierto tiene que costar más que el sigilo. Contra 4 o más enemigos, la salida esperada es huir y volver al sigilo, no barrerlos.

### D. Frascos por metal (Estus)

- **Bolsa común:** **4 cargas al inicio** (3 de Peltre y 1 libre) y **máximo 12**. El reparto entre frascos solo se hace en refugios, que son nuestras hogueras. Es el patrón de Elden Ring y DS3.
- **Frasco de Peltre = Estus de vida:** cura **40 % de la vida máxima** al instante tras beber 1,1 s; mientras bebes andas al 30 % (vulnerable). El resto de frascos rellenan **+50 u** de su metal.
- **Mejoras en dos ejes:** cargas (objeto raro) y potencia (objeto común), como en DS3.
- **Riesgo de UI:** con más de 4 metales, propongo que solo existan **2 o 3 ranuras de frasco activas** (Peltre fijo y 1 o 2 a elegir en el refugio). Así repartir no se vuelve tedioso.
- **Decisión pendiente:**
  1. Si el frasco de Peltre cura, ¿el Peltre encendido sigue curando 60 PV en 5 s gastando ~21 u? Duplicar la curación debilita el frasco. Propongo: **el Peltre encendido deja de curar** y solo da fuerza, aguante y daño ×0,7.
  2. El frasco actual da +45 a todos los metales; con «cada metal su frasco» desaparece.
  3. «Sin consecuencias» choca con el gasto actual de 1 u/s. Propongo **0 u/s mientras andas o estás quieto**, y gasto solo al correr, saltar, derribar o cargar.

### E. Movimiento con Peltre sin arrastre

- **Quitar el arrastre** que aparece tras 20 s corriendo, como pide el director.
- **El coste pasa a ser el ruido:** correr con Peltre = 24 m, frente a 18 m sin Peltre; esto ya está medido. Hay que **dibujar el anillo de ruido** en pantalla (Mark of the Ninja).
- Andar con Peltre (6,0 m/s) debería hacer el **mismo ruido que andar sin Peltre**. Si no, el Peltre estorba al sigilo.
- El salto de 3,7 m habilita los derribos aéreos (punto A).
