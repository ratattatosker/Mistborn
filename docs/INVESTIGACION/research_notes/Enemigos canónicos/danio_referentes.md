# Daño localizado y balance de daño en juegos de referencia

Fecha: 2026-12-10. Para: Mistborn (sigilo en tercera persona, Godot). Arma: moneda lanzada con Alomancia, recta, ~60 m/s, alcance 35 m, contra guardias humanos (vida 100).

## Cómo leer las marcas

- **[V] verificado.** He leído la fuente: una charla de GDC, el desarrollador, la tienda, un archivo de datos o una reseña.
- **[W] wiki, guía o foro.** Lo he leído, pero es comunitario.
- **[B] extracto del buscador.** La página no se pudo abrir (403/402/404). La afirmación queda **sin verificar**.
- **[I] inferencia mía.**
- **[P] propuesta de diseño.** No es un dato publicado.

Páginas que respondieron 403/402 y que no se han esquivado:
- speedrun.com (Hitman)
- primagames.com (Dishonored 2)
- metalgear.fandom.com (402)
- community.bistudio.com (Arma 3)
- gtamods.com (weapons.meta)
- whynowgaming.com y gfinityesports.com

Lo que procede de ellas está marcado como [B] (sin verificar).

Contexto del repositorio: el código actual ya tiene zonas (cabeza, torso, brazo, piernas), casco, coraza y escudo, en `scripts/ai/guard.gd:338-400`. La especificación S-AC-10 está en `docs/INVESTIGACION/01_ACERO.md:612-617`. La propuesta final parte de esos números y los afina.

---

## Resumen

1. **El punto de partida es la reacción, no el multiplicador.** Naughty Dog dice que la «sensación del arma» en TLOU2 es «casi enteramente las reacciones al impacto» [V]. Lo que el jugador lee es la animación por zona.
2. **Cabeza = muerte, en todos los referentes.** Lo cumplen GTA V (multiplicador ×18-20 del jugador), Breakpoint, MGSV, Hitman y Dishonored. La excepción es el **casco**, que cuesta un disparo extra (Breakpoint [V]; MGSV [W]).
3. **El cuello es «cabeza» en lo jugable, pero tiene animación propia** (TLOU2 [V]). En RDR2, el disparo en la garganta mata despacio, desangrándose [V].
4. **La pierna da un estado de aturdimiento inmediato con menos daño** (TLOU2 [V]). Ese estado abre un remate o una captura. Naughty Dog **partió el muslo en dos colisiones** porque los jugadores apuntaban a la rodilla y fallaban [V].
5. **Brazo y mano desarman.** En RDR2, el brazo superior desarma armas largas y la mano desarma pistolas (foro [W]). El extended look de GTA VI parece marcar las articulaciones en amarillo para desarmar sin matar (Engadget, lectura del vídeo [V] como observación).
6. **Las extremidades hacen la mitad de daño.** En GTA V, `HitLimbsDamageModifier` vale 0,5 (archivo .meta de un repositorio de terceros [W]).
7. **Azar: poco, y siempre a favor del jugador.** TLOU2 tira dados, pero con una curva que convierte un 95 % en un 100 % [V]. Nadie publica azar en el multiplicador letal.
8. **Lo que la crítica rechaza:** enemigos esponja (Max Payne 3 [V]), armadura arbitraria por nivel de equipo (Breakpoint [B]) y auto-apuntado que ignora las zonas (RDR2 [W]).

---

## 1. GTA VI (Rockstar, 2026)

**Fiabilidad.** Salió el 19-11-2026 (Digital Trends [V vía buscador]). Rockstar **no ha publicado** ningún desglose de su sistema de daño. Engadget lo confirma: «Rockstar has been tight-lipped on what changes it has made to GTA's gunplay» [V].

1. **Zonas.** Engadget, viendo el extended look (28-08-2026), escribe: «Red points indicate killing blows» y «yellow markers around joints seemingly give you the opportunity to non-lethally disarm foes» ([Engadget](https://engadget.com/2246846/things-you-may-have-missed-gta-6-extended-look/), [V] como observación del periodista, **sin confirmar** por Rockstar). Hay desmembramiento según el avance de ElRubius ([ConsolePulse](https://consolepulse.com/multiplatform/gta/news/gta-6-gore-dismemberment-elrubius-preview-report), [B]). No hay multiplicadores publicados.
2. **Reacciones no letales.** Desarme en articulaciones [V como observación]. Rendición ante la policía: solo en una wiki de fans que luego la rebajó a «no confirmado» [B].
3. **Variación.** Sin datos.
4. **Opinión.** Las reseñas que vi alaban un combate «más limpio» y «cinematográfico» [B]. No encontré consenso sobre las zonas.
5. **Comunicación.** Marcadores rojos (letal) y amarillos (desarmar) sobre el cuerpo al apuntar [V como observación]. **Es el referente más directo para nuestra retícula.**

**Conclusión:** no hay información fiable sobre números. Solo hay una idea de interfaz, observada en vídeo.

## 2. GTA V (Rockstar, 2013)

1. **Zonas y multiplicadores.** Datos de `weapons.meta` en [CyCoSnag/snag_weapon_metas](https://github.com/CyCoSnag/snag_weapon_metas), un repositorio de FiveM que dice incluir los .meta originales. Lo he leído yo, pero no lo he comprobado contra el juego [W]:

   | Arma | `Damage` | `HeadShotDamageModifierPlayer` | `HitLimbsDamageModifier` | `LightlyArmouredDamageModifier` |
   |---|---|---|---|---|
   | Pistola | 26 | 20 | 0,5 | 0,75 |
   | Carabina | 32 | 18 | 0,5 | 0,75 |
   | Francotirador | 101 | 18 | 0,5 | 0,75 |

   - En la pistola: `MinHeadShotDistancePlayer` = 5 y `MaxHeadShotDistancePlayer` = 40. `HeadShotDamageModifierAI` = 1000.
   - [I] La cabeza es un «interruptor» de muerte (×18-20), no un multiplicador fino.
   - [I] El bonus de la cabeza parece limitado a una banda de distancia (5-40 m en la pistola). La semántica exacta no está documentada (gtamods.com: 403).
   - Las extremidades hacen ×0,5.
   - El nativo `SET_PED_SUFFERS_CRITICAL_HITS(ped, false)` desactiva la muerte por disparo a la cabeza ([foro CFX](https://forum.cfx.re/t/stop-headshots-being-insta-death/1052959), [W]).
2. **Reacciones.** Euphoria (ragdoll procedural). No encontré reacciones documentadas por zona.
3. **Variación.** Hay campos `DamageFallOffRangeMin/Max/Modifier`, pero su efecto no está documentado [B].
4. **Opinión.** Consenso de fans: el Euphoria de GTA V es «más apagado» que el de GTA IV ([WhatCulture](https://whatculture.com/gaming/gta-6-10-major-gta-5-problems-it-must-fix?page=7), [B]). Los modders lo intentan recuperar.
5. **Comunicación.** Retícula que cambia de color sobre el enemigo y auto-apuntado [I, de memoria, no verificado].

## 3. Red Dead Redemption 2 (Rockstar, 2018)

1. **Zonas.** No encontré ningún datamine con multiplicadores. Lo cualitativo:
   - GamingBolt: «Shoot them in the legs, and they stagger. … in the stomach, and they double over, and take more damage. … in the head, and they die. … in the throat … they will bleed out slowly» ([GamingBolt](https://gamingbolt.com/15-tiny-but-amazing-red-dead-redemption-2-details-you-need-to-see/5), [V]).
   - Dead Eye, rango 4: resalta zonas fatales (cabeza, pecho).
   - Dead Eye, rango 5: añade zonas críticas (pulmones, cuello, estómago, columna, ingle) ([Shacknews](https://shacknews.com/article/114815/how-to-upgrade-dead-eye-in-red-dead-redemption-2), [B]).
2. **Reacciones no letales.**
   - Phil Hooker (Rockstar North, VG247): «We use Euphoria specifically to enhance the physics-based reactions» y «Enemies now have a greater array of reactions if they're injured» ([Wccftech](https://wccftech.com/rockstar-euphoria-evolved-rdr2/), [V]).
   - Desarme: con el brazo superior «casi siempre» se suelta un arma larga; la mano o el arma desarman una pistola ([Steam](https://steamcommunity.com/app/1174180/discussions/0/1741140065976227317), [W]). En los duelos, apuntar a la mano desarma ([Red Bull](https://www.redbull.com/ie-en/red-dead-redemption-2-duel-tips), [B]).
   - Cojear, suplicar, arrastrarse: lo documentado es de **mods** (Ped Damage Overhaul: tres estados de agonía, súplica por probabilidad) ([Nexus](https://www.nexusmods.com/reddeadredemption2/mods/646), [B]). No está confirmado en el juego base.
3. **Variación.** Sin datos publicados.
4. **Opinión.**
   - Crítica repetida: el auto-apuntado hace casi todo, y con el rifle de cerrojo el combate «se vuelve una broma». Alguna reseña habla de 4-5 disparos por enemigo ([Twinfinite](https://twinfinite.net/2018/11/lets-talk-about-red-dead-redemption-2s-biggest-flaw/), [B]).
   - Se elogia el detalle de las heridas.
5. **Comunicación.** Dead Eye pinta las zonas fatales y críticas en el cuerpo [B]. Fuera de Dead Eye, el jugador lee la reacción.

## 4. The Last of Us Part II (Naughty Dog, 2020)

Fuente primaria: Derek Mattson (diseñador de las armas del jugador), «A Second Shot», GDC 2024 ([notas en PDF](https://media.gdcvault.com/gdc2024/Slides/GDC+slide+presentations/Mattson_Derek_ASecondShot_Notes.pdf), [V], leídas enteras).

1. **Zonas.**
   - «Body Shot (Regular Damage)», «Head Shot (More Damage)» y, añadido después, «leg shot stun state».
   - El torso son **varias cápsulas horizontales en las articulaciones de la columna**. Una caja rígida fallaba en las poses orgánicas.
   - El cuello tiene «a unique death animation, even though under the hood gameplay wise it is still just a "headshot"».
   - No hay multiplicadores publicados.
2. **Reacciones no letales.**
   - Pierna: «Instant stun state, less damage». Sirve para entrar a agarrar como escudo humano o para rematar con un golpe. Desde un escondite tumbado, baja la cabeza del enemigo para un tiro fatal.
   - El muslo se partió en dos colisiones: la parte alta va con el núcleo del cuerpo y la baja con la pierna. Así apuntar a la rodilla «siempre» aturde.
   - El ladrillo o la botella aturden y dejan al enemigo a un golpe ([Kotaku](https://kotaku.com/tlou-last-of-us-2-no-return-roguelike-build-unlock-1851173824/9), [V] en `01_ACERO.md`).
   - Desmembramiento: el reel de Jason Lei incluye «dismemberment deaths» e «infected dismember into crawl» ([Vimeo](https://vimeo.com/432669552), [B]).
3. **Variación.**
   - Hay azar, pero **en el acierto, no en el daño**. Guardan el solapamiento retícula-objetivo de los últimos fotogramas. Si fallas y hace poco solapabas, tiran un dado con ese porcentaje.
   - Una «hit chance curve» convierte un 91,84 % en un 100 % («Just make 95% == 100%!»).
   - Las flechas usan *sphere cast*, no rayo.
   - «Almost missing feels worse than missing by a mile.»
4. **Opinión.** IGN, citado en la charla: «every pull of the trigger feeling hefty and purposeful». Mattson: «Weapon feel … is almost entirely hit reactions».
5. **Comunicación.** Todo es reacción animada por zona y sonido. No hay iconos de zona [I].

## 5. Sniper Elite 5 (Rebellion, 2022)

1. **Zonas.**
   - Órganos: cabeza (cerebro y ojos), pulmones, corazón, hígado, riñones, estómago, intestinos y testículos ([Gameranx](https://gameranx.com/features/id/311896/article/sniper-elite-5-all-organs-that-you-can-target-organ-grinder-achievement-guide/), [W]).
   - El riñón pide un ángulo lateral o trasero. Los pulmones pueden tapar el corazón.
   - No encontré multiplicadores.
2. **Reacciones no letales.** Hay munición «non-lethal» ([Steam, tienda](https://store.steampowered.com/app/1029690/Sniper_Elite_5), [V]). No encontré reacciones por zona documentadas.
3. **Variación.**
   - «Bones deflect bullets unpredictably, ripping a new path» (tienda [V]). La trayectoria interna tiene azar.
   - Balística: «gravity, wind and heart rate» (tienda [V]).
   - Casco (según jugadores): la punta blanda nunca lo atraviesa; con fusil, a veces lo perfora y a veces lo desvía y el casco sale volando ([Steam](https://steamcommunity.com/app/1029690/discussions/0/604144308424023886), [B]).
   - La munición perforante es sobre todo para vehículos ([GamerGuides](https://gamerguides.com/sniper-elite-5/guide/basics/how-to-customise-weapons/ammo), [B]).
4. **Opinión.** La X-ray «makes its return in all of its grisly glory». Pega: las killcams de subfusil y pistola «are over far too quickly» ([PlayStation LifeStyle](https://www.playstationlifestyle.net/2022/06/06/sniper-elite-5-review-ps5/), [V]).
5. **Comunicación.**
   - Después: kill cam de rayos X que sigue la bala.
   - Aviso de órgano alcanzado «even if you don't get the kill cam» (Gameranx [W]).

## 6. Hitman: World of Assassination (IOI, 2016-2023)

1. **Zonas.**
   - Cabeza = muerte con pistola silenciada (guías [B]). La Sieger 300 Ghost «OHKO any NPC from any distance» ([wiki de HitRuns](https://hitruns-wiki.vercel.app/docs/guns), [W]).
   - Las tablas de daño y multiplicadores por dificultad son **imágenes** en esa wiki, y speedrun.com da 403: **sin verificar**.
   - Absolution (otro juego): con casco, la cabeza puede pedir dos disparos de lejos ([ludo.guide](https://www.ludo.guide/guide/hitman-absolution/hitman-absolution-part-101), [B]).
2. **Reacciones no letales.** El disparo al cuerpo es sobre todo una **herramienta de distracción**. El guardia herido «se dirige hacia donde le disparaste» y queda ciego a las acciones ilegales; el civil corre a buscar a un guardia (wiki de HitRuns [W]).
3. **Variación.** Sin datos.
4. **Opinión.** No encontré consenso específico sobre las zonas.
5. **Comunicación.** El arco blanco del lanzamiento «se fija» a la cabeza ([manual de Feral](https://www.feralinteractive.com/en/manuals/hitman/latest/linux/), [V] en `01_ACERO.md`).

## 7. Metal Gear Solid V: The Phantom Pain (Kojima Productions, 2015)

1. **Zonas.**
   - Dardo tranquilizante en la cabeza descubierta = sueño inmediato.
   - En el cuerpo, tarda. Las cifras de segundos de los foros se contradicen ([Steam](https://steamcommunity.com/app/311340/discussions/0/610573009256893832), [W]).
   - Con casco, el dardo **rebota** y solo la cara lo admite ([Steam](https://steamcommunity.com/app/287700/discussions/0/2595630410174549993), [V] en `01_ACERO.md`).
   - Según la Metal Gear Wiki: la cabeza tiene vida y defensa 0, pero con casco la defensa aguanta un disparo de francotirador. Cada muerte por disparo a la cabeza suma +5 al sistema de «revancha». Los cascos pasan del 10 % (nivel 1) al 70 % (nivel 7). Página con 402: [B], **sin verificar**.
   - Con pistola se puede quitar el casco de un tiro (Steam [B]).
2. **Reacciones no letales.**
   - Inmovilizar a punta de pistola («hold up») por la espalda o sin ser visto ([manual de Konami](https://www.konami.com/mg/mgs5/gz/webmanual/ps4/en/p0080.html), [B]).
   - Las armas no letales incapacitan y el enemigo puede despertar (manual de Konami, japonés [B]).
3. **Variación.** El tiempo de sueño del disparo al cuerpo depende del grado del arma y de la investigación anti-tranquilizante del enemigo (Steam [B]).
4. **Opinión.** La adaptación con cascos se cita como ejemplo de dificultad que responde al estilo del jugador ([Gamer Guides](https://www.gamerguides.com/metal-gear-solid-v-the-phantom-pain/guide/the-basics-6/gameplay-9/dynamic-difficulty), [V] en `01_ACERO.md`).
5. **Comunicación.** El casco es visible en el modelo. La regla («apunta a la cara») se aprende al ver rebotar el dardo [I].

## 8. Dishonored / Dishonored 2 (Arkane, 2012/2016)

1. **Zonas.**
   - Cabeza: «likely to be an instant kill» con la ballesta ([Prima](https://primagames.com/eguides/dishonored-2-eguide/gameplay), 403: [B]).
   - Los Supervisores: la saeta a la cabeza de frente **rebota en la máscara** y alerta (wiki de Dishonored [B]).
   - Los Veteranos llevan casco (Prima [B]).
2. **Reacciones no letales.** «When you wound a target, they are briefly stunned». El aturdido se puede asesinar, agarrar o usar como escudo (Prima [B]). El dardo somnífero nunca mata. La mejora «Combat Sleep Dart» lo hace instantáneo ([CheatCC](https://www.cheatcc.com/?p=114768), [B]).
3. **Variación.** En Dishonored 1, el dardo somnífero en la cabeza tenía una *probabilidad* de matar ([Steam](https://steamcommunity.com/app/205100/discussions/0/133262738418551375), [B]).
4. **Opinión.** Sin consenso específico encontrado.
5. **Comunicación.** Máscara y casco visibles. Sin iconos de zona [I].

## 9. Ghost Recon Breakpoint (Ubisoft, 2019)

1. **Zonas y armadura.** Q&A de Ubisoft (la página redirige a un 404; extracto del buscador [B]): «you will always be able to eliminate them with a single headshot, as long as they are not wearing a helmet». Con casco: un disparo quita el casco y otro mata. «You will never need more than a few shots to the chest», escalado por nivel de equipo. PC World lo confirma: «a single headshot is enough to kill any enemy—unless they're wearing a helmet, in which case it takes two shots» ([PC World](https://www.pcworld.com/article/3442217/ghost-recon-breakpoint-review-in-progress-jon-bernthals-carrying-the-whole-game-on-his-back.html), [V]).
2. **Reacciones no letales.** Sin datos.
3. **Variación.** El nivel de equipo cambia los disparos al cuerpo, no a la cabeza (Q&A [B]). Jugadores: «a leg shot can be an instant kill», poco realista ([Steam](https://steamcommunity.com/app/2231380/discussions/0/4342111082244171638), [W]).
4. **Opinión.**
   - Dificultad por defecto «comically easy» (PC World [V]).
   - Una gorra con más puntuación de equipo protege más que un casco de kevlar: se critica como absurdo ([B]).
   - **Lección:** la armadura debe ser visible y física, no un número.
5. **Comunicación.** No encontré documentación de un icono de «casco roto».

## 10. Max Payne 3 (Rockstar, 2012)

1. **Zonas.** Euphoria: los enemigos caen «based on the bullet, where they're hit, the weapon's force and numerous factors» (reseña, vía buscador [B]). Sin multiplicadores publicados.
2. **Reacciones.** Tropiezos y caídas físicas [B]. No encontré documentación de enemigos que sigan disparando desde el suelo.
3. **Variación.** Sin datos.
4. **Opinión.** Consenso negativo sobre los **enemigos esponja**:
   - T3: «bullet-sponge enemies» ([T3](https://t3.com/reviews/max-payne-3-review), [B]).
   - Trusted Reviews: «requiring several shots before they'll go down» ([B]).
   - Kotaku lo defiende: con el tiempo bala da para el disparo a la cabeza ([Kotaku](https://kotaku.com/max-payne-3-the-kotaku-review-5910100), [B]).
   - **Lección:** el cuerpo puede aguantar si la cabeza sigue siendo la solución fiable.
5. **Comunicación.** Kill cam en el último enemigo [I, de memoria].

## 11. Arma 3 / ACE3 (Bohemia / comunidad)

Lo que aporta: un modelo de heridas por zona, con el azar acotado.

1. **Zonas.**
   - «Only direct hits to the torso or head can be immediately fatal». El resto causa sangrado y más tarde parada cardiaca.
   - El modo de daño fatal es «Large hits to vital organs», «Sum of trauma» o «Either» ([ACE3, sistema médico](https://ace3.acemod.org/wiki/feature/medical-system), [V]).
   - Los *hitpoints* de Arma 3 base están en el wiki de Bohemia (403): **sin verificar**.
2. **Reacciones.**
   - La herida en la pierna causa cojera («Open Wounds» o «Limp on Open or Bandaged Wounds»).
   - Las fracturas causan «pain, increased weapon sway or inability to jog or run» [V].
   - El daño a extremidades no cuenta para la «suma de trauma» por defecto [V].
3. **Variación.**
   - El número de heridas se interpola por umbrales y los decimales se redondean **al azar**: 2,75 heridas son 3 con un 75 % de probabilidad ([ACE3, framework](https://ace3.acemod.org/wiki/framework/medical-framework), [V]).
   - Inconsciencia: comprobación cada 15 s con un 5 % de probabilidad de despertar (por defecto) [V].
4. **Opinión.** No aplica (simulador).
5. **Comunicación.** Interfaz médica tras el impacto. Nada antes.

## Referencia numérica extra (ya verificada en `01_ACERO.md`)

CS:GO: cabeza ×4, estómago ×1,25, pecho ×1, piernas ×0,75 ([GamersDecide](https://www.gamersdecide.com/articles/csgo-weapons-damage-chart), [V]).

---

## Patrones comunes

| Pregunta | Patrón | Referentes |
|---|---|---|
| Cabeza | Interruptor de muerte, no multiplicador fino (GTA V ×18-20) | GTA V, Breakpoint, MGSV, Hitman, Dishonored, TLOU2 |
| Casco | Primer impacto: el casco sale o el tiro rebota. Segundo: muerte. O la cara, que el casco no cubre | Breakpoint [V], MGSV [W/B], SE5 [B], Dishonored [B] |
| Cuello | Igual que la cabeza en lo jugable; muerte distinta (silenciosa, lenta) | TLOU2 [V], RDR2 [V] |
| Extremidades | ×0,5 de daño, pero la reacción más útil (aturdir, desarmar) | GTA V [W], TLOU2 [V], RDR2 [W] |
| Abdomen | Algo más que el pecho; se dobla | RDR2 [V], CS:GO [V] |
| Azar | En el acierto (a favor del jugador) o en la reacción; no en «¿mata?» | TLOU2 [V], ACE3 [V] |
| Armadura | Física y visible; criticada cuando es un número de equipo | Breakpoint [B] |

---

## Propuesta para Mistborn [P]

Todo lo que sigue es **propuesta**: ninguna cifra la ha jugado una persona. La propuesta mantiene la base de S-AC-10 y la afina. Los objetivos de diseño son tres: el sigilo manda, matar de un tiro exige cabeza o cuello, y toda herida no letal produce una reacción legible.

### A. Daño base por distancia

La moneda va recta a 60 m/s sin rozamiento, así que la velocidad de impacto es casi constante. El descenso por distancia es una **decisión de diseño**, no física. Se mantiene la curva actual, igual que los campos de caída de daño de GTA V (`DamageFallOffRange*`, [W]):

```
base(d) = 40                              si d <= 15 m
base(d) = lerp(40, 30, (d - 15) / 20)     si 15 < d <= 35 m
```

Si algún día la moneda pierde velocidad (rozamiento, Acero débil), se sustituye por `base = 40 * clamp(v_impacto / 60, 0.6, 1.0)`. Así el daño se ata a la velocidad y no a la distancia. Hoy no hace falta.

### B. Variación aleatoria

- **±5 %** de daño, **solo en zonas no letales**. Ejemplo: muslo a 15 m = 30 ± 1,5.
- Las zonas letales (cabeza descubierta, cuello) son **deterministas**. Ninguna tirada cambia «muere / no muere» de un solo impacto (lección del «problema XCOM» de TLOU2 [V]).
- El azar va sobre todo en **qué animación** de la zona se reproduce: 2-3 variantes por zona. Rompe la repetición que se critica al Euphoria (mods de RDR2 [B]) sin tocar el balance.
- Perdón de casi-fallo: la moneda se prueba con una **esfera de 3 cm de radio**, no con un rayo (sphere cast de TLOU2 [V]). La cabeza conserva el imán de retícula de 0,03 que ya existe.

### C. Tabla de zonas del guardia humano

Datos fijos: vida 100. Daño base 40 (≤ 15 m) o 30 (35 m). La columna «Impactos para matar» indica cuántos hacen falta a 15 m / 35 m con solo esa zona.

| Zona (colisión) | Mult. | Daño 15 m / 35 m | Impactos para matar | Reacción (duración) | Referente |
|---|---|---|---|---|---|
| **Cabeza: cráneo** (sin casco) | Muerte | — | 1 | Cae en el sitio, sin grito; ruido del cuerpo 6 m | Todos; GTA V ×18-20 |
| **Cabeza: cráneo** (con casco) | ×0 | 0 | — | El casco sale volando, aturdido 2,0 s, ruido de metal 18 m. El siguiente impacto en la cabeza mata | Breakpoint [V], MGSV [W] |
| **Cara** (frente, bajo el ala del casco, ~10 × 12 cm) | Muerte | — | 1 (también con casco) | Igual que el cráneo | MGSV «solo la cara» [V] |
| **Cuello** | Muerte | — | 1 | Animación propia: se lleva las manos a la garganta, **no puede gritar**, cae en 1,5 s. Ruido 6 m | TLOU2 [V], RDR2 [V] |
| **Torso alto** (pecho, sin coraza) | ×1,0 | 40 / 30 | 3 / 4 | Trastabilla 0,6 s, grita (18 m) | CS:GO pecho ×1 [V] |
| **Abdomen** (sin coraza) | ×1,25 | 50 / 37,5 | 2 / 3 | Se dobla 1,0 s; jadea, no grita el primer segundo | RDR2 [V], CS:GO ×1,25 [V] |
| **Ingle / pelvis** | ×1,0 | 40 / 30 | 3 / 4 | Cae de rodillas 1,5 s | SE5 (órgano) [W]; [P] |
| **Coraza** (torso alto + abdomen) | ×0 | 0 | — | Rebota, trastabilla 0,3 s, ruido de metal 18 m | S-AC-10; Breakpoint [V] |
| **Brazo superior** | ×0,5 | 20 / 15 | 5 / 7 | Si es el brazo armado: **suelta el arma larga**. Si no: tirón 0,4 s | GTA V ×0,5 [W], RDR2 [W] |
| **Antebrazo** | ×0,5 | 20 / 15 | 5 / 7 | Suelta cualquier arma de esa mano (0,4 s) | RDR2 [W] |
| **Mano** | ×0,35 | 14 / 10,5 | 8 / 10 | **Desarme seguro** + grito. La mano queda inútil | RDR2 [W/B], GTA VI amarillo [V obs.] |
| **Muslo alto** (va con el núcleo) | ×0,75 | 30 / 22,5 | 4 / 5 | Trastabilla 0,6 s | S-AC-10 |
| **Rodilla + muslo bajo** (van con la pierna) | ×0,6 | 24 / 18 | 5 / 6 | **Cae sobre una rodilla 1,5 s**: aturdimiento inmediato, abre derribo o remate | TLOU2 leg stun + muslo partido [V] |
| **Espinilla** | ×0,5 | 20 / 15 | 5 / 7 | Cojea (velocidad ×0,6) hasta curarse; trastabilla 0,4 s | ACE3 cojera [V]; [P] |
| **Pie** | ×0,35 | 14 / 10,5 | 8 / 10 | Cojea leve (×0,8), salto en el sitio 0,3 s | [P] |

Notas de la tabla:

- **«Muerte»** es un interruptor, no un ×4. Hoy ×4 × 30 = 120 ya mata a 35 m, pero el interruptor no se rompe si mañana cambia la vida o la curva.
- Los ×0,35 de mano y pie son propuesta: ningún referente publica un número para la mano. Se eligen para que la mano **nunca** sea una vía de muerte y sí la mejor vía de desarme.
- **Coste:** 12-14 formas por guardia en lugar de 5. En Godot 4 son cápsulas `Area3D` o `CollisionShape3D` unidas a huesos con `BoneAttachment3D`, por guardia y solo para la consulta de la moneda. Para 8 guardias es razonable [I]. No se ha medido en la HD 620.

### D. Daño acumulado por zona [P]

Cada guardia guarda heridas por segmento: brazo izquierdo, brazo derecho, pierna izquierda, pierna derecha, torso.

- **Misma pierna, 2 impactos:** cae y **ya no persigue**. Se arrastra o se sienta y grita (como los estados de agonía del mod de RDR2 [B] y la fractura de ACE3, que impide correr [V]).
- **Brazo armado + otro impacto en el mismo brazo:** no puede recoger el arma.
- **Desarmado y con vida ≤ 40, o con una pierna inutilizada:** **se rinde** (manos arriba). Deja de ser amenaza, pero **sigue dando la alarma por voz** si ve al jugador o un cadáver. No borra el problema de sigilo (inspirado en el hold-up de MGSV [B]).
- **Sangrado:** no letal salvo en el cuello. Deja un **rastro de sangre visible** que otro guardia puede seguir (el sigilo paga por herir).
- **Sin curación del guardia** dentro de la misma alerta. Para que el herido vuelva a patrullar, hace falta reiniciar la zona [P].

### E. Bruto de Peltre (sin armadura, muy resistente) [P]

Referentes: el artillero pesado de Breakpoint (casco = dos tiros [V]) y la crítica a los enemigos esponja de Max Payne 3 [B]. Regla: **dos monedas precisas lo matan; el cuerpo lo aguanta casi todo.**

| Zona | Efecto en el Bruto |
|---|---|
| Cabeza o cara | **No muere al primero**: daño 100 y aturdido 1,0 s. El segundo impacto en la cabeza en menos de 10 s mata |
| Cuello | Igual que la cabeza (dos impactos) |
| Torso / abdomen / ingle | ×0,25 de daño, sin trastabillar (encoge los hombros 0,2 s) |
| Brazo / antebrazo | ×0,25; **no** suelta el arma |
| Mano | ×0,25; **sí** suelta el arma (la mano sigue siendo la vía de desarme) |
| Rodilla | ×0,25; **cae sobre una rodilla 0,8 s** (la única reacción grande del cuerpo) |
| Muslo / espinilla / pie | ×0,25; sin reacción |

- Vida del Bruto: 250.
- [P] Si el canon pide que el Peltre se agote, la resistencia puede caer cuando se le acabe. Queda para la investigación de Peltre.

### F. Comunicación al jugador [P]

**Antes del impacto.** Ampliar `AIM_ZONE_LABELS` de `scripts/ui/allomancy_hud.gd:37` agrupando las zonas finas en **cuatro categorías**. No hace falta mostrar 14 nombres: la forma y el color bastan, en estilo «mínimo diegético».

- **LETAL** (rojo; cabeza, cara, cuello): idea de los puntos rojos de GTA VI [V obs.] y de las zonas fatales de RDR2 [B].
- **DESARMA** (amarillo; brazo armado, antebrazo, mano): articulaciones amarillas de GTA VI [V obs.].
- **DERRIBA / COJEA** (blanco; abdomen, ingle, rodilla, piernas).
- **REBOTA** (gris; casco, coraza, escudo).

**Después del impacto:**

- La **animación por zona** es el mensaje principal (TLOU2 [V]).
- Sonido distinto para carne, metal y casco.
- El casco vuela y se queda en el suelo.
- Un anillo de impacto pequeño en el punto, ya decidido en las rondas de HUD.
- **Sin kill cam:** rompe el sigilo y la crítica de SE5 dice que en el combate corto se queda corta [V].

### G. Cambios respecto al código actual (`guard.gd`)

| Hoy | Propuesta |
|---|---|
| Cabeza por altura + radio | Cráneo, cara y cuello como formas en el hueso de la cabeza |
| Brazo ×0,5 siempre desarma | Brazo superior: solo arma larga; antebrazo y mano: cualquier arma |
| Piernas ×0,75 con 1,5 s de caída | Muslo alto ×0,75 (0,6 s); rodilla ×0,6 (1,5 s de rodilla); espinilla y pie: cojera |
| Sin acumulación | Heridas por segmento, rendición y rastro de sangre |
| Sin azar | ±5 % en zonas no letales + variante de animación |
| Bruto inexistente | Tabla E |

Prioridades:

- **A:** cuello y cara letales; rodilla como zona propia; la mano desarma.
- **B:** acumulación y rendición.
- **C:** sangre que se puede rastrear; variantes de animación.
