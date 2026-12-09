# Estaño: cómo resuelven los «sentidos aumentados» los juegos de éxito

> Nota (2026-12-09): las correcciones de la ronda de verificación están en `estano_verificacion.md` y ya se aplicaron en `03_ESTANO.md`.

Fecha: 2026-12-09. Sólo investigación; no se tocó ningún repositorio.
Prioridad del juego: sigilo > combate > moverse. Restricción del director: no se aviva ningún metal.

Leyenda:
- **VERIFICADA**: leí la fuente (o el fragmento citado de ella) en esta sesión.
- **SIN VERIFICAR**: sale de resúmenes de búsqueda, de wikis que devuelven 403 (fandom, etc.) o de páginas que no cargaron. No usar como dato firme.
- Donde no hay número publicado, se dice «sin número publicado». No se ha inventado ninguno.

---

## 0. Punto de partida (nuestro Estaño hoy, medido)

| Aspecto | Valor actual |
|---|---|
| Activación | Una tecla (encender/apagar). Sin avivar. |
| Efecto visual | Bruma ×0,07, exposición ×1,6 |
| Oído | ×2,4 |
| Revelado | Todas las personas a ≤ 110 m, azul #008CFF: relleno sólido a través de paredes, contorno a la vista |
| Coste | 0,4 u/s de 100 (≈ 4 min) |
| Riesgo | Ruido muy fuerte (alarma de guardia, 42 m) a ≤ 10 m aturde 1 s. Deslumbramiento sólo avivando, así que nunca ocurre |
| Escuchar | Tecla mantenida, ecos con posición estimada (estilo TLOU2). El director lo quiere dentro del Estaño con Ctrl mantenido, pero Ctrl ya es el Foco de Acero/Hierro |
| Rendimiento | 3–5 reveladas: llamadas de dibujo de ~65–110 a ~100–140 (objetivo Intel HD 620) |

Diagnóstico corto: hoy el Estaño es el «modo detective de Arkham Asylum»: alcance enorme (110 m), a través de muros, coste casi nulo en la práctica (4 min) y sin riesgo real. Es exactamente lo que Rocksteady admitió como error (ver §2).

---

## 1. Tabla resumen

| Juego / modo | Qué muestra | Alcance | ¿A través de muros? | Coste / límite | Cómo evita el uso constante | Estado |
|---|---|---|---|---|---|---|
| TLOU Part II, Modo escucha | Enemigos que hacen ruido, como siluetas | Sin número publicado (base) | Sí | Ninguno; mantener R1 (o alternar) | Sólo mantenido; Grounded lo desactiva; opción para desactivarlo | VERIFICADA (control, Grounded, opción) |
| TLOU Part II, Escucha mejorada (accesibilidad) | Escaneo de objetos y enemigos con aviso sonoro en la posición; tono según altura | 10–30 m (control deslizante) | Sí (pings de audio) | Tiempo de barrido 1–5 s (deslizante) | Es una opción de accesibilidad | VERIFICADA |
| TLOU Part I (2022) | Misma escucha + escucha mejorada | 10–30 m, barrido 1–5 s | Sí | Ninguno | — | VERIFICADA (página de accesibilidad); que Grounded/Survivor la quiten en Part I: SIN VERIFICAR |
| Arkham Asylum, Modo detective | Enemigos (esqueleto, estado), objetos interactivos | Sin número publicado | Sí | Ninguno | No lo evitaba: la gente jugaba con él siempre | VERIFICADA (admisión de Hego) |
| Arkham City | Más «realidad aumentada», pistas e informantes | Sin número publicado | Sí | Ninguno; se probó un temporizador y se descartó | Equilibrio de información frente a la vista normal; la brújula desaparece en el modo | Temporizador descartado: VERIFICADA. Brújula: SIN VERIFICAR |
| Arkham Knight | Enemigos por colores (azul desarmado, rojo armado, verde informante, naranja drones) | Sin número publicado | Sí | Ninguno propio | Enemigos con inhibidor (anula el modo) y escáner (te localiza si lo dejas activo) | Colores: VERIFICADA. Inhibidor/escáner: SIN VERIFICAR |
| Hitman Absolution, Instinto | Enemigos y civiles a través de muros, rutas, disfraz, apuntado | Sin número publicado | Sí (no en Experto/Purista) | Barra que se gasta; en dificultad alta no se recarga | Barra finita | Barra: SIN VERIFICAR (reseñas vía búsqueda, wiki 403) |
| Hitman WoA (2016–2018–3) | Enemigos a través de muros, punto sobre los sospechosos; objetos en dorado sólo si están a la vista | Sin número publicado | Personas sí; objetos no | Ninguno: «no tiene restricciones» | Oscurece la pantalla mientras se mantiene | VERIFICADA (guía Hitman 2) |
| AC Unity, Pulso de Águila | Enemigos, aliados, tesoros, objetivos, escondites | «Larga distancia» | Sí | ~8 s de efecto, ~5 s de recarga | Pulso temporizado; las marcas persisten | VERIFICADA (Ubisoft) |
| AC Syndicate | Objetos, enemigos con nivel, huellas, fantasmas de última posición | Sin número publicado | Sí con mejora | Ninguno | Se apaga al correr o pelear | VERIFICADA |
| AC Origins / Odyssey | Águila (Senu/Ikaros) que marca desde el aire; Revelación de Kassandra de corto alcance | Revelación: hasta 30 m con mejoras | Senu/Ikaros: marcas persistentes | Ninguno | Hay que dejar de controlar al héroe para volar | VERIFICADA |
| AC Mirage | Visión de Águila con líneas de visión; Enkidu predice patrullas | «Larga distancia» | Sí | Ninguno | Se apaga al correr o pelear; ciertos arqueros espantan a Enkidu | VERIFICADA |
| Dishonored (1) | Enemigos y objetos a través de muros; conos de visión | Sin número publicado | Sí | Maná (20 % citado en wiki) | Coste de maná | Muros: VERIFICADA. Maná y conos: SIN VERIFICAR |
| Dishonored 2 | 3 pulsos cada 8 s; conos de visión y orientación; tu ruido representado; mejoras: objetos/seguridad, rutas | Esferas por pulso | Sí | Maná bajo (regenerable) | Pulsos discretos | Pulsos: VERIFICADA. Conos, ruido, coste: SIN VERIFICAR |
| The Witcher 3, Sentidos de brujo | Pistas, rastros, olores en rojo/amarillo | Sin número publicado | No (pistas del entorno) | Ninguno | No lo evita; CDPR admitió que lo «sobrecocinó» | Titular verificado; cita completa: SIN VERIFICAR |
| Ghost of Tsushima, Escucha enfocada | Siluetas de enemigos cercanos | «Corto» por defecto; Far Hearing amplía | Sí | Ralentiza a Jin | Coste en movilidad; Ghost of Yōtei la quita | VERIFICADA (fextralife + allthings.how) |
| Horizon Zero Dawn, Focus | Máquinas, rutas de patrulla, puntos débiles | Sin número publicado | Sin dato | Ninguno | La ruta queda marcada tras apagar | SIN VERIFICAR (twinfinite 403) |
| Shadow of Mordor, Visión espectral | Uruks con contorno, objetivos, «gusanos» de información | Mejorable | Sin dato | Duración limitada, ampliable | Duración | VERIFICADA (ludo.guide) |
| Splinter Cell, gafas | Visión nocturna/térmica | — | Térmica sí (según el juego) | Ninguno | Luz fuerte deslumbra la visión nocturna | SIN VERIFICAR (wiki fandom) |
| Thief (2014), Focus | Tuberías trepables, velas, tiempo lento | Sin número publicado | Sin dato | Barra que se vacía; se repone con amapolas; se puede desactivar | Barra finita | Lo que muestra: VERIFICADA (Wikipedia). Barra/amapolas/opción: SIN VERIFICAR |
| Mark of the Ninja | Ruido como anillo azul que muestra cuánto llega; línea de visión real | El anillo muestra el radio exacto | No: lo que el personaje no ve, el jugador no ve | Ninguno | Siempre activo; es información, no superpoder | VERIFICADA |
| Styx (Shards of Darkness) | Enemigos rojo, aliados verde, objetos amarillo, ruidosos azul | Sin número publicado | Sin dato (Blades of Greed: talento que añade muros) | Gratis | Ninguno | VERIFICADA (gamepressure). Talento de muros: SIN VERIFICAR |

---

## 2. Fichas por referente

### 2.1 The Last of Us Part II (y Part I)
- **Qué muestra**: el modo escucha revela a los enemigos que hacen ruido. Control: «Hold R1 to listen. Release to stop listening.» También hay modo alternar. VERIFICADA: https://www.playstation.com/en-us/games/the-last-of-us-part-ii/accessibility/
- **Escucha mejorada (accesibilidad)**: permite escanear objetos (Círculo) y enemigos (Cuadrado) estando en escucha. Lanza un escaneo con avisos sonoros en la posición del objetivo y «the pitch of the sound changes based on the target's height relative to you». Alcance máximo ajustable **10–30 m**; tiempo para llegar al máximo **1–5 s**. Con Asistencia de navegación, L3 dirige hacia lo último escaneado. VERIFICADA (misma URL).
- **Part I (2022)**: mismas opciones, alcance 10–30 m y barrido 1–5 s. VERIFICADA: https://blog.playstation.com/2022/08/26/the-last-of-us-part-i-full-list-of-accessibility-features/
- **Dificultad**: la actualización Grounded de Part II quita herramientas, «such as disabling Listen mode». Añade el modificador «Infinite Listen Mode Range» y una opción «Disable Listen Mode». VERIFICADA: https://www.naughtydog.com/blog/the_last_of_us_part_ii_grounded_update
- Que Survivor/Grounded quiten la escucha en Part I: SIN VERIFICAR (wiki fandom 403, fuentes contradictorias).
- **Alcance base del modo escucha**: sin número publicado. Que exista el modificador «alcance infinito» indica que el alcance base es limitado. Esto es una inferencia.
- **Qué aprendemos**: (a) escucha mantenida, no permanente; (b) alcance corto y ajustable para accesibilidad (10–30 m); (c) audio con tono según altura sirve a quien no ve bien; (d) la dificultad alta la quita sin romper el juego.

### 2.2 Batman Arkham (Asylum, City, Knight)
- **Asylum, admisión**: David Hego (director de arte): «It was a gameplay decision to make detective vision so strong...we're going to try not to do that mistake again.» Según el artículo, muchos jugaron «entirely using the powerful X-ray view» y se perdieron el diseño de niveles. VERIFICADA: https://www.gameinformer.com/b/news/archive/2010/07/14/rocksteady-to-tone-down-x-ray-vision-in-arkham-asylum-2.aspx
- **City, temporizador descartado**: Dax Ginn: probaron un temporizador, pero «felt bad and very un-Batman». «He wouldn't make a gadget like that.» Ginn no dijo cómo lo limitarían. VERIFICADA: https://kotaku.com/the-dark-knight-too-triumphant-5778838
- **City, enfoque**: más «realidad aumentada»; equilibrio de información frente a la vista normal; la brújula/barra de navegación desaparece en modo detective (castiga dejarlo puesto al moverse). SIN VERIFICAR (resúmenes de búsqueda; GamesRadar no cargó): https://gamesradar.com/batman-arkham-city-new-detective-mode-to-change-how-players-solve-the-riddlers-challenges
- **Knight, colores**: desarmados azul, armados rojo, informantes verde, drones naranja; objetos interactivos naranja, muros destruibles azul claro. VERIFICADA: https://gamerguides.com/batman-arkham-knight/guide/gameplay-basics/basics/detective-mode
- **Knight, contramedidas**: el inhibidor de modo detective lo deja inutilizable hasta abatir a su portador; el escáner te localiza si lo dejas encendido demasiado tiempo (aparece una barra en el centro). SIN VERIFICAR: https://primagames.com/eguides/batman-arkham-knight-eguide/waynetech-arsenal/tech-gadget-upgrades
- **Qué aprendemos**: un temporizador se siente mal. Lo que funciona es un **coste en el mundo** (enemigos que lo detectan o anulan) y un **coste de interfaz** (pierdes otra información mientras lo usas).

### 2.3 Hitman
- **Absolution**: Instinto con barra; en dificultad alta se gasta más y no se repone; en Experto/Purista no muestra personas tras muros. Las reseñas critican que permite pasar al lado de los guardias. SIN VERIFICAR (wiki fandom 403; reseñas vía resumen de búsqueda): https://hitman.fandom.com/wiki/Instinct_Mode , https://www.gamewatcher.com/hitman-absolution/review
- **World of Assassination (guía de Hitman 2)**: mantener oscurece la pantalla; «See enemies through walls (some of them will have dots above their heads)», el punto marca a los que sospechan. Objetos en dorado sólo si no están tapados. «Instinct doesn't have any restrictions, and it makes the game much easier.» VERIFICADA: https://www.gamepressure.com/hitman-2/instinct/z0ed5b
- **Qué aprendemos**: IOI pasó de barra a gratuito, pero quitó al Instinto los poderes que rompían el sigilo (ya no oculta a 47 ante sus guardias: SIN VERIFICAR, wiki). Separar «ver» (barato) de «actuar» (caro). Objetos sólo con línea de visión.

### 2.4 Assassin's Creed (fuente única: retrospectiva oficial de Ubisoft, VERIFICADA)
URL: https://news.ubisoft.com/en-us/article/QY8tzBhcLR3IxPf59F5rr/the-evolution-of-assassins-creeds-eagle-vision
- **AC1**: vista fija en primera persona; se apaga si Altaïr se mueve.
- **Revelations**: se apaga al recibir daño.
- **Black Flag**: marca **hasta 10** enemigos o animales, visibles a través de muros incluso tras apagar la visión. No funciona corriendo ni peleando.
- **Unity (Pulso de Águila)**: atraviesa muros y llega lejos; «lasted roughly eight seconds, after which it would need another five seconds to recharge». Funciona corriendo y peleando. Las marcas persisten.
- **Syndicate**: activo «so long as Jacob and Evie didn't run or get into a fight». Con mejoras ve a través de muros.
- **Origins/Odyssey**: «replacing the alternate vision mode with a literal eagle». La Revelación de Kassandra es de corto alcance: «could be upgraded to increase its range up to 30 meters».
- **Mirage**: ve a través de muros y lejos; «It shut off if Basim ran or got into a fight». Enkidu predice patrullas y «could also be scared away by certain archers».
- **Qué aprendemos**: el patrón más repetido y estable de la serie es **«se apaga al correr o pelear»**. El límite de alcance corto (30 m) aparece cuando la vista es innata. El tope de marcas (10) aparece en Black Flag.

### 2.5 Dishonored
- **D1**: Visión Oscura nivel I «Seeing enemies through walls», nivel II añade objetos. VERIFICADA: https://www.gamepressure.com/dishonored/runes-list-of-corvos-powers/zc43e0
- Coste del 20 % de maná, conos de visión y ruido en D1: SIN VERIFICAR (wiki fandom).
- **D2**: «Now when you activate Dark Vision it sends out three pulses eight seconds apart.» Si te mueves, el siguiente pulso sale de la nueva posición. VERIFICADA: https://gameinformer.com/b/features/archive/2016/05/09/breaking-down-the-new-and-enhanced-powers-of-dishonored-2.aspx
- D2 muestra conos y orientación, tu propio ruido, y las mejoras Visión Oscura Mayor (objetos y seguridad) y Premonición (rutas de patrulla): SIN VERIFICAR (Prima 403; resumen de búsqueda): https://primagames.com/eguides/dishonored-2-eguide/the-supernatural-arts/shared-abilities
- Sonido del poder: en D1 resultaba molesto a la larga por fuerte y agresivo; el de D2 es más etéreo. SIN VERIFICAR: https://asoundeffect.com/dishonored-2-sound
- **Qué aprendemos**: los **conos de visión** y **tu propio ruido** son la información de sigilo más útil. El sonido de un modo que se usa mucho debe ser suave.

### 2.6 The Witcher 3
- Sentidos de brujo: rastros y pistas en rojo/amarillo. Un desarrollador de CDPR: «at the time it was really fresh», «we've kind of overcooked it by the end». VERIFICADA sólo el titular; quién lo dijo (Paweł Sasko según la búsqueda): SIN VERIFICAR. https://www.gamesradar.com/games/rpg/cd-projekt-dev-defends-the-witcher-3s-overdone-witcher-sense-clue-mechanic-at-the-time-it-was-really-fresh-even-if-weve-kind-of-overcooked-it-by-the-end
- **Qué aprendemos**: si el diseño **obliga** a usar el modo a menudo, cansa. El Estaño debe ser útil, no un requisito de misión.

### 2.7 Ghost of Tsushima
- Escucha enfocada: «Detect nearby enemies by sound», sin coste de puntos. Far Hearing amplía el alcance; Stealth Hearing va asociada. VERIFICADA: https://ghostoftsushima.wiki.fextralife.com/Focused+Hearing
- «slowed your movement and drew clear silhouettes of nearby enemies, even through structures». En Ghost of Yōtei: «That crutch is intentionally gone». No se cita al desarrollador. VERIFICADA: https://allthings.how/ghost-of-yotei-drops-focused-hearing-what-replaces-it/
- Alcance en metros: sin número publicado.
- **Qué aprendemos**: el coste más limpio de «escuchar» es **ralentizar al jugador** mientras escucha. Alcance corto por defecto, ampliable con progresión.

### 2.8 Horizon Zero Dawn (Focus)
- Muestra máquinas, puntos débiles y rutas de patrulla; la ruta sigue visible tras apagar el Focus. SIN VERIFICAR (twinfinite 403): https://twinfinite.net/guides/horizon-zero-dawn-how-to-see-machine-patrol-routes/
- **Qué aprendemos**: marcar una vez y que la información **persista** sin el modo activo reduce el tiempo que se pasa en él.

### 2.9 Shadow of Mordor (Visión espectral)
- «All Uruks and other hostile creatures will be clearly visible, often with a distinct outline.» Las mejoras amplían cuánto tiempo se mantiene y el área. No dice si atraviesa muros. VERIFICADA: https://www.ludo.guide/guide/shadow-of-mordor/getting-started/controls-ui/wraith-vision

### 2.10 Splinter Cell
- La luz fuerte aclara y distorsiona la visión nocturna en Chaos Theory; Double Agent la hace menos cegadora. SIN VERIFICAR (wiki fandom): https://splintercell.fandom.com/wiki/Night_vision
- **Qué aprendemos**: la ceguera por luz con gafas es el precedente directo de «sentidos aumentados con riesgo de sobrecarga». Es diegética y se entiende sin texto.

### 2.11 Thief (2014)
- Focus resalta tuberías trepables y velas que apagar, ralentiza el tiempo al robar y se mejora. VERIFICADA: https://en.wikipedia.org/wiki/Thief_(2014_video_game)
- Barra que se vacía rápido y se repone con amapolas; la comunidad lo recibió mal; se puede desactivar en opciones. SIN VERIFICAR (Destructoid 403; resúmenes de reseñas): https://www.destructoid.com/hocus-focus-one-of-thiefs-newest-systems-is-optional/
- **Qué aprendemos**: un recurso que se gasta rápido y se repone con objetos recogidos frustra. Los puristas quieren poder apagarlo.

### 2.12 Mark of the Ninja
- Nels Anderson: «there's a visualization, a spreading blue ring that says exactly how far that noise will reach»; «clarity was the point». VERIFICADA: https://www.gamedeveloper.com/design/reinventing-stealth-in-2d-with-i-mark-of-the-ninja-i-
- Lo que el personaje no ve, el jugador tampoco lo ve; los sonidos enemigos se muestran igual que los del jugador. VERIFICADA: https://en.wikipedia.org/wiki/Mark_of_the_Ninja
- **Qué aprendemos**: mostrar **tu propio ruido** (radio real) y los sonidos ajenos como anillos vale más que ver a todos a través de paredes. Es información de sistema, no visión de rayos X.

### 2.13 Styx
- Shards of Darkness: modo que observa «from the perspective of possible threats»; «It is free to activate». Enemigos rojo, aliados verde, recogibles amarillo, objetos que hacen ruido azul. VERIFICADA: https://www.gamepressure.com/styx-shards-of-darkness/talents/z89e7c
- Blades of Greed: talento «Keen Vision» que muestra enemigos a través de muros. SIN VERIFICAR (resumen de búsqueda, guía de Epic).
- **Qué aprendemos**: marcar en otro color los objetos **que hacen ruido** es información de sigilo barata.

### 2.14 Sobrecarga sensorial: ceguera y pitido
- **Rainbow Six Siege (Ubisoft)**: opciones para «reducing the intensity of bright flashes», «a dark mode for bright flashes», «Configurable tinnitus sound effect of explosions and stun grenades», rango dinámico que baja los sonidos más fuertes. VERIFICADA: https://news.ubisoft.com/en-us/article/r2MFilRathMnz0nZ3zosN/rainbow-six-siege-accessibility-spotlight
- **Call of Duty**: opción «Reducir sonido de acúfeno» (MW2, apagada por defecto; BO6 la cambia por un sonido más apagado); color del destello blanco→negro en MW2, tomado de Battlefield 2042. SIN VERIFICAR (la página de CoD no respondió; GamesRadar truncado).
- **Far Cry**: no encontré fuente sobre su pitido. SIN VERIFICAR / sin dato.
- Duraciones exactas de ceguera o sordera: sin número publicado en las fuentes leídas.
- **Cómo se comunica**: pantalla blanca (u opcionalmente negra), pitido agudo, audio del mundo apagado que vuelve poco a poco. **Accesibilidad**: siempre hay opción para suavizar el destello y el pitido.

---

## 3. Qué aprendemos para el Estaño

Principios extraídos:
1. **Ver a todos a través de muros, lejos y casi gratis rompe el sigilo** (Arkham Asylum; Hitman WoA «makes the game much easier»). Nuestro 110 m está muy por encima de cualquier alcance publicado (TLOU 10–30 m; Odyssey 30 m).
2. **Un temporizador se siente mal** (Rocksteady). Mejor un coste en movilidad o en el mundo.
3. **El límite más usado es «se apaga al correr o pelear»** (Syndicate, Mirage, Black Flag) o «ralentiza» (Tsushima).
4. **La información de sistema (tu ruido, conos, ruido ajeno) sirve más al sigilo que las siluetas** (Mark of the Ninja, Dishonored 2).
5. **La información que persiste reduce el tiempo en el modo** (Black Flag, Unity, Horizon).
6. **Accesibilidad**: alcance ajustable, audio con tono según altura, mantener/alternar, suavizar destellos y pitido.

### Propuestas numéricas (para probar; ninguna es dato de otro juego salvo donde se cita)

| # | Propuesta | Valor | Base |
|---|---|---|---|
| P1 | Estaño encendido (pasivo): bruma, exposición, oído como hoy. **Contorno sólo con línea de visión**, sin relleno a través de muros. Alcance del contorno | 60 m (hoy 110) | Arkham City «realidad aumentada» (SIN VERIFICAR); Mark of the Ninja: lo que no ves, no lo ves |
| P2 | Escuchar (mantener): siluetas **a través de muros** sólo de quien haga ruido o esté dentro del radio | 25 m por defecto; opción de accesibilidad 10–30 m | TLOU 10–30 m; Odyssey 30 m |
| P3 | Barrido de escucha: el radio crece desde 0 hasta el máximo | 1,5 s por defecto; opción 1–5 s | TLOU 1–5 s |
| P4 | Coste de escuchar en movilidad: velocidad | ×0,5; no se puede correr; se corta al correr, atacar o recibir daño | Tsushima; Syndicate/Mirage; Revelations |
| P5 | Persistencia: al soltar escuchar, la última posición conocida queda como «eco fantasma» | 4 s, apagándose | Unity (marcas persisten), Syndicate (fantasmas) |
| P6 | Tope de siluetas a través de muros | 4 a la vez (las más cercanas o ruidosas) | Black Flag: tope de 10. Además limita llamadas de dibujo en HD 620 |
| P7 | Coste de reserva | Pasivo 0,4 u/s (sin cambio); escuchar +0,6 u/s (total 1,0 u/s, unos 100 s de escucha continua con 100 u) | Propio; evita temporizador visible pero pone presión |
| P8 | Riesgo en el mundo, ruido | Mantener aturdir 1 s a ≤ 10 m de 42 m. **Mientras escuchas**, el umbral sube: aturde a ≤ 20 m y dura 2 s | Splinter Cell (sobrecarga de sentido aumentado). Valores propios |
| P9 | Riesgo en el mundo, luz (sin avivar) | Con Estaño encendido, una luz fuerte nueva en pantalla (farol de guardia a < 8 m, relámpago, puerta a la calle) da deslumbramiento suave: exposición pico ×3 que vuelve a ×1,6 en 0,8 s, sin perder control | Splinter Cell NVG. No requiere avivar |
| P10 | Información de sistema con Estaño encendido: **anillo del propio ruido** (radio real de cada paso o golpe) y anillos de ruidos ajenos | Siempre visible con Estaño | Mark of the Ninja |
| P11 | Contramedida enemiga (más adelante, con progresión) | Inquisidor/guardia con bronce o ruido que «satura» la escucha en 15 m | Inhibidor de Arkham Knight (SIN VERIFICAR) |
| P12 | Dificultad alta | Quita las siluetas a través de muros; deja ecos de sonido y anillos | TLOU2 Grounded; Absolution Experto (SIN VERIFICAR) |

### Integrar escuchar sin chocar con Ctrl (Foco de Acero/Hierro)
- **Recomendación**: la propia tecla del Estaño hace las dos cosas. **Pulsar** (< 0,25 s) enciende/apaga el Estaño. **Mantener** (≥ 0,25 s) escucha; si el Estaño está apagado, mantener lo enciende y escucha a la vez. Al soltar, vuelve al estado previo.
  - Base: TLOU separa mantener/alternar en el mismo botón (VERIFICADA).
  - Ctrl queda sólo para Foco de Acero/Hierro. Se evita el conflicto ahora que todos los metales arden a la vez.
- Si el director insiste en Ctrl: Ctrl mantenido = escuchar **sólo si** no hay objetivo de Acero/Hierro bajo la mira. Es frágil: el jugador no sabe qué hará Ctrl. No recomendado.
- Mando (más adelante): la misma lógica en un botón (pulsar/mantener), como R1 en TLOU.
- Opción de accesibilidad: escuchar en modo alternar (TLOU).

### Rendimiento (HD 620)
- Con P1 (sin relleno a través de muros fuera de escucha) y P6 (tope de 4), el coste extra sólo aparece al mantener escuchar. Objetivo a medir: ≤ +20 llamadas de dibujo con 4 siluetas. No medido.

### Accesibilidad mínima
- Alcance 10–30 m y barrido 1–5 s ajustables (TLOU).
- Ping de audio con tono según altura (TLOU).
- Mantener/alternar para escuchar.
- Color de silueta configurable (el azul #008CFF puede confundirse con el agua o el cielo nocturno; no probado).
- Opciones: suavizar el deslumbramiento (destello oscuro, como Siege) y el pitido del aturdimiento (como Siege y CoD).
- Opción para quitar el aturdimiento y el deslumbramiento por completo.

### Qué evitar
- Temporizador visible de «X s de visión» (Rocksteady).
- Misiones que obliguen a usar el Estaño a menudo (Witcher 3).
- Barra que se vacía muy rápido y se repone con objetos raros (Thief 2014, SIN VERIFICAR).
- Sonido de activación fuerte en un modo que se usa mucho (Dishonored, SIN VERIFICAR).

---

## 4. Huecos y fuentes bloqueadas
- 403: twinfinite.net (Horizon), destructoid.com (Thief), primagames.com (Dishonored 2), fandom.com (Hitman, Splinter Cell, TLOU, Dishonored). Marcado SIN VERIFICAR.
- blog.hyperx.com no resuelve en esta red. callofduty.com no respondió (30 s).
- Artículos truncados: PC Gamer (Thief, Splinter Cell Blacklist), GamesRadar (Arkham City, MW2 flash).
- Sin número publicado: alcance base del modo escucha TLOU, Visión de Águila, Instinto, Escucha enfocada, Focus de Horizon; duraciones de flash/pitido en Siege.
