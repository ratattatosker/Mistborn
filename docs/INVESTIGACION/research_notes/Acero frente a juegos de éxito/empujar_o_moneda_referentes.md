# Referentes: «empujar lo apuntado» frente a «lanzar un proyectil», y letal / no letal / distracción

Fecha: 2026-12-09. Solo investigación; no se ha tocado el código del repo.
Amplía las notas de `docs/INVESTIGACION/research_notes/Acero frente a juegos de éxito/`
(`controles_contextuales.md`, `empujar_enemigos_proyectiles.md`, `sigilo_proyectiles.md`). No se repite lo
que ya está verificado allí: se cita como «[nota previa: archivo, sección]».

Marcas: [verificado: URL] = página leída en esta sesión y lo dice. [nota previa] = verificado en las notas
anteriores. [sin verificar: motivo] = no se pudo leer o solo aparece en resúmenes del buscador.

---

## 1. Tabla por juego

| Juego | Entrada | Cómo se elige qué pasa | Letal / no letal / distracción | Si lo apuntado es ambiguo o no hay nada | Fuente |
|---|---|---|---|---|---|
| **Half-Life 2** (pistola de gravedad) | Clic izq. = golpe (*punt*); clic der. = agarrar / soltar | Dos botones, dos verbos. El clic izq. lanza lo que tienes agarrado o golpea lo que haya delante | No hay letalidad propia: el daño depende del objeto (masa) | **Sin objetivo válido, el clic izq. no hace nada**: `DryFire()` reproduce la animación y el sonido de «vacío» (`WeaponSound( EMPTY )`). Golpe: traza de caja de 8×8×8 y luego línea; alcance `physcannon_tracelength` = 250 unidades (≈ 6,35 m si 1 unidad ≈ 1 pulgada). Cono de agarre `physcannon_cone` 0,97 (≈ 14°); cono de golpe `physcannon_punt_cone` 0,997 (≈ 4,4°), pero el cono de golpe **solo se usa en los episodios** | [verificado: https://raw.githubusercontent.com/ValveSoftware/source-sdk-2013/master/src/game/server/hl2/weapon_physcannon.cpp]; el agarre secundario no coge a la mayoría de enemigos salvo supercargada [verificado: https://www.combineoverwiki.net/wiki/Gravity_Gun] |
| **Control** (Lanzar) | Una tecla (E en PC; RB mantenido en mando; opción de alternar) | El juego elige el objeto | Solo daño; no hay versión no letal | **Sin objetivo, arranca un trozo de hormigón** del suelo, pared o pilar: nunca falla. No exige puntería fina | [nota previa: empujar_enemigos_proyectiles.md §3 y controles_contextuales.md §2]. Cómo ordena candidatos: [sin verificar: ninguna página leída lo explica; la de PC Gamer llega cortada a WebFetch] |
| **Psychonauts 2** (PSI-Blast frente a Telequinesis) | **Poderes distintos en ranuras distintas** (el jugador los asigna a gatillos o teclas) | Cada verbo tiene su propia búsqueda de objetivo, con condiciones y pesos. La de TK pesa más la **cercanía** que el centro de pantalla; el PSI-Blast cargado, al revés: más peso al **recuadro de pantalla** | Sin letalidad que elegir | Gana el candidato de mayor puntuación. Hay condiciones «blandas» que bajan la nota sin descartar: el Clon de Raz queda muy relegado porque los jugadores lo agarraban sin querer en combate. Los objetos de misión llevan prioridad altísima. Qué pasa sin candidato: no lo dice | [verificado: https://www.doublefine.com/news/devin-target-search]; ranuras asignables [sin verificar: Twinfinite/Gamepur rechazan o no se leyeron] |
| **Star Wars Jedi: Fallen Order / Survivor** | Empujar = 2 / RT; Atraer = 3 / LT; lanzar el sable = **mantener Parar (clic der. / LB) + Ataque especial (F / Y)** | Empujar y lanzar el sable son entradas distintas; lanzar el sable es un acorde | Todo es combate | Para lanzar, Prima recomienda tener fijado al enemigo | Empujar/Atraer/Parar/Especial: [verificado: https://shacknews.com/article/135288/star-wars-jedi-survivor-controls] y [nota previa: controles_contextuales.md §2]. El acorde del lanzamiento: [sin verificar: Twinfinite y Prima rechazan peticiones automáticas; GameSkinny da otra tecla] |
| **Dishonored 2** (Alcance / Far Reach de Emily) | Un solo poder en la mano izq. | **Contextual por lo apuntado**: superficie = te lleva; objeto = te lo trae (mejora); enemigo = lo atrae (mejora) | Atraer al enemigo deja elegir después matarlo o dejarlo inconsciente | Un jugador intenta coger una runa y «todo el rato me llevaba hacia ella»; respuesta: hay que fijar el objeto, que muestra **un círculo giratorio del tamaño del objeto** | [verificado: https://steamcommunity.com/app/403640/discussions/0/217691032432992230/?ctp=3]; mejoras: [verificado: https://www.gameinformer.com/b/features/archive/2016/05/09/breaking-down-the-new-and-enhanced-powers-of-dishonored-2.aspx]. «Con las mejoras tiende a engancharse a objetos y personas en vez de a la superficie»: [sin verificar: solo en la wiki de Fandom] |
| **Dishonored 1** (ballesta) | Mismo gatillo; munición elegida antes | **Tipo de munición** elegido en la rueda (clic central mantenido), atajos o rueda del ratón | Dardo somnífero = no letal; virote / incendiario = letal | No aplica: lo decide la munición, no el blanco | [verificado: https://www.gog.com/forum/dishonored_series/how_to_change_the_bolt_types_used_in_the_crossbow]; teclas: [nota previa: controles_contextuales.md §2, manual de Steam]. «Único ataque no letal a distancia»: [sin verificar: Fandom] |
| **Deus Ex: Mankind Divided** (y Human Revolution) | Un botón de derribo | **Tocar = no letal; mantener = letal** | Las dos, en el mismo botón | Por omisión (pulsación corta) sale lo no letal | PS4: «Takedown (Non Lethal): Circle (Press)», «Takedown (Lethal): Circle (Hold)» [verificado: https://www.gamerguides.com/deus-ex-mankind-divided/guide/introduction/controls]. Human Revolution igual [sin verificar: StrategyWiki da 403] |
| **Splinter Cell: Blacklist** | Un botón de cuerpo a cuerpo / interactuar | **Acción propia «Toggle knock down/stab»** (alternar derribar / apuñalar) | Modo persistente letal o no letal; el avance dice que los artilugios «se ajustan» al estilo elegido | No depende del blanco | [verificado: https://www.gamepressure.com/tomclancyssplintercellblacklist/pc/zf53cd] (la tecla no está en el texto); [verificado: https://digitaltrends.com/gaming/splinter-cell-blacklist-hands-on-preview-working-title] (avance, no versión final) |
| **Hitman (2016–3)** | Apuntar con clic der., lanzar con clic izq. el objeto que llevas | **El objeto elegido decide**: cortante = mata; contundente = deja inconsciente; la moneda = distracción | Letalidad = propiedad del objeto | No depende de la zona del cuerpo | Cortante / contundente: [verificado: https://www.gamepressure.com/hitman-2/combat/z1ed5c]; moneda como distracción: [verificado: https://kotaku.com/hitman-s-deadliest-weapon-is-a-coin-1830384113]; apuntar/lanzar: [nota previa: controles_contextuales.md §2]. Si la moneda a la cabeza deja KO: [sin verificar: ninguna fuente lo dice] |
| **Thief (2014)** | Clic izq. **saca** el arco; mantener clic izq. y soltar dispara; clic der. guarda o cancela. Objetos: elegir, mantener clic izq., apuntar y soltar; clic der. cancela | Tipo de flecha por número (1 contundente, 2 punta ancha… 6 agua, 0 objeto arrojadizo); la rueda del ratón cambia entre flechas y arrojadizos | La flecha elegida decide | **Dos pasos antes de disparar** (sacar y luego mantener y soltar) y cancelación explícita | [verificado: https://cdn.akamai.steamstatic.com/steam/apps/239160/manuals/THIEF_PC_DigiMAN_EN_v3.pdf] (manual oficial de PC de 2014) |
| **Thief Gold** (flecha de ruido) | Arco + flecha elegida | Munición elegida | Ruido = distracción | — | [sin verificar: solo resúmenes de wikis; los manuales de Scribd no se leyeron] |
| **Mark of the Ninja** | Herramienta con Alt + clic izq. o Q | Llevas 1 objeto de ataque + 1 de distracción por misión; los dardos de bambú son infinitos | Dardos: rompen luces y distraen; trampas/púas: letales; petardos: distracción | **El tiempo se para al lanzar dardos** (lo da un tatuaje; un traje lo quita). Los círculos de ruido se ven al apuntar | [verificado: https://www.honestgamers.com/12012/xbox-360/mark-of-the-ninja/review.html]; teclas: [nota previa: controles_contextuales.md §2]; categorías de objetos y círculo de ruido: [verificado: https://en.wikipedia.org/wiki/Mark_of_the_Ninja]; «previsualizar el ruido al apuntar»: [sin verificar: solo en resumen del buscador] |
| **Desperados III** (Cooper) | **Habilidades separadas**: cuchillo lanzado y moneda falsa | El jugador elige la habilidad y luego el blanco | Cuchillo = letal (la muerte tarda más de 4 s y el cadáver se ve más); moneda = distracción (no se acercan, solo miran; 9 s de recarga, monedas infinitas). En el modo planificación se ve un círculo azul y quién lo oirá | La moneda nunca mata a un humano; solo indirectamente (un caballo o toro golpeado puede coccear al guardia de al lado) | [verificado: https://www.gamepressure.com/desperados-iii/john-cooper/zcd053] |
| **Shadow Tactics** (Hayato) | **Habilidades separadas**: piedra y shuriken | Elegir habilidad, luego blanco | Piedra = distracción ~5 s (en arco, por encima de coberturas); shuriken = letal, ruidoso, uno solo y hay que recogerlo | — | [verificado: https://www.gamepressure.com/shadowtactics/characters-and-skills/z3941e] |
| **Metal Gear Solid V** | Arma elegida con la cruceta; cargador vacío como arrojadizo | Arma elegida | Tranquilizantes = no letales; icono azul en la selección | Cargador a la cabeza = KO, al menos en modo reflejo | [nota previa: sigilo_proyectiles.md, MGSV]. Icono azul (página de Konami): [sin verificar: 403] |
| **Ghost of Tsushima** | Kunai y arrojadizos (campanilla de viento, petardo) en ranuras de herramientas; apuntar y lanzar | Selección previa en menú rápido | Campanilla = distracción sin daño; kunai = daño | — | [sin verificar: las guías leídas dan 503 o vacío; las de resumen se contradicen en los botones] |
| **Sekiro** | Prótesis en Ctrl; Z cambia de herramienta | Herramienta equipada | Todo combate | — | [nota previa: controles_contextuales.md §2] |
| **Batman Arkham** | Batarang y batgarra como artilugios con disparo rápido distinto | Tecla propia por artilugio | Batman no mata | — | [nota previa: controles_contextuales.md §2] |
| **BioShock** (Telequinesis) | Plásmido: pulsar atrae y sostiene; soltar/pulsar lanza; recargar lo suelta | Plásmido elegido | Solo daño | Qué pasa sin objeto: [sin verificar: GameBanshee 403, Fandom 403] | [nota previa: empujar_enemigos_proyectiles.md §4] |
| **Prey (2017)** | Rueda de favoritos y atajos | Arma o poder elegido | GLOO y pistola aturdidora = no letales | — | [sin verificar: solo resúmenes de guías] |
| **inFAMOUS Second Son** | Mismo disparo | **Zona de impacto**: piernas = Karma Bueno | Letalidad por zona | Es el caso que arriesga Mistborn | [nota previa: empujar_enemigos_proyectiles.md §4] |
| **Aragami** | Poderes de sombra; kunai | Poder equipado | Se puede pasar sin matar | Una reseña se queja de que varios poderes comparten botón | Kunai y ruta pacifista: [verificado: https://www.shacknews.com/article/97126/aragami-review-into-the-shadows]. La queja del botón compartido: [sin verificar: God is a Geek da 403] |

---

## 2. Patrones que se repiten

1. **Verbo separado para «fuerza sobre lo apuntado» y para «proyectil»** (dos botones o dos habilidades).
   Half-Life 2 (golpe / agarrar), Psychonauts 2 (PSI-Blast / TK en ranuras propias), Jedi (Empujar/Atraer
   frente al acorde de lanzar el sable), Desperados III y Shadow Tactics (moneda o piedra frente a cuchillo
   o shuriken). Ninguno de los referentes con letalidad usa **una sola tecla** cuyo efecto cambie según el
   material del blanco.
2. **La letalidad la decide lo que eliges antes, no dónde aciertas.** Munición (Dishonored, Thief), objeto
   (Hitman: cortante/contundente/moneda), habilidad (Desperados, Shadow Tactics), arma (MGSV, icono
   azul sin verificar), modo persistente (Blacklist «Toggle knock down/stab»). La excepción es inFAMOUS
   (zona del cuerpo) y el cargador a la cabeza de MGSV, que solo deja KO.
3. **Lo letal pide más esfuerzo que lo no letal.** Deus Ex: tocar = no letal, mantener = letal; Thief:
   sacar el arco y luego mantener y soltar, con cancelar en clic der. Un error rápido cae del lado seguro.
4. **«Sin objetivo válido = no pasa nada» frente a «sin objetivo = algo sale igual».** Half-Life 2 hace un
   disparo en vacío con sonido de vacío (código de Valve). Control arranca hormigón para que nunca falle.
   El segundo modo es bueno para un juego de acción, pero en sigilo convertiría un fallo en un proyectil.
5. **Selección asistida pero visible antes de soltar.** Alcance de Dishonored 2 (círculo del tamaño del
   objeto), Psychonauts 2 (puntuación con pesos distintos por verbo y castigo al objetivo «tonto»), Mark of
   the Ninja (tiempo parado al lanzar dardos y círculos de ruido), Desperados (círculo azul y quién oirá).
6. **Pesos distintos por verbo.** Psychonauts 2 ajusta la búsqueda de TK hacia lo cercano y la del disparo
   cargado hacia el centro de pantalla. Aplicado a Mistborn: el imán de «empujar» puede ser amplio y el de
   «moneda» estrecho, o al revés, porque son búsquedas distintas.

---

## 3. Quejas y fallos documentados

- **Alcance de Dishonored 2:** un jugador quería traer una runa y el poder le llevaba a él hacia la runa;
  la solución fue fijarse en el círculo del objeto. Es exactamente el fallo de «verbo contextual elige mal».
  [verificado: https://steamcommunity.com/app/403640/discussions/0/217691032432992230/?ctp=3]
- **Psychonauts 2:** los jugadores agarraban sin querer al Clon en combate; Double Fine lo arregló bajando
  mucho su prioridad. [verificado: https://www.doublefine.com/news/devin-target-search]
- **Dishonored 1, carreras sin muertes:** guardias dormidos o estrangulados mueren por caídas, escaleras,
  agua poco profunda, al soltarlos demasiadas veces o en escenas que te hacen tirar el cuerpo. Es el caso
  «lo no letal se vuelve letal por el entorno», muy relevante si una moneda o un empujón tiran al guardia.
  [verificado: https://steamcommunity.com/app/205100/discussions/0/1368380934272541222]
- **Dead Space (remake, por analogía):** un jugador dice que a veces apunta a un objeto y la kinesis atrae
  otro que no está mirando. [sin verificar: solo en resumen del buscador, https://steamcommunity.com/app/1693980/discussions/0/3788128816405063215]
- **Hitman 2:** la acción de colocar un objeto y la de lanzarlo se confunden según la tecla.
  [sin verificar: solo en resumen del buscador; guía de Attack of the Fanboy no leída]
- Ya documentadas en notas previas (no se repiten): Shadow of War (correr y escalar en una tecla), Arkham
  Knight (disparo rápido frente a combo), Mark of the Ninja «lanzar al ninja contra los guardias sin
  querer» (sin verificar), Jedi: Survivor (tecla 1 oculta). [nota previa: controles_contextuales.md §2]
- No encontré quejas concretas de «lancé un proyectil letal cuando quería empujar» en Control, Hitman o
  Jedi. Es una laguna, no una prueba de que no ocurra.

---

## 4. Qué patrón encaja mejor con un sigilo donde un error mata

**Recomendación: patrón 1 + 2 + 4, con 3 como red de seguridad.** En palabras simples: el clic izquierdo
**solo empuja metal**; la moneda va en otra entrada, y la letalidad se decide antes del clic, no por
los píxeles que haya entre el casco y la cara.

Razonamiento:

- El riesgo medido (a 20 m el casco tiene ~5 px de radio a 1080p; a 10 m el imán cubre ~1,15 m) hace que
  **cualquier** regla basada en la superficie bajo la retícula falle justo en el borde casco/cara. Ningún
  referente con consecuencias letales resuelve eso con contexto de superficie: todos separan el verbo
  (Desperados, Shadow Tactics, Half-Life 2) o la munición (Dishonored, Thief, Hitman).
- **Sin metal válido, el clic izquierdo hace un «vacío» (Half-Life 2)**, con sonido y animación propios.
  Nunca debe convertirse en moneda (no copiar Control). Si la retícula está en la cara, el imán de
  «empujar» busca solo piezas de metal; si no hay, vacío. Así el peor caso de un desliz es «no pasa nada»,
  no un cadáver.
- **La moneda, en una entrada aparte que pida más gesto (patrón 3).** Dos opciones que respetan E-2:
  a) mantener para preparar y soltar para lanzar, con arco visible y cancelar (Thief 2014, Hitman Blood
  Money); b) el modificador ya propuesto en la nota previa (Shift + clic izq.). En ambas, el modo debe verse
  en el HUD antes de soltar.
- **La letalidad como modo elegido, no como zona (patrón 2).** Un selector persistente tipo Blacklist
  («moneda para aturdir / moneda para matar»), o tocar = aturdir / mantener = matar (Deus Ex). En el modo
  no letal, un impacto en la cabeza se trataría como aturdimiento. Esto contradice en parte la idea
  previa de «cabeza = muerte» (inFAMOUS); la decide el director.
- **Confirmación visual antes de soltar (patrón 5).** Silueta o círculo del tamaño de la pieza que se va a
  empujar (Alcance de Dishonored 2) y color distinto para «moneda letal» (icono azul de MGSV, sin verificar).
  Opcional: ralentizar al apuntar la moneda (Mark of the Ninja), que quita los 5 px como problema.
- **Pesos separados (patrón 6).** El imán de empujar puede seguir siendo generoso (~1,15 m a 10 m), porque
  ya no puede producir una moneda. El de la moneda, estrecho y sin imán hacia la cabeza en modo no letal.
- **Métrica (< 1 objetivo no deseado por minuto):** con «vacío» en vez de moneda, el error típico pasa de
  «muerte + cadáver + alarma» a «nada». Medir en prueba por separado: vacíos por minuto (molestia) y
  monedas letales no deseadas por minuto (lo grave). Lo segundo debería tender a cero.
- **Cuidado heredado de Dishonored:** aunque el empujón no sea letal, un guardia empujado puede morir por
  caída o agua. Conviene decidir si eso cuenta como muerte y avisar en la previsualización (borde, agua).

---

## 5. Lo que quedó sin verificar

- Cómo elige Control el objeto de Lanzar entre varios candidatos (ninguna página lo explica; PC Gamer llega
  cortada a WebFetch).
- El acorde exacto para lanzar el sable en Jedi: Survivor en PC (Twinfinite/Prima 403; GameSkinny da otra
  tecla) y el de Fallen Order (las páginas de EA y Gamepressure no lo listan).
- MGSV: icono azul para armas no letales (página de soporte de Konami, 403).
- Human Revolution: tocar/mantener en el derribo (StrategyWiki 403). Solo está verificado Mankind Divided en PS4.
- Blacklist: tecla por defecto y comportamiento exacto de «Toggle knock down/stab».
- Hitman: si la moneda a la cabeza deja KO; queja de «colocar frente a lanzar».
- Ghost of Tsushima: botones de kunai y arrojadizos (guías caídas o contradictorias).
- Dishonored: «el dardo somnífero es el único no letal a distancia» y «Alcance se engancha a objetos en vez
  de a la superficie» (solo en Fandom, que no se intentó esquivar).
- BioShock: qué hace Telequinesis sin objeto; Prey: teclas de la rueda; Thief Gold: tecla de la flecha de ruido.
- Aragami: queja del botón compartido (God is a Geek 403).
- Mark of the Ninja: previsualizar círculos de ruido al apuntar (solo resumen); reseña de GameFront (ya
  marcada sin verificar en la nota previa).
- No hay datos de prueba con jugadores: las recomendaciones de §4 son inferencias.
