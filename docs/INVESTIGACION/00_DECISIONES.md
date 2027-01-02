# Investigación de metales — decisiones del director (encargo)

Fecha: 2026-12-08. Build base: rama `ccr-ad371ab5-exuw6g` (Pass 25 + alomancia dinámica).
Fuente: tres rondas de preguntas al director en esta sesión. Este documento es el encargo de la
investigación; lo que diga aquí el director manda sobre la biblia (`docs/BIBLIA/`) y sobre los
documentos anteriores.

## Qué es esta investigación
- Comparar lo que hace el juego hoy con lo que hacen los juegos de éxito, metal a metal, en este
  orden: **Acero, Hierro, Estaño, Peltre**. Después, un documento de **controles** de todo el juego.
- **Solo investigación, nada de programación.** Se pueden ejecutar todas las pruebas de Godot 4.7.2 y
  sondas de medición desechables fuera del repositorio.
- El resultado **analiza la biblia, borra lo que no sirva, amplía y mejora lo que sirva**.
- Al terminar, la investigación pasa a ser la referencia del proyecto. No es inquebrantable: se pueden
  seguir proponiendo ideas nuevas.
- Formato libre, pero otra IA debe entender sin ambigüedad qué se quiere hacer. Usar los códigos de la
  biblia (P01–P12, S-AC-xx, S-HI-xx, S-ES-xx, S-PE-xx, R01–R30) para decir qué se cambia.
- Cada metal lo cubre todo: mecánica, cámara, HUD, sonido y animación.

## Prioridades del juego
1. **Sigilo**, 2. **combate**, 3. **moverse**.
- La biblia no se contradice: siempre habrá algo que hacer en el aire (P02), pero el juego tiene
  mecánicas de sigilo y el sigilo manda.
- Diversión por encima del realismo. Se puede sacrificar física si hace el juego más divertido.

## Fuentes válidas
Charlas GDC, entrevistas y postmortems oficiales, reseñas y guías. Los foros cuentan **si hay
consenso**. Si un juego no listado aporta algo útil, se investiga también. Lo único que importa es que
todas las mecánicas funcionen juntas, sin solaparse.

Referentes acordados para Acero (y base para los demás):
- Moverse: Marvel's Spider-Man 1 y 2, Just Cause 3/4, Titanfall 2, Attack on Titan 2, Gravity Rush 2.
- Empujar objetos y enemigos: Star Wars Jedi: Survivor, Control, Half-Life 2.
- Poderes en ciudad: inFAMOUS Second Son.
- Sigilo: Dishonored 1 y 2, Batman Arkham (modo depredador), Mark of the Ninja, Hitman,
  Assassin's Creed, Splinter Cell: Chaos Theory, Metal Gear Solid V.
- Combate: Assassin's Creed IV: Black Flag (ver Peltre). Curación: Dark Souls (Estus).
- Estaño: The Last of Us Part II (modo escucha).

## Reglas generales
- **No existe avivar en ningún metal.** Se quita toda mecánica de avivado (Peltre incluido). El Foco
  (Ctrl con Acero/Hierro, tiempo bala) no es avivar y no entra en esta regla.
- **No existe el arrastre de Peltre** (no se implementa).
- Las reservas de todos los metales llegarán más adelante; no son parte de esta investigación.
- Habrá un sistema de progresión, pero más adelante. La investigación puede anotar qué partes serían
  desbloqueables, sin diseñar el sistema.
- Teclado y ratón primero, ergonómico y cómodo. Cada propuesta debe poder pasarse a mando.
- Coste en el equipo objetivo (i3-7100U + Intel HD 620, 60 FPS a ~720p): dar el coste estimado de cada
  propuesta.

## Acero
- Sirve para **sigilo, combate y moverse**, sin mecánicas que se solapen. Debe estar **bastante
  asistido**: no es un juego de moverse, es de sigilo.
- **Monedas:** se lanzan como proyectil con **Shift + clic izquierdo** (controles contextuales).
  - El daño depende de **dónde impacta** la moneda. **Puede matar.** Un **cadáver encontrado da la
    alarma**: el sigilo decide cuándo matar.
  - Una moneda lanzada **rompe las lámparas** (crear oscuridad).
  - Se empieza con **100 monedas** (finitas). Hecho en el código el 2026-12-08:
    `scripts/allomancy/traversal_controller.gd` (`infinite_test_coins = false`,
    `starting_coin_count = 100`).
  - Recuperar monedas **no es una mecánica de sigilo**: se recuperan al pisarlas, al tirar de ellas
    con Hierro o al tocarlas de cualquier forma.
- **Masa:** el resultado depende del tamaño del guardia, del personaje y de lo empujado.
  - **Empujar a un guardia más pesado que tú no hace nada** (decisión de diseño). Más adelante el
    personaje dirá algo como «no puedo con él»; por ahora, nada.
  - El peso del protagonista lo decide la investigación.
- **Apuntado:** investigar primero los modos de apuntado para este proyecto; el director elige después.
- **Ciudad:** se añaden **tapas de alcantarilla fijas** (nunca se levantan) como anclas de metal en el
  suelo. La investigación incluye la densidad y la colocación del metal.
- **Enemigos:** investigar el canon de los tipos de enemigo y hacer una tabla de qué pasa al empujar o
  tirar de cada pieza (porra, casco, armadura, escudo) de cada tipo.

## Hierro
- Se mantiene pulsado: el primer fotograma fija el objetivo, el tirón dura mientras se mantiene y
  soltar corta la fuerza conservando la velocidad.
- **Atraer enemigos:** Shift + clic derecho. Lo que pasa depende de **qué parte** se tira (no se
  arrastra al guardia entero como hoy).
- **Posarse** en farolas y aleros para vigilar desde arriba es un verbo central del sigilo (gárgolas de
  Batman).
- **Q + E a la vez:** el director no sabe qué aporta; investigar si sirve o sobra.

## Estaño
- **Base:** quemar Estaño deja la bruma casi desaparecida (valores actuales: bruma ×0,07, siluetas a
  110 m, oído ×2,4). Los valores anteriores (×0,35, 75 m, ×1,6) pasan a ser un **ajuste de
  accesibilidad**.
- **Siluetas:** como The Last of Us Part II.
- **Escuchar es una mecánica del Estaño**, no un sistema aparte: con el Estaño ardiendo, **Ctrl mantenido
  escucha** (igual que Ctrl es el Foco con Acero/Hierro elegidos). F deja de escuchar.
- **Riesgo** (aturdimiento por luz o ruido al quemar): lo decide la investigación.

## Peltre
- Sin avivar y sin arrastre. **Sin consecuencias**, a priori.
- Sirve para **cargar y esconder cuerpos** y para **derribos silenciosos**.
- **Combate cuerpo a cuerpo como Assassin's Creed IV: Black Flag.**
- **Frasco de Peltre = Estus de Dark Souls.**

## Frascos
- **Cada metal tiene su propio frasco, distinto de los demás.** El de Peltre funciona como el Estus.
  El frasco único actual (+45 a todos los metales) desaparece.

## Controles
- Todo el esquema contextual debe funcionar, no solo Shift. Investigar todos los juegos con este tipo
  de controles.
- Que Shift + clic choque con correr es aceptable si el modo contextual está bien hecho.

## Ronda del 2026-12-09 (tras el informe de Acero; manda sobre lo anterior)
- **Controles: se intentará E-2** (Q/E = moverse; clic izquierdo y derecho = actuar sobre enemigos,
  objetos y lámparas; Shift solo corre). Condición: todo debe encajar y **el jugador debe sentir que
  usa Acero en cada interacción que en el canon es de Acero**. Sustituye a Shift + clic de los
  apartados de Acero y Hierro.
- **«Aplastar» (clic en el aire sobre un guardia de debajo): aplazado.** Antes hay que investigar
  **cómo distingue el jugador entre empujar (a un guardia o un objeto) y lanzar una moneda** con E-2.
  Aplastar se decide después de resolver eso.
- **Métrica extra de Acero aceptada:** distracciones limpias **≥ 80 %**. Rechazadas: parpadeo del
  marcador ≤ 0,5/s y muertes que acaban en alarma 30–60 %.
- **Apuntado de travesía:** «Asistido» por defecto; «Al soltar» y «Retícula» como opciones del menú.
- **Capa de bruma: eliminada por completo** del personaje y de la figura de reserva (código y biblia).
  Queda pendiente cómo distinguir al jugador de un NPC sin ella.
- **Empujar frente a lanzar moneda con E-2** es una cuestión de **Acero**: se resuelve como anexo de
  `01_ACERO.md` antes de empezar Hierro. Hecho el 2026-12-09 (anexo). Respuesta del director:
  - No elige todavía entre C (moneda en F) y B' (todo en el clic): pide **analizar cómo implementar un
    sistema de apuntado**.
  - **Daño por zona: se mantiene.** El canon no separa moneda de señal y puñado de combate; los libros dicen
    «puñado» por epicidad.
  - **Aplastar sigue aplazado.** Antes hay que revisar en el canon cuánto metal llevan los guardias y dónde.
  - Análisis del sistema de apuntado: hecho el 2026-12-09 (anexo B de `01_ACERO.md`); falta la decisión del director.

## Ideas del director en estudio (2026-12-09, sugerencias; no son decisiones)
- **Apuntado fusionado con el Foco**, y **sin teclas para encender y apagar metales**: un metal se activa al
  elegirlo en la rueda.
- **Foco mal planteado:** el jugador no debe ir más rápido que el mundo durante el Foco. En su lugar, al
  elegir qué hacer, una ayuda que lo «lance» en la nueva trayectoria: el Foco es un sistema para redirigirla.
- **«Foco de combate» en el clic derecho:** mantener el clic derecho apunta; el clic izquierdo lanza la
  moneda; Q y E hacen su acción de combate sobre lo apuntado. Pidió los contras.
- Respuesta a las tres ideas: anexo D de `01_ACERO.md` (2026-12-09). Recomienda el Foco que redirige y
  E-3 (clic derecho apunta) con condiciones; falta la decisión del director.
- Siguiente paso pedido: revisar en el canon qué metal llevan los guardias y dónde. Hecho el 2026-12-09
  (anexo C de `01_ACERO.md`); falta la decisión del director.

## Ronda del 2026-12-09, tarde (manda sobre todo lo anterior)
- **Foco de travesía (Ctrl):** jugador y mundo igual de lentos (×0,05); al soltar con un ancla elegida, la
  velocidad gira hacia el nuevo empuje conservando la rapidez, más el golpe del ancla. Sin límite de tiempo.
- **E-3 aprobado con condiciones:** clic derecho mantenido = Foco de combate (apuntar, FOV 30°). Apuntando,
  clic izquierdo = moneda y Q/E = empujar o atraer la pieza apuntada. Sin apuntar, el clic izquierdo no hace
  nada. Opción «alternar» y preajuste «moneda en F». Atraer enemigos pasa a «apuntar + E» (sustituye a
  «Shift + clic derecho» del apartado Hierro).
- **Metales en la rueda (todos se alternan):**
  - Cualquier metal se enciende o se apaga desde la rueda, y pueden arder todos a la vez: lo elige el jugador.
  - Encender Acero o Hierro activa su vista (las líneas azules) y consume poco; usarlos (empujar, tirar)
    consume algo más.
  - Los demás metales también se encienden y apagan en la rueda. Desaparecen las teclas de encender y apagar.
- **Metal de los guardias:** tres familias (mucho metal, poco metal, sin metal), anexo C de `01_ACERO.md`.
- **Aplastar: aprobado, solo contra la familia con mucho metal** (coraza o casco).

## Ronda del 2026-12-09, noche: Hierro (manda sobre todo lo anterior)
- **Posadero y colgadero aprobados:** posadero = llegas agachado y quieto encima; colgadero = colgado de una
  mano, sin gastar mientras cuelgas; Espacio sube si hay borde. El marcador muestra pie o mano.
- **Guardia más pesado que tú (Hierro): no pasa nada**, como el Acero («PESADO» tachado). Se descarta la carga
  canónica hacia él.
- **Desarmar aprobado:** con el guardia desprevenido, apuntar + E sobre arma, casco o bolsa la arranca y llega
  a tu mano; el guardia queda desarmado y en sospecha, sin aturdir. Al guardia ligero no se le arrastra.
- Detalle: `docs/INVESTIGACION/02_HIERRO.md` y S-HI-01 a S-HI-07 de la biblia.

## Ronda del 2026-12-09, noche: Estaño (manda sobre todo lo anterior)
- **Bruma con Estaño:** deslizador de 0 a 1 en Opciones; lo elige el jugador (0 = sin bruma, 1 = igual que
  sin Estaño; por defecto 0,07). Sustituye al ajuste de accesibilidad ×0,35.
- **Siluetas aprobadas:** encendido, contorno solo de lo que se ve, hasta 60 m; a través de paredes solo
  escuchando: quien hizo ruido, a ≤ 25 m, máximo 4.
- **Color de las personas:** blanco cálido (#F2E6C8); el azul queda para el metal.
- **Ctrl con Estaño:** en el suelo escucha; en el aire es el Foco de travesía. F deja de escuchar.
- Detalle: `docs/INVESTIGACION/03_ESTANO.md` y S-ES-01 a S-ES-06 de la biblia.

## Ronda del 2026-12-09, noche: Peltre (manda sobre todo lo anterior)

- **Combate «como Black Flag»:** se refiere al combate general del juego, no solo al Peltre. Referente: el Black Flag
  de 2013, el único que el director ha jugado. Los números de `04_PELTRE.md` (ventana 0,30 s con Peltre y 0,20 s sin
  él, cadena de 2, como mucho 2 atacantes) son el punto de partida y se ajustan al jugar.
- **El Peltre no cura.** Curar es del frasco de Peltre (40 % de golpe, tipo Estus). Retira la curación del Peltre
  encendido.
- **Las manos no matan:** los derribos solo dejan inconsciente. Matar va con la moneda.
- **Frascos:** bolsa común de cargas (4 al empezar, máximo 12) repartida en los refugios, con 3 ranuras activas
  (Peltre fija y 2 a elegir). Sustituye al frasco único de +45 a todos los metales.

## Ronda del 2026-12-09, noche: Controles (manda sobre todo lo anterior)

- **Contraataque en R**, solo cuando hay icono sobre el enemigo. El clic derecho solo apunta.
- **Golpe:** clic izquierdo sin apuntar con un enemigo que te ha visto a ≤ 2,5 m; lejos no hace nada.
- **Frascos en la rueda**, al estilo de Red Dead Redemption 2 y GTA VI: se marca el frasco en la rueda y se pulsa
  R (o clic izquierdo). No hay teclas 1–3 ni G para beber.
- **Mando:** el mapa propuesto no se aprueba todavía; se decide al probarlo con un mando.
- **F = la tecla del cuerpo:** derribar a un guardia desprevenido, coger o soltar un cuerpo y, apuntando, lanzarlo.

## Ronda del 2026-12-10: frascos, duraciones y curación (manda sobre todo lo anterior)

- **Frascos:** 4 en total es demasiado poco. **Un frasco por metal**; Acero y Hierro comparten uno. Habrá una
  economía: el refugio **no** rellena los frascos (a priori; está por investigar). **Todo frasco llena la barra al
  máximo.**
- **Duraciones según el canon:** el Peltre es el que más rápido arde (0,4 u/s, ≈ 4 min); el Estaño de los que más
  duran (0,12 u/s, ≈ 14 min). Acero y Hierro siguen infinitos de momento.
- **Curación que gasta Peltre en proporción** (sustituye a «el Peltre no cura»): 0,5 u de Peltre por punto de vida,
  solo con Peltre encendido y tras 5 s sin daño. **Sin Peltre no te recuperas.**
- **Derribo:** desde cualquier lado mientras el guardia no te haya detectado; la luz cuenta. Agachado no te
  «nota» a 2 m.
- **Cuerpos:** la velocidad depende del peso y del Peltre. Cargado levita, arrastrado va por el suelo.
- **Despertar:** el despertado grita (25 m), los dos buscan 45 s y la zona queda atenta 2 min.
- **Interfaz estilo Assassin's Creed:** maqueta aprobada en lo general; pendiente de programar.
- **Estrangular y golpe seco se fusionan** en un solo derribo (el director delegó la elección): una pulsación de F,
  1,5 s (0,8 s con Peltre), ruido 4 m.

## Ronda del 2026-12-10, noche: minimapa, techos y salto con moneda

- **Minimapa 3D como Watch Dogs** (S-UI-11): hecho. Estaba desactivado en Luthadel desde el pase 21.
- **Techos sin colisión:** los de cuatro aguas (343) tenían una caja oculta que se hundía 0,5–1,5 m bajo el tejado
  visible. Ahora llevan losa + pirámide convexa. Chimeneas y detalles siguen sin colisión (menor).
- **Salto con moneda «como un jetpack»** (sustituido el 2026-12-16, ver «Ronda del 2026-12-16 (3)»): el empuje venía del apoyo sostenido (70 % del peso, 1 s). Ahora golpe
  24 m/s y apoyo 35 % durante 0,4 s; +9 m/s horizontales (S-AC-04).

## Ronda del 2026-12-10: limpieza de la interfaz (S-UI-12)

- Estilo «mínimo diegético»; quitar la tira inferior izquierda (monedas junto a los metales, solo al cambiar o
  apuntar); panel de teclas solo con lo que cambia; metales como barras con glifo, sin textos, frascos en la rueda.
- Marcadores solo forma y color; impacto como anillo; mensajes abajo al centro; vida por bordes de pantalla;
  retícula: punto siempre.
- Minimapa redondo y difuminado con guardias que te detectan, guardias oídos con Estaño y objetivos.
- Paleta de pocos colores con significado; rueda al mismo estilo; zona y pistas al nuevo estilo; icono de perfil;
  detección igual con el estilo nuevo; depuración oculta salvo F3.

## Ronda del 2026-12-10, tarde: tras jugar (Acero y Hierro primero)
Manda sobre lo anterior.
- **Salto con moneda:** cuanto más se mantiene Espacio, más alto: un toque ≈ 14 m; 0,5 s ≈ 24 m; 1 s ≈ 32 m;
  2 s ≈ 43 m; máximo ≈ 44 m. Golpe 30 m/s, apoyo 0,75 del peso que se desvanece en 2,8 s (la velocidad nunca
  sube tras el golpe: no es un jetpack).
- **Acero en el aire:** el empuje gira su rumbo hacia donde mira la cámara, hasta 35° de la línea del metal, sin perder altura (solo cambia la dirección horizontal).
- **Alcance de Acero y Hierro:** 35 → 50 m (mantener hasta 57 m). La curva de fuerza conserva su forma de 35 m.
- **Peltre y caídas:** el Peltre de la reserva (encendido o no; los frascos no cuentan) paga la caída por encima
  de ~12 m: 45 m ≈ 8 u. Lo que no alcanza, es daño. Sin Peltre: daño desde ~12 m.
- **Fallos:** el hombro ya no cuenta como cabeza (se mide la distancia a la línea de tiro); un guardia caído
  deja de vigilar (su aviso desaparece).
- **Estaño:** siluetas blanco cálido a la vista hasta 60 m; a través de paredes solo escuchando, quien hizo ruido
  (≤ 25 m, máx. 4). Deslizador «Bruma con Estaño» 0–1 en Opciones (por defecto 0,07).
- **Civiles:** si te ven pelear, lanzar una moneda o cargar un cuerpo, gritan (los guardias a ≤ 25 m acuden) y
  huyen 8 s. No pelean.
- **Animaciones:** tu golpe (Punch_Jab), contraataque y derribo (Punch_Cross); porrazo del guardia
  (Sword_Attack), golpe recibido (Hit_Chest) y caída (Death01).

## Ronda del 2026-12-10, madrugada
- «PESADO»: no pasa nada; más adelante el personaje dirá que el enemigo es demasiado pesado.
- Buscador: 9.º guardia, en el Barrio noble.
- Sangre: los demás guardias siguen el rastro.
- Economía de frascos: comprarlos (viales y polvo de metal) a un contacto y fabricarlos; se pagan con las mismas monedas que lanza el Acero; tope 6 por tipo (10 con mejoras). Métricas: el director no las decidió («no sé»).

## Métricas
- Fija: **menos de 1 objetivo no deseado por minuto.**
- Acero: distracciones limpias **≥ 80 %** (aceptada el 2026-12-09).
- Hierro: llegadas silenciosas **≥ 90 %** y captura **≥ 95 %** (aceptadas el 2026-12-09).
- Estaño: escucha dosificada **10–30 %**, guardias localizados **≥ 70 %** y silueta **≥ 16 px** a 60 m y 720p (aceptadas el 2026-12-09).
- Controles: reasignación **al 100 %** y primer uso correcto **≥ 80 %** (aceptadas el 2026-12-09). Rechazada:
  sin acordes obligatorios.
- Peltre: derribos limpios **≥ 85 %** y huida **≥ 60 %** de las alertas (aceptadas el 2026-12-09). Rechazada:
  cuerpos hallados 20–50 %.
- Cada documento de metal propone 2 o 3 métricas candidatas sacadas de lo que miden los referentes. El
  director elige.

## Delegado a la investigación
- Peso del protagonista.
- Riesgo del Estaño.
- Mejor opción de controles contextuales (incluido Shift + clic).
- Si Q + E a la vez sirve.
- Con E-2: cómo se distingue empujar de lanzar una moneda (de ello depende «Aplastar»). Va en Acero.

## Entregables
`docs/INVESTIGACION/01_ACERO.md`, `02_HIERRO.md`, `03_ESTANO.md`, `04_PELTRE.md`, `05_CONTROLES.md`,
más los cambios a `docs/BIBLIA/`. Cada documento: qué hace hoy el juego (medido), qué hacen los
referentes (con fuente), brecha, propuesta con números iniciales y prioridad, coste en la HD 620 y
métricas candidatas.

## Ronda del 2026-12-10, noche

- **Enemigos:** el director pide basarlos en el canon con una proporción jugable. Investigación en
  `research_notes/Enemigos canónicos/enemigos_canon.md` (sin citas literales: Coppermind y 17thshard dieron
  403, Google Books 429). Aplicado: 5 soldados, 1 matabrumas, 1 Ojo de Estaño y 1 Bruto de Peltre en el
  distrito. Buscador (Bronce, S-ES-06), Lanzamonedas, obligadores e Inquisidores quedan para más adelante.
- **Regla «PESADO» (S-AC-12 R2):** sin decidir. Hoy todos los guardias con metal se empujan como si pesaran 70 kg.
- **Muerte del jugador:** todo vuelve a empezar (muertos e inconscientes se levantan en su puesto, recuperan
  casco y porra, y las farolas rotas se arreglan).
- **Director (2026-12-10):** todos los Brutos son pesados; solo los enemigos simples (soldados) llevan armadura
  de metal; apuntado avanzado, no solo cabeza-brazo-pierna; daños menos rígidos, con referentes (GTA VI y
  otros). GTA VI (salido el 19-11-2026) no tiene su sistema publicado; la base es TLOU2 (GDC 2024), los
  archivos de armas de GTA V y RDR2. Aplicado en S-AC-10 (ver la fila de estado de `04_ACERO_HIERRO.md`).

## Ronda del 2026-12-10, optimización
Medido en este contenedor con renderizado por software (llvmpipe), no en la HD 620; sirve para comparar capas, no como cifra absoluta. Vista de la plaza, escala 3D 0,8:
- Bruma volumétrica: ~40 % del fotograma (26 de 67 ms). Bajar sus pasos a la mitad ahorra ~6 ms; el bucle de farolas dentro de la bruma no cuesta nada medible.
- Glow: 6–12 ms. Niebla del entorno, halos de farola, luces de farola, ceniza y HUD: 0–5 ms cada uno (dentro del ruido).
- Scripts (CPU, sin pantalla): ~9 ms en total; ningún script pasa de ~1,7 ms.

Decisiones del director:
- Calidad Media: la bruma baja de 6 a 4 pasos. Alta sigue con 8 y Baja con 4.
- Glow: se queda en Media (solo Baja va sin glow).
- Por defecto: Media con resolución automática, como hasta ahora.

## Ronda del 2026-12-11
- Inicio: la partida empieza siempre en un tejado (director: «tejado siempre»).
- Ropa del jugador: **pendiente**. Prueba en Blender (túnica, pantalón, botas, guantes y capucha sacados del cuerpo del maniquí, con sus pesos): sigue las 43 animaciones, pero parece un traje o armadura de tela, sin pliegues, y el cuerpo asoma al moverse. Ropa de calidad pide modelado a mano o un personaje ya vestido. El script de la prueba no está en el repo.
- Efectos para la demo: estela cálida tras las monedas rápidas, chispas cuando una moneda rebota en metal (coraza, casco) y salpicadura oscura cuando hiere, y ceniza también de noche (en el canon cae siempre sobre Luthadel).
- Misión de demo (director: «Adelante» a la lista de jugabilidad): robar el libro de cuentas de la Fortaleza Venture (marca dorada en el minimapa) y alejarse 80 m sin ningún guardia en combate. Al terminar, resumen con tiempo, detecciones, muertes y derribos. Morir la reinicia. Dos guardias nuevos vigilan el libro y el patio.
- Lanzamonedas enemigo: en combate se queda a distancia (hasta 35 m) y dispara una moneda cada 1,8 s (14 de daño). Empujar con Acero una moneda que pasa a 5 m o menos la devuelve a quien la lanzó. Uno patrulla el patio de la Fortaleza Venture; la ciudad pasa a 12 guardias.
- Ronda de pruebas del director (2026-12-11, tarde):
  - Inicio: tejado plano de 17×17 m en (160, 16, −75), con cielo libre en las cuatro direcciones (sonda: ninguna pared a menos de 39 m a la altura de los ojos), mirando hacia la Fortaleza Venture.
  - Visión de Acero: el mundo ya no se oscurece ni pierde color; solo aparecen las líneas azules.
  - Golpes: el número para noquear escala con el peso del guardia (base 3, o 2 con Peltre, × peso/60 kg): soldado 5 (3 con Peltre), bruto 6 (4), vigía y alomántico 4 (3). Contraataque sin cambios.
  - **Modos de combate (pendiente, director):** 1 = puños, 2 = dagas, 3 = monedas. Ocupan las teclas 1–3, hoy libres.
  - Pasos: cada clip de locomoción mide al cargar la velocidad de sus pies (caminar 0,91 m/s, trote 3,04, sprint 4,41, agachado 0,71; corregido el 2026-12-25: medía también el tiempo en el aire, y son 0,98, 5,88, 8,98 y 0,72) y se reproduce a la velocidad del cuerpo (×0,5–×2); el sonido del paso sale cuando el pie de la animación toca el suelo. Agachado (2,5 m/s) queda topado en ×2: los pies aún patinan un poco.
  - Silueta del Estaño: los NPC aplican la pose de reposo al crearse (no más T-pose).
  - Apuntado: FOV 42° y cámara a 3 m más al hombro (30° y 2,2 m mareaban); fuera el anillo de ruido sobre el suelo; un aro pequeño marca el punto exacto de impacto; la moneda se dibuja de 4,4 cm (antes 32 cm).
  - Acero en el aire: la elección por intención sube 20° (30° cayendo) para preferir metal que empuje hacia arriba; metal bajo los pies buscado hasta 50 m.
  - Minimapa: iconos más grandes con borde oscuro; objetivo fuera del mapa como flecha en el borde con su distancia.
  - Menos señales (director: «la cantidad tan absurda de señales también es ruido visual»): marcadores de Acero/Hierro solo en el aire, apuntando, con la Visión o mientras Q/E actúan; arcos de detección solo para guardias fuera de pantalla; nombre de zona solo la primera vez; «Escuchar» en el panel solo las 3 primeras veces; fuera «F1 · controles».
  - Lanzar moneda: gesto de la mano, tintineo y estela dorada de la mano al punto de impacto.
  - Pendiente: el cuerpo del jugador semitransparente al apuntar no funciona en el renderer Compatibility (la transparencia de malla no tiene efecto); haría falta un material propio.

## Ronda del 2026-12-11, rendimiento

- Renderer: **Forward+** (antes Compatibility). Si el equipo no tiene Vulkan, Godot vuelve solo a Compatibility. F8 alterna entre los dos para comparar.
- **Ceniza eliminada** por completo: ni partículas que caen ni ceniza depositada en tejados y calles.
- **Distancia de dibujado** como deslizador en Opciones > Gráficos (×0,5 a ×2), multiplica los alcances del preset.
- **LOD:** los personajes ya lo tienen (importación del GLB). En la ciudad se probó el LOD automático y no cambia nada: son cajas y el fotograma entero ronda 60 000 triángulos, así que no se aplicó.
- Diagnóstico: con F3 abierto, las teclas 1–4 apagan bruma, halos, glow y luces de farola.

## Ronda del 2026-12-16: ruido visual y Godot 4.8

- Director: «YO SÉ QUE ESTOY CAMINANDO»; los anillos de tus propios ruidos (pasos, aterrizajes) ya no se dibujan, con o sin Estaño. Con Estaño solo quedan los anillos de ruidos fuertes ajenos a menos de 40 m.
- El anillo de impacto de una moneda solo aparece si hay un guardia dentro de su radio (es decir, si el ruido sirve de algo).
- El panel de controles ya no dice «Corriendo · te oyen a 18–24 m»: solo «Correr».
- Bruma: fuera el tramado por píxel (`jitter_strength = 0`). Se veía como una rejilla sobre toda la imagen (sin TAA nada lo suavizaba); sin él no se aprecian bandas en la ciudad.
- Motor: Godot 4.8 (estable desde el 2026-12-10), por Trail3D para las estelas de monedas y acero.

## Ronda del 2026-12-16 (2): combate legible

El director: «SIENTO TODO EL COMBATE MUY MAL». Respuestas a las preguntas de combate y lo que se eligió a partir de ellas.

- **Vida** («estilo Souls o Assassin's Creed, elige la mejor referencia para cada cosa»):
  - La del jugador es una barra fina arriba a la izquierda, como en Dark Souls. Su ancho sigue a la vida máxima. Solo se muestra en combate, herido o justo tras un golpe, y se desvanece después, como en Assassin's Creed.
  - La del guardia es una barra corta sobre la cabeza, como en Dark Souls. Aparece mientras pelea contigo o durante 6 s tras recibir un golpe, a menos de 30 m.
  - En ambas barras, el trozo recién perdido queda en claro y se vacía con retraso.
  - Esto sustituye a «vida por bordes de pantalla». Los bordes rojos se quedan como aviso de daño y de vida crítica.
- **Ritmo** («estilo Arkham»):
  - El guardia corre para acercarse y camina los últimos 6 m (2,2 m/s).
  - La preparación del porrazo pasa de 0,55 s a 0,85 s, con la R visible todo ese tiempo.
  - La R se agranda y se aclara justo cuando pulsarla funciona.
  - La ventana de contraataque pasa de 0,20 s a 0,35 s, y a 0,45 s con Peltre. El multiplicador de Opciones se mantiene.
  - Un contraataque sin Peltre lo desarma y lo deja abierto 1,6 s.
- **Reacción** («no cada ataque lo tambalea, combate dinámico; investiga y elige»): aguante (*poise*) de Dark Souls y Elden Ring.
  - En combate, cada golpe gasta aguante: 100 en un guardia, 220 en un bruto. Un puñetazo gasta 40 y una moneda 45; el bruto recibe menos.
  - Mientras el aguante aguanta, el golpe le hace daño y se echa un instante hacia atrás, pero sigue peleando y no pierde el porrazo que preparaba.
  - Al romperse el aguante, se tambalea y pierde el porrazo.
  - El aguante se rellena tras 2,5 s sin recibir golpes.
  - Siempre tambalean: un golpe que no vio venir (fuera de combate), el contraataque y las monedas a pierna, rodilla, casco o mano. Así, apuntar a sitios concretos sigue teniendo sentido.
- **Moneda** («estela visible, ayuda de apuntado, la estela será azul eléctrico»):
  - La estela de la moneda es ahora un Trail3D azul eléctrico. Sustituye a la estela dorada.
  - La ayuda de apuntado funciona como el magnetismo de bala de Halo y Gears: si fallas por menos de 3° a un guardia, la moneda va a su pecho. La cámara nunca se mueve sola, para no marear.
  - La ayuda se puede quitar en Opciones → «Ayuda de apuntado (moneda)».

## Ronda del 2026-12-16 (3): salto con moneda y Acero

- **Salto con moneda** (director: «que se sienta poderoso, instantáneo, no con velocidad constante»):
  - Todo es la patada inicial (30 m/s). Mantener Z ya no da apoyo sostenido; ese apoyo era lo que daba la sensación de velocidad constante.
  - La subida frena con gravedad ×1,6, y ×3,2 si sueltas Z o Espacio. Arriba flota un momento (gravedad ×0,5 mientras la velocidad vertical está por debajo de 3 m/s) y luego cae.
  - Medido en la ciudad: 24 → 17 → 11 → 4 m/s en un segundo; cumbre a unos 17 m manteniendo la tecla y a unos 9 m con un toque.
  - Sustituye a «cuanto más mantienes, más alto, hasta ~45 m».
  - La cámara da una sacudida al despegar. Ya no suena el zumbido; el director pondrá el sonido.
- **Acero, elegir el anclaje según adónde quieres ir** (director: «cuando quiero ir hacia un lugar pulsando Q, no se elige un anclaje apropiado»):
  - Si la mira está sobre un sitio a 6–60 m, el Acero predice el empuje de cada uno de los 4 mejores candidatos por intención (con el mismo modelo que el arco de predicción) y elige el que te deja más cerca de ese sitio.
  - Para cambiar de anclaje, el nuevo tiene que dejarte al menos 2 m más cerca.
  - Si la mira no está sobre nada, la elección por intención funciona como antes.
- **Ver adónde vas y no perder el impulso:**
  - Mientras Q empuja, se ve el arco punteado de lo que queda del empuje, terminado en el anillo de aterrizaje. Antes solo salía con Ctrl o al apuntar con la opción «Acero al soltar».
  - En vuelo a más de 12 m/s te sigue una estela azul tenue (Trail3D).
  - Pendiente: que la cámara se coloque detrás de la dirección de vuelo. No se ha hecho, para no marear, hasta que el director lo pruebe.
- **Elevación del empuje:** no se ha forzado. El director pidió investigar si quedaba realista. En el canon, la altura sale de empujar metal que está por debajo de ti (Vin y Kelsier empujan monedas o anclajes bajo los pies). La elección por destino ya prefiere ese metal cuando miras hacia arriba, así que de momento no se añade una elevación artificial.

## Ronda del 2026-12-16 (4): Godot 4.8 aplazado; empuje compuesto

- **Godot 4.8 aplazado** (director: «desactiva todo lo que tenga que ver con Godot 4.8 por ahora; déjalo marcado para activar luego»):
  - El proyecto vuelve a 4.7.2; el commit `7193455` es la migración que habrá que rehacer.
  - Las estelas Trail3D (de la moneda y del jugador) quedan apagadas con `GODOT48_TRAILS = false`. Para encontrarlas: `grep -rn GODOT48 scripts`.
  - Mientras tanto, la moneda deja un trazo azul corto, sin estela.
- **Empuje compuesto** (director: «¿y si puede utilizar más de un anclaje con Steel?»; en el canon, Vin y Kelsier se dirigen empujando varios metales a la vez):
  - Al pulsar Q, el Acero añade hasta 2 anclajes y reparte entre todos la fuerza de una línea, para que la suma apunte a tu intención. La patada también sale en esa dirección.
  - Solo se usa si mejora en al menos 6° la dirección del anclaje principal solo.
  - La elevación sale de un metal por debajo de ti, como en los libros, sin inventar una elevación.
  - Funciona también desde el suelo.
  - Sustituye al haz, que solo sumaba metales que empujaban hacia el mismo lado. El trípode para flotar sigue teniendo prioridad cuando se forma.
  - El arco de predicción durante el empuje usa la suma de todas las líneas.
  - Pendiente: que las líneas se dibujen más gruesas según la fuerza de cada una (no se ha hecho para no añadir ruido visual).

## 2026-12-16 (5) — Estaño y Escuchar fusionados: canon con jugabilidad

- El Estaño no ve a través de las paredes: **oye**. Detrás de una pared, una persona solo aparece como el eco de su último sonido, que se apaga en 7 s (4 s corriendo). Sustituye a la decisión del 2026-12-08 de ver siluetas a través de las paredes.
- Pasos hasta 75 m; respiración hasta 20 m (35 m escuchando); a menos de 6 m siempre se oye. El ruido de fondo acorta los alcances.
- Escuchar es quedarse quieto con el Estaño (0,35 s), sin tecla. Ctrl queda siempre para el Foco.
- Aspecto: fantasma blanco cálido con borde luminoso y un destello que sube por el cuerpo con cada sonido; al escuchar, la imagen se desatura un poco y los bordes se oscurecen (referencia: modo escucha de The Last of Us Part II).
- Fuera las marcas de suelo en el origen de cada sonido al escuchar (ruido visual).

## 2026-12-16 (6) — Dirección de arte: pictórico al estilo de Arcane

- El director elige el estilo pictórico de Arcane (parecido en general, no solo en color) y pide iterar con capturas.
- Tres pases a pantalla completa:
  1. **Pinceladas** (`painterly_paint.gdshader`): filtro Kuwahara ponderado sobre la escena sólida, con bordes ondulados y los puntos de luz conservados. Es el pase caro: se apaga en calidad baja (`"paint_strokes"` en los presets).
  2. **Tinta** (`ink_outline.gdshader`): contornos violeta oscuro a partir de la profundidad (siluetas) y las normales (pliegues, solo de cerca); se desvanecen con la distancia y la bruma los suaviza.
  3. **Color y lienzo** (`painterly_post.gdshader`, bajo la interfaz): sombras verde azulado y violeta-magenta, luces naranja, más saturación, contraste nocturno, manchas de pintura y degradado de encuadre con viñeta.
- Luz de contorno fría que solo ilumina al jugador (capa 20), para que sea el foco del plano.
- Ciudad: manchas de color cálidas y frías, chorreones de hollín y pie de muro sucio en `city_painted.gdshader`.
- Noche: ambiente verde azulado (antes azul marino), bruma más fría y más resplandor alrededor de las luces.
- Coste medido en render por software (solo comparativo): 8,5 → 5,6 fps con todo; las pinceladas son ~60 % de ese coste.

## 2026-12-16 (7) — Arquitectura pintada

El director autorizó modificar todo lo que tenga que ver con la arquitectura para acercar la ciudad a Arcane. Las paredes dejan de ser cajas lisas: el shader de la ciudad (`city_painted.gdshader`) pinta hiladas de sillares con un tono distinto en cada bloque, zonas de revoque caído donde asoma ladrillo con el borde del revoque más claro, e hiladas de tejas en los tejados inclinados. Todo ese detalle se desvanece entre 14 y 38 m para que las juntas no parpadeen a lo lejos. La geometría gana alféizares y dinteles en todas las ventanas, balcones de hierro pequeños (con colisión, se puede pisar en ellos) en algunas ventanas de las plantas altas, letreros colgantes sobre las tiendas y bajantes con embudo en las esquinas. Los adornos usan su propio generador aleatorio (`_deco`), así que añadirlos no mueve ningún edificio ni ningún anclaje de metal.

## 2026-12-16 (8) — Optimización de los pases pictóricos

Medido con el arnés: la CPU no es el cuello de botella (física 3–6 ms, unas 105 llamadas de dibujo y 40 000 triángulos); el coste está en los pases a pantalla completa. Cambios sin efecto visible: los tres pases que leen la pantalla (pinceladas, color final y foco de escucha) ya no piden mipmaps de la pantalla, que Godot generaba cada fotograma sin que nadie los usara; el filtro Kuwahara de las pinceladas lee 16 muestras bilineales por píxel en vez de 36; la tinta se salta las siete lecturas restantes donde ya no dibuja (cielo y lo que queda a más de 60 m); el color final, que corre a la resolución de la ventana y no a la del 3D, toma su ruido de una textura en vez de calcular doce senos por píxel. En render por software el juego pasa de 4,0 a 4,4 fps con todo encendido; en la HD 620 está sin medir.

## 2026-12-17 — Bruma sin colores; bruma y resplandor más baratos

El director no quiere la bruma de colores. Las nubes violeta y verde azulado venían del virado del color final, que mezclaba dos tintes de sombra con un ruido de pantalla y teñía la bruma, que es casi toda gris; la saturación de 1,4 lo exageraba. Ahora la bruma es blanco-gris neutra, como en los libros (`mist_color` 0,33/0,335/0,34), el segundo tinte de sombra ya no es violeta y el virado apenas toca los píxeles grises, así que la bruma conserva su color mientras las sombras de las paredes siguen frías y las luces cálidas. Optimización: la marcha de la bruma se corta en cuanto ya es opaca, y el resplandor usa como nivel más alto el 3 en vez del 5 (Godot desenfoca todos los niveles hasta el más alto en uso; el nivel 3 recoge el peso de los que se quitan).

## 2026-12-17 — Disco negro y línea del Acero

El disco negro que aparecía delante de la cámara tras un empuje eran las motas de bruma de la sensación de velocidad (`speed_feel.gd`): con mezcla alfa, dibujadas sobre el pase de la bruma, alguna salía como un círculo negro. Ahora se suman a la imagen (mezcla aditiva), así que solo pueden aclarar, nunca oscurecer. Por el camino se corrigieron dos `pow()` con base negativa, indefinidos en GLSL y capaces de dar NaN: la onda del empuje en la bruma (`mist_volume.gdshader`) y la banda que recorre el eco del Estaño (`tin_silhouette.gdshader`). La línea del Acero hacia un metal que queda detrás de la cámara ya no cruza la pantalla hasta la esquina: se corta a medio camino entre el pecho y la cámara y se desvanece, como un hilo que se va detrás de ti. El arnés gana `pick X Y` y `pick dark _` (qué objetos cubren un punto de la pantalla) y `canvas 0|1`.

## 2026-12-17 — Latón y Cinc; puñado de monedas

El director pidió funciones jugables y eligió, por este orden, metales primero: Latón (aplacar) y Cinc (encender), inspirados en el sistema de Condiciones de Vampiro: Réquiem. Las reglas están en la biblia (`07_ZINC_LATON.md`, sección «Implementado»). La decisión de fondo: como en los libros, el Cinc no fabrica una emoción concreta, enciende la que ya hay, así que la misma tecla da furia a un guardia aburrido y miedo a uno inquieto; y no hay avivado, de modo que la versión «evidente» del poder la delata el Buscador, que siente los pulsos. Para el combate pidió lo más vistoso que fuera fácil de hacer bien: el puñado de monedas (V mientras apuntas), cinco monedas en abanico de 20° que se comportan cada una como una moneda apuntada normal. Esconder cuerpos ya existía (cargar con F y meterlos en contenedores), así que no se tocó.

## 2026-12-17 — Latón y Cinc, versión canon

Tras revisar la primera versión contra los libros (más o menos un 60 % canon), el director pidió rehacerla más fiel. Cambios: efecto de zona suave sobre todos los guardias cercanos, más fuerte sobre el de la mira (en los libros se aplaca a grupos); un empujón forzado al apuntar con clic derecho, rápido pero que la víctima nota (los libros: si se fuerza, se nota); la emoción dura solo mientras se empuja y lo que persiste son las decisiones del guardia (antes eran estados con temporizador, una idea de Vampiro: Réquiem); la furia ya no lleva al guardia adonde apuntas (el canon no dirige a nadie), sino a lo último que oyó; y la palabra sobre la cabeza solo se ve con el Estaño encendido: sin él se lee al guardia por su forma de andar. Reglas completas en `07_ZINC_LATON.md`.

## Ronda del 2026-12-17 — misión con profundidad y filtro
- Filtro (director: «hay cosas que me parecen un filtro y se ve feísimo»; marcó «Color y contraste»): el pase de color final se suaviza. Tinte 0,45 → 0,18, saturación 1,4 → 1,08, contraste 1,22 → 1,06, sin aplastar negros, viñeta 0,35 → 0,2 y degradado de encuadre casi neutro. Pinceladas, tinta y grano no cambian.
- Misión del libro de cuentas ampliada (director: «no solo la amplíes, mejórala y dale profundidad»; los cuatro caminos, alarma, retos e información previa):
  - El libro ya no está en el patio: está en la contaduría, un edificio de 14 × 12 m pegado a la cara oeste de la Fortaleza Venture.
  - Cuatro entradas, una por metal: la puerta oeste con dos centinelas (Latón y Cinc), la claraboya con marco de hierro y un Ojo de estaño en el tejado (Acero), un desagüe oscuro de 18 m desde el sur con un guardia de ronda y un hueco para esperar (Estaño), y la puerta de servicio norte, de madera podrida con cerrojo de hierro, que se rompe con Peltre o tirando del cerrojo con Hierro (0,6 s).
  - Información previa: escuchando (Estaño, quieto) a menos de 30 m de los centinelas mientras están tranquilos, se oyen cuatro rumores, uno cada 4,5 s. El primero dice dónde está el libro y mueve la marca dorada del portón de la Fortaleza al libro; los otros tres delatan una entrada cada uno. Entrar en la contaduría también revela el libro.
  - Alarma: al coger el libro suena la campana; todos los guardias a menos de 150 m registran la contaduría (en guardia durante un minuto) y dos soldados más entran por el portón.
  - Resumen final: tiempo, por dónde entraste, rumores oídos y cuatro retos opcionales: Fantasma (nadie te vio), Sin sangre (ningún muerto), Sombra (nadie derribado) y Rápido (menos de 4:00).
  - La ciudad pasa a 15 guardias (17 tras la alarma). La prueba de coste mide ahora el presupuesto por guardia (0,5 ms / 12).

## Ronda del 2026-12-17 — la rueda completa: Bronce y Cobre
- Bronce (director: «será un sistema de progresión»): oyes los pulsos de los alománticos enemigos a través de las paredes, solo mientras queman, hasta 60 m. Cada metal late a su ritmo: Acero y Hierro rápido (0,45 s), Peltre y Estaño 0,7 s, Bronce y Cobre 1 s, Cinc y Latón lento (1,3 s). La lectura progresa con los segundos oyendo pulsos y se guarda entre partidas: nivel 1, todas las ondas iguales; nivel 2 (60 s), cada metal con su color; nivel 3 (180 s), color y nombre del metal.
  - Quién pulsa hoy: el Buscador siempre (Bronce), el Lanzamonedas en combate (Acero) y el noble aplacador mientras te aplaca (Latón). Desde el 2026-12-29, también el Ojo de Estaño (Estaño) y el Bruto en combate (Peltre).
- Cobre (director: las tres opciones): mientras arde, ningún Buscador nota tus metales; eres inmune al Latón y al Cinc enemigos; y tu nube (12 m) oculta a quien esté dentro, también a tu propio Bronce (como Vin antes de aprender a atravesar nubes). Desde el 2026-12-29 no arden a la vez: encender uno apaga el otro.
- Buscador canon (director: «cualquier metal y tener en cuenta nube de cobre»): nota cualquier metal que quemes a menos de 30 m; Acero, Hierro y Peltre, a menos de 50 m. Con Cobre, nada.
- Noble aplacador (director): nuevo tipo de enemigo, `aplacador`. Si sospecha de ti y estás a menos de 18 m (a través de paredes), te aplaca con Latón: andas y corres al 65 %. No pelea: en combate se queda a distancia aplacándote. El Cobre te protege. Uno pasea por el patio de la Fortaleza Venture; la ciudad pasa a 16 guardias.
- Siguiente (director): «cuando terminemos la rueda, quiero que me hagas una lista muy muy muy extensa de preguntas» para pulir a la vez toda la IA enemiga y todos los metales.

## Ronda del 2026-12-17/18 — microgestión de metales e IA (34 tandas de preguntas)
El director pidió preguntas sobre todo lo que tiene que ver con los metales y la IA enemiga, incluso lo ya hecho, y pidió programar al terminar. Estas decisiones sustituyen a las anteriores donde choquen.

### Progresión: árbol de habilidades
- Árbol con una rama por pareja de metales. Los ocho metales funcionan desde el principio en su forma básica.
- Puntos mixtos: usar un metal da puntos de su rama; maestros, libros y exploración dan puntos generales. Las misiones no dan puntos.
- Hay más nodos que puntos en una partida (orientativo: un 60 %): cada partida es una build. Sin redistribución.
- Los puntos se gastan meditando: quieto en un sitio seguro, sin guardias cerca.
- Los árboles de Acero y Hierro se definen más adelante.

### Bronce
- Se ve una onda saliendo de cada alomántico que esté quemando, a través de las paredes y en toda la zona (como el escáner de Watch Dogs, solo para alomantes). La posición exacta se ve siempre.
- Solo visual, sin sonido.
- Nivel básico: solo el pulso, todos iguales. La escalera del árbol: ritmo por metal → color → nombre, más un nodo de intensidad (distinguir «quemando tranquilo» de «a punto de usar su poder»). Nadie aviva, tampoco los enemigos.
- La progresión por segundos oyendo pulsos (60 s y 180 s) queda retirada.
- Gasto: el canon no da cifras; se intuye bajo.

### Cobre
- Un vial dura una misión entera (más de 30 min), como los ahumadores del canon.
- La nube es invisible; solo un icono indica que está activa. Radio canon: lo que cubre un edificio (sin verificar), 12 m de base.
- Básico: oculta tus pulsos (también los de Latón y Cinc que uses con el Cobre encendido) y reduce el Latón y el Cinc enemigos a un tercio. Nodos: nube más grande e inmunidad completa.

### Buscador
- Simétrico al jugador: oye cualquier metal que quemes en toda la zona, salvo con Cobre.
- Al oírte avisa a los demás e identifica el metal. Pelea como un soldado. Quema Bronce siempre.

### Latón y Cinc (tuyos): estilo Watch Dogs 2
- La rueda del ratón alterna la pareja externa activa: Acero/Hierro ↔ Latón/Cinc. Se quita el cambio manual de anclaje con la rueda.
- Con Acero/Hierro y sin apuntar, 1–3 cambian el modo de combate. Con Latón/Cinc y apuntando (clic derecho), 1–4 son las acciones mentales sobre el guardia apuntado, mostradas en una pestaña contextual abajo a la derecha (que también dice la pareja activa y sirve para objetos).
- Acciones: calmar sospecha, avivar curiosidad (va al último ruido; con una moneda de distracción va más rápido y más lejos), avivar miedo (huye, se esconde o grita según su moral) y apagar las ganas de pelear (según su moral: se rinde o solo duda).
- El foco exige ver al guardia. La zona suave (Q aplaca, E enciende con Latón/Cinc activo) es un nodo del árbol.
- Tiempo: canon, gradual (unos segundos). Precio fijo por acción: medio, 8–15 unidades, más si es fuerte.
- Riesgos: el Buscador lo oye (salvo Cobre) y los efectos fuertes se notan y dejan al guardia receloso. Funcionan siempre, también en combate, con más o menos efecto según la IA.
- Se retiran la palabra sobre la cabeza (las emociones se leen solo en el cuerpo) y el empujón forzado con clic derecho.

### Estaño
- Escuchar se quita: el Estaño es pasivo.
- Básico: pasos a 25 m; los nodos llevan el alcance a 50 y 75 m y añaden la respiración.
- Debilidades jugables: una luz fuerte cerca vela la imagen 1 s y quita las siluetas lejanas; un ruido fuerte cerca deja 2 s sin ecos y con un pitido. Apagar el Estaño a tiempo lo evita todo; un nodo lo reduce.
- Rumores de la misión: con Estaño, a menos de 30 m; sin Estaño, a menos de 8 m.

### Peltre
- Deuda en lugar de «sin arrastre» (elegida tras el análisis pedido por el director): solo crece con esfuerzo duro y con los golpes recibidos, no con el tiempo encendido. Al apagarlo: poca deuda, nada; media, jadeo y algo más lento unos segundos; mucha, tambaleo de 2–3 s. Andar tranquilo con el Peltre encendido la va saldando.
- Mejora el cuerpo entero (fuerza, equilibrio, aguante, dolor, curación), no solo la fuerza. El equilibrio en cornisas y vigas es básico con Peltre.
- Ruido según lo que hagas: andar y aterrizar, más silencioso; correr a tope o golpear, igual o más.
- Se nota en la postura, el paso y un leve cambio de imagen.
- Nodos: aguante del dolor, curación rápida, reflejos, caídas altas (amortiguar una caída gasta Peltre; el nodo gasta menos), carga pesada y aguante.

### Acero y Hierro
- El arco de predicción y el anillo de aterrizaje se ven siempre al mantener Q.
- Hierro básico: tirarte hacia un anclaje, traer objetos sueltos y quitar armas.

### Monedas y economía
- Las monedas son tu dinero: una bolsa con lo que tienes, de un solo tipo. Se ganan con trabajos, robando o quitándoselas a Lanzamonedas. Lanzarlas gasta dinero; las lanzadas se recogen (al pasar o con Hierro) y las perdidas se pierden.
- En combate: daño según zona, distancia y armadura; mientras la empujas acelera y se guía un poco (canon), y si la sueltas cae. Ayuda suave al apuntar.
- Tecla propia para lanzar una moneda de distracción.
- Viales y metales al empezar una misión: pendiente de una investigación con propuesta.

### Combate (lo más incómodo hoy según el director)
- Modelo Arkham mejorado: combo con un botón, contraataque (R), alomancia dentro del combo (casco, porra), monedas dentro del combo y bloqueo. Te atacan uno o dos a la vez; los demás rodean y esperan.
- Cada golpe: pausa de impacto, sacudida y sonido, y reacción del cuerpo en la zona golpeada.
- Combate complejo: el daño depende de la zona del cuerpo y de la armadura. Los guardias bloquean y esquivan. El número de golpes se fija comparando otros juegos.
- Fin de una pelea: inconsciente, rendición, huida o muerte. Lo que es letal en un consciente es letal en un inconsciente (moneda a la cabeza, golpe en el suelo).
- Dagas de cristal (canon), letales y silenciosas, con un combo propio.
- Tu vida: barra estilo Souls; se cura con Peltre y descansando. Al morir, punto de control.
- Animaciones: libre elección de fuente mientras el zip siga por debajo de 20 MB.

### IA enemiga
- Estilo: legibilidad y justicia de Mark of the Ninja con las muchas soluciones y el castigo moderado de Dishonored (elección de Claude, pedida por el director). Rutas fijas con pequeñas variaciones.
- Zonas restringidas (como Assassin's Creed o Watch Dogs), marcadas en el minimapa en rojo y en el mundo. Fuera, canon: los guardias ignoran a los nacidos de la bruma mientras no se metan con ellos.
- Alerta de zona en 3 niveles (tranquila, inquieta, en alerta con campana y refuerzos) que baja sola con el tiempo.
- Vista: la bruma densa corta más la vista. Miran arriba solo si sospechan. Conos de visión de todos los guardias cercanos en el minimapa.
- Detección estilo Far Cry: una barra que se llena junto a la mira, apuntando al guardia, con color por estado, pulso de cámara y música al ser descubierto. Sustituye a «?» y «!».
- Moral y refuerzos: la bajan ver alomancia, ver caer a compañeros, estar solo y el Cinc; la suben el grupo, un alomántico aliado y el Latón enemigo.
- Coordinación: el que te ve grita y atrae a otros; te buscan repartidos; en combate te rodean; si la cosa escala, campana de zona.
- Cuerpos: a un inconsciente lo despiertan y le preguntan; si te vio bien da información sobre ti, si no, solo cuenta lo que pasó. Con un muerto, solo busca quien lo encontró, sin información. Los inconscientes despiertan solos tras varios minutos.
- Sin turnos de patrulla. Memoria durante la noche: el sitio donde te vieron, que eres alomántico, y puertas u objetos alterados.
- Frases cortas en texto; sin voces grabadas. Una sola dificultad, cuidada.
- Tipos:
  - Inquisidores: se diseñarán, pero aún no entran en el juego.
  - Matabrumas: armas sin metal y ataque en grupo, según el canon.
  - Bruto: lanza objetos, salta alto y aguanta golpes.
  - Lanzamonedas: se mueve con Acero, te empuja y se queda sin monedas.
  - Ojo de estaño: ve en la bruma, se aturde con ruidos fuertes y se le puede deslumbrar.
  - Noble aplacador: ya no te ralentiza. Calma tu urgencia (tu indicador de detección se ve menos) y calma a sus guardias (les sube la moral).
- Los alománticos enemigos tienen metal limitado solo en combate.

## Combate cuerpo a cuerpo, primera tanda (2026-12-18)

Aplicación de la sección «Combate» de la ronda anterior. Lo que no está aquí sigue pendiente (alomancia y monedas dentro del combo, dagas, rendición y huida por moral, barra de vida estilo Souls, puntos de control).

- **Animaciones.** Se añaden 22 animaciones de la Universal Animation Library 2 de Quaternius (CC0, mismo esqueleto que el modelo) en `assets/characters/ual2_combat.res`, aparte del modelo, que no se toca. Pesan 0,45 MB. Se usan gancho, bloqueo, retroceso al recibir, golpe a la cabeza, rotura de guardia, levantarse del suelo y dos tajos de porra más, que se alternan con el que ya había.
- **Combo con un botón.** El clic izquierdo, sin apuntar, golpea al guardia que esté en la dirección en que te mueves (o hacia donde mira la cámara) a menos de 5,5 m. Si está lejos, te lleva hasta él, como en Arkham. Los golpes alternan directo, cruzado y gancho. Una pausa de más de 1,2 s reinicia el combo.
- **Zona por la mira.** La mira decide dónde cae el golpe: cabeza, brazo, pierna o tronco. Si la mira no está sobre el guardia, el golpe va al pecho.
- **Daño.** Cada golpe llena el aturdimiento del guardia, y a 100 cae inconsciente. Fuera de la pelea, ese aturdimiento se le pasa poco a poco. Golpes para tumbar a un soldado, con referencia en Arkham (3–5), Sleeping Dogs (5–8) y Black Flag (4–6):
  - tronco, unos 6;
  - cabeza sin casco, 4;
  - cabeza con casco, 8 (tres golpes al casco se lo quitan);
  - por sorpresa o de espaldas, 3;
  - con Peltre, 4.
  - Los guardias ligeros caen antes. El Bruto aguanta unos 16 golpes (10 con Peltre).
- **Efectos por zona.**
  - Cabeza sin casco: siempre lo tambalea.
  - Tres golpes al brazo de la porra: la suelta.
  - Tres golpes a las piernas: cojea y deja de perseguir.
  - Golpes al tronco: le gastan más el aguante.
  - Con la guardia rota recibe un 40 % más.
- **Defensa de los guardias.** Bloquean o esquivan los golpes que ven venir, según el tipo. El Matabrumas bloquea mucho; el Lanzamonedas y el aplacador esquivan más; el Bruto nunca esquiva. Si golpeas siempre con el mismo ritmo, te leen y bloquean más. Un bloqueo corta el combo; varios bloqueos le rompen la guardia y queda abierto.
- **Turnos (Arkham).** Como mucho dos guardias te atacan a la vez. Los demás te rodean a unos 3,4 m. Tras cada tajo, el guardia cede el turno.
- **Bloqueo del jugador.** Mantener R fuera de la ventana del contraataque es ponerse en guardia: el golpe que recibes hace un 30 %. Pulsar R en la ventana sigue siendo el contraataque. El Bruto rompe tu guardia.
- **Sensación de impacto.** Cada golpe tiene una pausa de 60–90 ms, una sacudida de cámara según el resultado y un sonido propio (golpe, golpe fuerte, bloqueo, esquiva). El guardia reacciona según la zona: golpe a la cabeza, retroceso o rotura de guardia.
- **Remate.** Lo letal en un guardia de pie lo es también en el suelo. Una moneda a la cabeza o al cuello de un inconsciente lo mata. Un golpe a la cabeza de un inconsciente lo mata solo con Peltre: sin Peltre, las manos siguen sin matar.

## Combate cuerpo a cuerpo, segunda tanda (2026-12-18)

Respuestas del director a cuatro preguntas, y lo que se hizo con ellas. Sigue pendiente el modo 3 (monedas) de las teclas de modo, cuyo comportamiento no está decidido: hoy las monedas rápidas salen con el toque de clic derecho.

- **Golpe alomántico dentro del combo** (elegido: «Q/E durante el combo»). Con un combo en marcha (al menos un golpe en la ventana del combo) y un guardia a mano:
  - Q empuja su casco contra la cara. Es un golpe muy fuerte que lo tambalea y le quita el casco.
  - E le arranca la porra de la mano.
  - Cada uno gasta 6 de Acero o de Hierro y solo funciona si el guardia lleva metal; el Matabrumas no lleva.
  - Quien lo recibe sabe ya que eres alomántico. Fuera del combo, Q y E funcionan como siempre.
- **Moneda dentro del combo** (elegido: «toque de clic derecho»). Un toque corto de clic derecho, de menos de 0,22 s, con el combo en marcha lanza una moneda al pecho del guardia hostil más lejano hacia donde miras, hasta 25 m. Gasta una moneda de la bolsa y el combo sigue. Mantener el clic derecho sigue siendo apuntar.
- **Dagas de cristal** (elegido: «letales siempre»). La tecla 1 vuelve a los puños y la 2 cambia a las dagas, sin apuntar y con F3 cerrado; con F3 abierto, 1–4 siguen siendo diagnóstico. El combo de las dagas es más rápido (0,22 s entre golpes) y de menos alcance (te acercas hasta 4 m en vez de 5,5 m).
  - Si la puñalada pasa su defensa, una al tronco, al cuello o a la cabeza sin casco mata en silencio.
  - Al guardia desprevenido lo mata siempre.
  - Contra el casco resbala y cuenta como un golpe.
  - Al brazo, le quita el arma; a la pierna, lo deja cojo. En ambos casos le quita 30 de vida.
  - Él bloquea y esquiva igual que contra los puños. La daga es de cristal, como en el canon: no se puede empujar.
- **Moral.** Valor entre 0 y 1. Parte de una base por tipo: Bruto 0,95, Matabrumas 0,85, soldado 0,7, Lanzamonedas 0,65, Buscador 0,6, Ojo de estaño 0,5 y aplacador 0,45.
  - La suben los compañeros que pelean a menos de 15 m, un alomántico aliado cerca y el Latón de un aplacador aliado.
  - La bajan estar solo, saber que eres alomántico (te vio empujar o tirar), el miedo de tu Cinc, sus heridas, el aturdimiento y estar desarmado. Ver caer a un compañero a menos de 20 m le da un susto que se le pasa despacio.
  - Por debajo de 0,3 huye a buscar ayuda: grita y corre unos segundos; luego todos los guardias en 40 m vienen a buscarte donde te vio.
  - Por debajo de 0,15, si está herido, aturdido o desarmado, se rinde.
- **Esperar refuerzos.** Un guardia solo que sabe que eres alomántico y tiene la moral por debajo de 0,6 no ataca: te rodea a 6 m y grita pidiendo ayuda cada 4 s, durante 10 s como mucho. Después ataca.
- **Puntos de control** (elegido: «hitos de misión»). Hay tres: el primer rumor oído, el momento de entrar en la contaduría y el momento de robar el libro. Al morir reapareces en el último, con lo conseguido intacto (rumores, libro). La alarma se calma, los refuerzos desaparecen y los guardias vuelven a sus puestos. Sin ningún hito, la misión empieza de nuevo, como antes.
- **Barras de vida.** Ya existían desde el 2026-12-16 (la tuya arriba a la izquierda y la del guardia sobre su cabeza).

## IA enemiga, primera tanda (2026-12-18)

Petición del director: «sigue con la IA enemiga». Respuestas de esta tanda: zonas restringidas «por ahora sólo la fortaleza Venture. Si es necesario modifica su arquitectura y crea una fortaleza real con progresión»; fuera de la zona provoca «atacarlos, alomancia a la vista, cuerpos y destrozos»; música «golpe + tambores».

- **Fortaleza Venture amurallada.** Una muralla de 7 m con púas de hierro (un ancla «Muralla» por tramo, para subir con Acero o Hierro) y estandartes rojo oscuro en la cara exterior rodea el patio y la contaduría. La progresión de entrada es: puerta principal con dos centinelas (`Keep_Gate_A` y `Keep_Gate_B`), muro por encima con Acero, desagüe bajo el muro suroeste (hueco de 2,8 m bajo un dintel) y poterna trasera rompible (`Venture_Poterna`). Los rumores siguen oyéndose desde fuera del muro oeste. Dentro patrullan el patio oeste, el lanzamonedas por el muro este y una ronda trasera: ahora hay 19 guardias en la ciudad.
- **Zona restringida** (`ai/restricted_zone.gd`). Dentro de los muros los guardias te desafían en cuanto te ven. Fuera, por canon, ignoran a un nacido de la bruma mientras no se meta con ellos: solo reaccionan si golpeas a alguien, rompes una caja, una puerta o un farol cerca (`note_trouble`, 30 m durante 5 s), te ven hacer alomancia o te ven cargando un cuerpo. Una pelea ya empezada sigue fuera de la zona.
- **Tres niveles de alerta por zona:** tranquila, inquieta (un guardia sospecha o empieza a pelear; ven un 25 % más rápido y miran a los tejados) y en alerta (una pelea de más de 6 s o la alarma del libro: suena la campana, todos los guardias de la zona buscan; ven un 50 % más rápido). Cada nivel baja solo: 90 s la alerta y 60 s la inquietud, mientras nadie pelee dentro.
- **Vista:** en la bruma su alcance baja a tres cuartos del normal (el Ojo de estaño no tiene ese tope). Un guardia tranquilo no mira hacia arriba (más de 30° y 2,5 m sobre sus ojos); sí lo hace sospechando, buscando, peleando o con la zona inquieta.
- **Indicador de detección estilo Far Cry.** Desaparecen «?» y «!» sobre las cabezas. Cada guardia que te está notando tiene una barra corta junto a la mira que apunta hacia él y se llena hacia fuera: blanca al sospechar, ámbar cuando está casi seguro y roja al pelear. Aparece también para los guardias que están en pantalla. Al ser descubierto (nadie peleaba y alguien empieza) hay un pulso rojo en los bordes de la pantalla, una sacudida de cámara, un golpe grave y un bucle de tambores que se apaga 4 s después de que nadie pelee. Se descartó el golpe de FOV por el mareo (ver `camera_rig.gd`).
- **Minimapa:** la Fortaleza aparece tintada de rojo y todos los guardias a menos de 70 m muestran su cono (el periférico más tenue, el nítido más marcado), blanco en calma, ámbar al sospechar y rojo en combate.
- **Frases cortas en texto** sobre el guardia, 2,6 s y solo a menos de 30 m: «¿Quién anda ahí?», «¡Alto ahí!», «¡Me rindo!», «¡Voy por ayuda!», «¡Eh! ¡Despierta!»…
- **Cuerpos.** Un inconsciente encontrado se despierta y se le interroga: si te vio (estaba peleando o casi seguro), dice qué eras («¡Un nacido de la bruma! ¡Fue por allí!» o «¡Fue un ladrón!»), ambos buscan donde te vio y quedan sabiendo si eres alomántico; si no te vio, solo cuenta que le golpearon por la espalda. Un muerto encontrado no da alarma: solo busca quien lo encontró, sin información. Un inconsciente al que nadie encuentra despierta solo a los 4 minutos.
- **Misión:** la alarma del libro usa la campana de la zona; morir o empezar de nuevo calma la zona.

## IA enemiga, segunda tanda (2026-12-18)

Petición del director: «sigue con la IA enemiga». Esta tanda aplica respuestas anteriores: memoria de la noche («sitio donde te vieron, que eres alomántico, puertas y objetos»), búsqueda repartida, duración de la búsqueda «analiza otros juegos» y distracción «lanzar una moneda, tecla propia».

- **Moneda para distraer (T).** Lanzas a mano, sin empujarla, una moneda hacia donde apunta la mira, a 18 m como mucho. Vuela en arco y al caer suena como una moneda disparada contra piedra: un guardia a unos 6 m va seguro a mirar y uno más lejos quizá solo sospeche. Cuesta una moneda, que luego se puede recoger. Si un guardia te ve lanzarla, oye que has sido tú (S-AC-14). Se eligió la T porque V, G y Z ya estaban ocupadas; se puede cambiar en controles.
- **Duración de la búsqueda según lo visto** (referencias: Assassin's Creed y Far Cry para la sospecha; Hitman y Dishonored para la persecución perdida; la fase de precaución de Metal Gear para el alomántico). Un ruido o un vistazo: 12 s como hasta ahora. Si te pierde tras una pelea: 40 s en un radio de 14 m. Si además sabe que eres alomántico: 60 s.
- **Búsqueda repartida.** Cada guardia que busca en la misma zona elige, de cinco puntos posibles, el más alejado de donde ya miran los demás, de modo que se abren en abanico sin coordinarse.
- **Memoria de la noche:**
  - El sitio donde te vieron pelear se recuerda (hasta 8 sitios). Cerca de él los guardias te ven un 30 % más rápido, y una patrulla que pasa a menos de 12 m se para dos segundos a mirarlo (como mucho una vez cada 30 s).
  - Una puerta o caja rota que nadie ha visto: el primer guardia que la ve dice «¿Quién ha roto esto?», sube la zona a inquieta y va a mirar. Los faroles rotos ya los vuelve a encender un guardia.
  - Si un guardia de la Fortaleza sabe que eres alomántico, la zona lo aprende: los soldados se quitan el metal (sin casco y sin nada que empujar ni tirar), uno grita «¡Un alomántico! ¡Fuera el metal!» y, 20 s después, llega un Matabrumas que patrulla la entrada.
  - Morir empieza una noche nueva: se olvida todo, los soldados vuelven a ponerse el metal y el Matabrumas llamado se va.

## IA enemiga, tercera tanda: tipos y metal limitado (2026-12-18)

Petición del director: «sigue con la IA enemiga». Aplica las respuestas sobre los tipos y el metal de los enemigos.

- **Metal limitado solo en combate.** Los alománticos enemigos (Ojo de estaño, Buscador, Lanzamonedas, aplacador y Bruto) queman sin límite en patrulla. En combate les dura unos 45 s, y la bolsa del Lanzamonedas tiene 15 monedas (disparos y saltos). Al agotarse pierden el poder, lo gritan («¡Se me acabó el metal!», «¡Mi peltre...!», «¡Sin monedas!») y les baja la moral: pelean a mano, huyen o se rinden. Lo recuperan al empezar una noche nueva.
- **Matabrumas** (canon de los libros: sin armadura, escudos grandes de madera, bastones y obsidiana, en grupos numerosos en la Fortaleza Venture y en la de Cett). Sin metal, como ya estaba. Solos no atacan: rodean con el escudo en alto y gritan «¡Matabrumas! ¡Conmigo!» cada 4 s, lo que atrae a los guardias que lo oyen. Atacan en cuanto otro guardia pelea a menos de 12 m. Cuando la Fortaleza descubre que eres alomántico llegan dos, no uno.
- **Bruto** (mientras le dure el Peltre):
  - Ningún golpe normal le hace tambalearse, ni siquiera a la cabeza: solo cuando le rompes la guardia.
  - Salta hasta tejados de 5 m de altura (a 9 m de distancia como mucho) para seguirte.
  - Si no te alcanza (estás en alto o a 7–16 m), te lanza una caja en arco: 25 de daño y te empuja. Bloquear con R reduce el daño a un tercio.
  - Sin Peltre es un soldado más.
- **Lanzamonedas:**
  - Sigue disparando monedas, ahora contadas.
  - Si estás en un tejado a menos de 16 m, salta con Acero (gasta una moneda).
  - Si estás a menos de 12 m, cada 6 s empuja las monedas de tu bolsa y te lanza hacia atrás (canon).
  - Sin monedas pelea a mano o huye.
- **Ojo de estaño:**
  - Ya veía en la bruma.
  - Un ruido seco y fuerte a menos de 6 m (golpe, moneda, cristal, campana) lo aturde 3 s. Una moneda lanzada con T junto a él sirve.
  - Un farol que estalla a menos de 7 m lo deja sin ver 4 s.
  - Sin metal pierde todo eso, también la vista en la bruma y el oído doble.
- **Noble aplacador:**
  - Ya no te ralentiza.
  - Mientras te aplaca, las barras de detección y el pulso se ven tenues: no notas el peligro.
  - Calma a sus guardias (les sube la moral) mientras aplaca o pelea y le dura el metal.
- **Buscador:** pelea como un soldado ligero, como ya hacía. Sin metal deja de oír los pulsos de Bronce.

## 2026-12-22 — «No me gusta»: aburrido y no parece Mistborn

El director jugó la versión `08d9c91`: sin errores mecánicos, pero no le gusta (combate, guardias, movimiento y aspecto); es aburrida y no parece Mistborn. Pidió arreglar eso antes de seguir con Latón y Cinc. Las capturas mostraron un maniquí desnudo, una bruma marrón que tapaba la Fortaleza y a un guardia a 3 m, y un inicio sin nada a la vista.

- **Personaje.** El director quitó la capa el día 9 porque el modelo no era bueno y preguntó si ahora se puede hacer bien. Hay una propuesta en el juego, **pendiente de su visto bueno**: capa de tiras simulada, capucha y ropa oscura. `character.glb` no se modifica: la ropa es una copia de su malla, algo más ancha.
- **Mar de bruma** (elegido por el director). Densa hasta unos 7 m de altura y casi limpia por encima de unos 20 m. Sustituye a la «bruma canónica» del 2026-12-08, que tapaba la ciudad desde el aire. La luz de los faroles ya no tiñe toda la calle de marrón. Lo que ven los guardias no cambia. Sin Estaño la ciudad se dibuja hasta 700 m (antes 170); el Estaño sigue ampliando sobre todo la distancia a la que se ven personas y objetos.
- **Inicio** (elegido: «solo un buen comienzo»). Tejado a unos 130 m de la Fortaleza Venture, mirándola, con las vidrieras encendidas y la hilera de faroles del Bulevar de Kenton como camino de anclajes.
- **Combate** (director: «pegar a un guardia un poco alejado me teletransporta»; «bien animado y pulido visualmente estaría bien»):
  - El acercamiento era un salto de hasta 4,4 m en un fotograma. Ahora es una embestida a 13 m/s, de 4,5 m como mucho, y el golpe cuenta al llegar.
  - Todo golpe cuenta 0,11 s después del clic, cuando llega el puño. Un clic hecho hasta 0,25 s antes de poder pegar no se pierde.
  - Con un enemigo a menos de 7 m la cámara se aleja 1,3 m y se abre a un lado, para que tu cuerpo no tape al guardia.
  - Cada impacto suelta polvo; si el guardia bloquea, chispas.
- **Coste** medido en render por software (solo comparativo): 5,4 → 4,9 fps en la calle y 5,7 → 5,1 en el tejado. En la HD 620 está sin medir.
- **Sin hacer:** los guardias y vecinos siguen siendo el mismo modelo con un filtro de color (decisión del 2026-12-08).

## 2026-12-22 — Estilo Arcane: cinco rondas de preguntas

El director pide pulir todo lo visual, siempre lo más optimizado posible, porque se prueba en su PC (i3-7100U + HD 620). Aclara que de lo visual no hay nada decidido salvo una cosa: el estilo final es el pictórico de la serie **Arcane**, de Fortiche. Lo de abajo sustituye a cualquier decisión visual anterior que lo contradiga.

- **Rendimiento.** La versión `31666f4` le va a 60 fps en Forward+ y muy lenta en Compatibility. El suelo es **30 fps estables**: ningún efecto puede romperlo. La **resolución es siempre la máxima**. Si el PC no llega, se recortan distancia y efectos.
- **Medir.** F9 prueba cada efecto por separado durante un minuto y deja un texto que el director pega en el chat.
- **Pincelada.** Como en la serie: brochazos sobre las propias superficies (paredes, suelo, ropa y piel), claros de cerca y fundidos de lejos. Sin filtro de pantalla.
- **Contornos.** Filo de luz pintado en esquinas y siluetas, del color de la luz cercana, en vez de línea de tinta.
- **Paleta.** Tarde: negro, ceniza y rojo. Noche: blanco, negro azulado y gris oscuro.
- **Efectos dibujados en 2D.** Empujar y tirar de metal, golpes y bloqueos, bruma y humo, velocidad y vuelo, y lo que además quede bien.
- **Día y noche.** La partida empieza de tarde, con ceniza cayendo del cielo, y con una transición rápida aparece la bruma.
- **Cielo de noche.** Cerrado, con nubes pintadas. Las estrellas solo se ven quemando Estaño (canon).
- **Ceniza.** Vuelve (anula el 2026-12-11): pintada en tejados, cornisas y rincones, y cae en copos solo de tarde.
- **Calles.** Las cuatro capas: vida skaa, poder noble, industria y opresión. Todo agrupado para no gastar.
- **Protagonista.** Personaje original, sin nada concreto pedido. Se quedan la capucha, el rostro en sombra y la capa.
- **Modelos.** Todo por código.
- **Guardias.** Según a quién sirven. En la calle, la Guarnición: peto, casco y capa negra. En la Fortaleza Venture, los colores de la Casa y sin capa.
- **Enemigos con poderes.** Camuflados. Llevan algo distintivo, pero nadie debe poder señalar a un transeúnte y decir «es un Bruto». La silueta propia de cada uno queda para más adelante.
- **Líneas de metal.** Hilos azules a pincel desde el pecho: gruesos los metales grandes, finos los pequeños, y el elegido brilla. Solo al usar Acero o Hierro o al apuntar.
- **Interfaz.** Casi invisible, a pincel: vida, metales y objetivo se pintan cuando hacen falta y se borran. Minimapa más pequeño, como un plano a tinta.
- **Animación.** No recuerda ahora qué le chirría; se le vuelve a preguntar cuando toque.
- **Orden.** Primero «base Arcane y F9». Después: atardecer y bruma; personajes; metal, combate e interfaz; calles. Latón y Cinc van al terminar lo visual.

**Entrega 1, base Arcane y F9 (hecha):**

- La ciudad se pinta sola: brochazos, filos de luz, sillares, tejas, planchas de plomo, adoquín mojado, ventanas con barrotes y vidrieras emplomadas. Se quitan el filtro de pinceladas, la tinta y las sombras en tiempo real.
- Los 1037 faroles iluminan calles, muros y bruma a la vez desde un mapa de luz. Antes solo alumbraban los 4 más cercanos.
- Cielo pintado, estrellas con Estaño, Kredik Shaw como masa de agujas negras y mar de bruma blanco visto desde arriba.
- Calidad automática nueva. Orden de recorte: distancia al 80 %, bruma simple y sin glow, distancia al 64 % y sin detalle de cerca. Un recorte que no mejora el tiempo se deshace.
- El glow queda solo en calidad Alta: costaba una quinta parte del fotograma y los halos pintados dan casi la misma imagen.
- F9 nuevo. El texto de misión se parte en líneas y ya no pisa los metales.
- Coste en render por software, calle a 1280×720 (solo comparativo): 188 ms al 80 % de resolución antes, 127 ms al 100 % ahora.
- Pendiente de esta entrega: personajes con pincel y filo de luz (bloque de personajes) y la medida F9 en la HD 620.

**Entrega 2, atardecer, ceniza y bruma (hecha):**

- La partida abre con un plano del sol rojo tras Kredik Shaw y ceniza cayendo; la cámara baja al jugador en 6 s (cualquier tecla lo acelera).
- A los 13 s empieza a anochecer y dura 16 s. La luz roja trepa por las fachadas y desaparece, los faroles y ventanas se encienden en ola desde la Fortaleza, y la bruma sube desde el suelo hasta cubrir las calles.
- Al morir no se repite. La opción «Ambiente» (F10) deja el atardecer fijo o la noche. El tutorial es siempre de noche.
- De tarde los faroles están apagados y los guardias ven como de día.
- Ceniza pintada en tejados, cornisas, alféizares, calles secas y al pie de los muros. No cuesta geometría.
- La bruma ya no entra en la contaduría ni en el desagüe, y la contaduría tiene techo visible por dentro.
- F9 mide siempre de noche y añade las volutas.
- Coste en render por software, a 1280×720 (solo comparativo): la noche queda como estaba (diferencia del 4 %, dentro del ruido) y la tarde cuesta un 25 % menos que la noche. Los copos y las volutas no se distinguen del ruido.
- Compatibility: la ciudad pintada salía casi negra en cualquier PC, porque ese motor trabaja el color en sRGB y los sombreadores pintados en lineal. Corregido: los dos motores dan la misma imagen.

**Entrega 3, personajes, guardias y vecinos (hecha):**

- Nadie es ya un maniquí. Cada persona se esculpe y se pinta por código (`tools/personajes/`) y va sobre el mismo esqueleto y las mismas animaciones de `character.glb`, que no se toca. Las caras tienen ojos, cejas, labios, barba y edad pintados.
- **Guarnición** (calle): peto, casco, capa negra corta y mangas rojas. **Casa Venture** (Fortaleza): tabardo partido en azul y hueso, cota de malla y casco con penacho, sin capa. El azul y el hueso los eligió el agente: el canon no da los colores de la Casa.
- **Matabrumas:** embozado, coraza y escudo de tablones, nada de metal.
- **Alománticos camuflados.** Llevan el uniforme de los demás y un solo detalle: bolsa (Lanzamonedas), pañuelo (Ojo de Estaño), colgante de madera (Buscador) o nudillos vendados (Bruto), siempre con la armadura forrada de cuero. Los soldados corrientes se turnan esos mismos detalles y uno de cada dos lleva también cuero, así que el detalle es una pista y nunca una prueba. El Bruto no abulta más que los demás. El Aplacador es un noble con bastón.
- El casco se cae de verdad: debajo hay una cabeza con pelo. Porra, bastón, escudo y farol del cinto están esculpidos.
- **Vecinos:** dos hombres y dos mujeres skaa, encorvados y con ropa teñida de cinco colores, un mensajero y, en el Bulevar, nobles erguidos y bien vestidos.
- **Protagonista:** capucha amplia con pliegues, rostro en sombra, bandolera de frascos y vendas. Las tiras de la capa nacen en los hombros, cada una con su volumen; al caer se abren como un paraguas. La espalda ya no atraviesa la capa al agacharse: la tela medía su sitio desde los pies y no desde el pecho.
- Personas y capa se iluminan como la ciudad: mapa de faroles, luna o sol en dos tonos y filo de luz. Se retira la luz de contorno que llevaba la cámara. Todos tienen una sombra suave en el suelo; la del jugador cae también cuando vuela y marca dónde va a aterrizar.
- **Error antiguo corregido:** el golpe de los guardias no se veía. El fundido se quedaba congelado y pegaban desde la pose de reposo. El polvo del aterrizaje ya no son cuadrados grises.
- Coste en render por software, a 1280×720 y con diez personas a la vista (solo comparativo): 34 ms ahora y 35 antes, con 28 llamadas de dibujo menos. En la HD 620 sigue sin medir.
- Guardias y vecinos cuestan menos procesador: a más de 25 m se mueven en un fotograma sí y otro no, y los que están a más de 90 m se reparten los turnos en vez de pensar todos a la vez. Junto a una patrulla, la media baja un 15–20 % y el pico por fotograma se queda en la mitad.
- **Sin hacer:** animaciones nuevas, silueta propia de cada alomántico (decidida para más adelante) y la figura de los obligadores.

**Entrega 4, metal, combate e interfaz (hecha, 2026-12-23):**

- **Hilos azules a pincel.** Salen del pecho, gruesos los metales grandes y finos los pequeños; el elegido brilla y por él corre la luz, hacia el metal al empujar y hacia ti al tirar. Todos se pintan en una sola llamada de dibujo.
- **Efectos dibujados** (una sola hoja de dibujos, `fx/brush_fx.gd`): onda al empujar y tirar, estrella de golpe, chispas al bloquear y al dar una moneda en hierro, corte de daga, polvo y onda al aterrizar, trazo de la moneda y pinceladas de aire al volar.
- **Combate.** El puño llega justo cuando sale la estrella. Quien recibe el golpe se sacude, y tú también encajas los suyos. Guardia alta con puños y con porra, y retroceso andando hacia atrás. La porra sube despacio, aguanta y baja de golpe. Los dedos ya no hacen pinza: sueltos al andar, cerrados al pegar. La cámara sube y se abre para que se vea al guardia por encima de tu hombro.
- **Contraataque.** La tecla sale pintada sobre el guardia dentro de un aro que se cierra con el golpe; se vuelve dorada cuando hay que pulsar.
- **Interfaz casi invisible** (S-UI-13): todo son trazos que se pintan cuando hacen falta y se borran. Vida, objetivo, nombre de la zona, metales, monedas, heridas, detección, rueda, teclas y menús. Con la rueda abierta se ve todo otra vez.
- **Letra nueva** para títulos, zonas y voces: IM Fell English (OFL), copiada de tipos del siglo XVII. Los números y textos pequeños siguen en Inter.
- **Signos de los metales** propios: dibujan lo que hace cada metal. No copian los símbolos impresos en los libros. (Sustituidos el 2026-12-24 por los de los libros.)
- **Minimapa** de 180 px (antes 230): plano a tinta visto desde arriba, con más tinta cuanto más alto el edificio, las fortalezas dibujadas y la zona prohibida rayada en rojo. La ciudad se pinta una sola vez; antes se recortaba cada tejado diez veces por segundo.
- Coste a 1280×720 (solo comparativo): el render por software queda igual que antes, dentro del ruido, en la calle y con Acero y Hierro ardiendo. El trabajo de procesador por fotograma baja de 1,7 a 1,5 ms, sobre todo por el plano. En la HD 620 sigue sin medir. Compatibility da la misma imagen.
- **La ciudad se monta un 34 % más rápido** al cargar la partida (de 4,8 a 3,2 s en la máquina de pruebas), con la misma geometría vértice a vértice.
- **Sin hacer:** animaciones de combate nuevas (se han mezclado y sincronizado las que había) y mando.

**Preguntas que el director dejó en manos del agente** (2026-12-23, «las preguntas abiertas decidelas tu»):

- **Ritmo del anochecer:** se queda. Empieza a los 13 s y dura 16 s; pidió que fuera rápido y con buena transición.
- **Los faroles como reloj de sigilo:** descartado por ahora. El anochecer dura 16 s, y un reloj del que fiarse necesitaría varios minutos. Se puede retomar si una misión dura una noche entera.
- **Colores de la Casa Venture:** azul y hueso se quedan. Se leen de lejos, no chocan con el rojo de la Guarnición y el canon no dice otros.
- **Ponerse el uniforme de un guardia inconsciente:** aceptado. Se programa junto con Latón y Cinc, porque ambos tratan de lo que los guardias creen de ti. Regla de partida: el uniforme sirve a distancia; te delatan acercarte demasiado, usar metales a la vista y hacer cosas que un guardia no haría.

## 2026-12-23 — Jugabilidad antes que calles

El director corrige el orden («no, lo siguiente es jugabilidad»): las calles esperan. Antes de preguntar se midió el juego con robots. Corriendo, sin quemar un metal, se robaba el libro y se acababa la misión en 20 segundos sin un rasguño; pulsando un solo botón caían tres soldados en 6 segundos. Nada obligaba a usar un poder, y de ahí venía el «es aburrido».

**Respuestas del director:**

- **Huir:** ellos ganan la carrera si no quemas Peltre. Con Peltre los dejas atrás; sin él escapas escondiéndote en la bruma o subiendo con Acero.
- **Pelear sin metales:** «uno, y debe existir retroceso o algo que me diga que me golpearon, actualmente muero sin enterarme prácticamente».
- **El robo:** «entras a pie, sales volando». Cada entrada pide un metal distinto y ninguna se cruza corriendo. Al coger el libro suena la campana, caen los rastrillos y solo se sale hacia arriba, con un Lanzamonedas detrás.
- **Qué empuja a usar los poderes:** primero el miedo. El árbol de habilidades y el dinero, después.

**Los golpes que recibes (hecho).** Cada uno te empuja, te hace tambalear, da un tirón a la cámara, suena y deja un trazo rojo hacia quien te pegó. Con menos del 35 % de vida laten el corazón y los bordes de la pantalla. Al morir se ve la caída durante 2,4 s, con el nombre de quien la causó, antes de despertar en el refugio. El Peltre evita el tambaleo y deja el empujón en menos de la mitad.

**La carrera (hecho).** Un soldado corre a 8 m/s (antes 4,6) y tú a 7,4 sin Peltre. Con 6 m de ventaja te alcanza a los 47 m; con 12 m, a los 103 m. Con Peltre la distancia crece hasta perderlos.

**La pelea (hecho).** Los puños desnudos rebotan en la guardia y en el peto; contraatacar abre al enemigo; dos guardias golpean en pareja. Solo temen a quien usa Alomancia. Medido con robots, uno perfecto y otro que falla como una persona:

| Cómo peleas | Antes | Ahora |
|---|---|---|
| Aporrear un botón contra uno | gana en 1,9 s | gana, con 34–56 de vida |
| Aporrear un botón contra dos | gana en 4,3 s | pierde 7 de 7 |
| Contraatacar contra uno | — | gana 8 de 8 (34–100) |
| Contraatacar contra dos | — | gana 3 de 4 (12–34) |
| Acero y Hierro contra dos | — | gana 8 de 8 (45–100) |
| Peltre contra tres | — | gana 9 de 9 (69 de media) |

**Latón y Cinc (hecho; decisión del 18 de diciembre).** La rueda del ratón cambia de pareja: Acero y Hierro, o Latón y Cinc. Apuntando a un guardia a la vista, a menos de 25 m, 1–4 lo calman (8 de latón), lo intrigan (8 de cinc), lo asustan (12 de cinc) o lo desaniman (15 de latón). Se paga al empezar. Tarda 1,9 s con un soldado tranquilo y 3,1 s con uno que pelea, y se pierde si dejas de mirarlo. Bajo cada acción se lee qué hará ese guardia, según su moral. Un guardia calmado te deja pasar a su lado durante 20 s si andas; si corres, despierta. Se retiran el empuje de zona, el empujón forzado, la palabra sobre la cabeza y el cambio de anclaje con la rueda.

**El miedo (hecho).** Nace de lo que un guardia no se explica: un compañero que cae sin que nadie vea quién fue, un cuerpo, una porra arrancada desde la bruma, tu Cinc. Se contagia a menos de 9 m y se gasta en una pelea cara a cara. Por pasos, el guardia susurra y mira atrás; deja su puesto para juntarse con otro y pega golpes al aire; y al final huye y no vuelve en toda la noche. Un Aplacador cerca borra ese miedo, así que es el primero al que hay que quitar de en medio. El Bruto y el Matabrumas se asustan la mitad que un soldado o menos.

**El uniforme (hecho).** G junto a un guardia inconsciente. De lejos te saludan. Te delatan acercarte a menos de 4 m (7 m el Ojo de Estaño), quemar metal a la vista, correr, saltar, agacharte o cargar un cuerpo. El uniforme de otra Casa multiplica esa distancia por 2,5 y ir sin casco por 1,5. Si encuentran al hombre en camisa, durante 2 minutos se fijan el doble. Al primer grito te lo arrancas y vuelve la capa.

**El robo (hecho).** Entradas y qué piden:

- **La puerta**, con dos centinelas: Latón, Cinc o el uniforme. Se llega por el postigo del portón, con otros dos centinelas delante, a la vista desde la calle.
- **El desagüe**, con reja: Hierro para arrancarla.
- **La puerta de servicio**, podrida y atrancada: Peltre para echarla abajo.
- **La claraboya**: Acero para subir.

Al coger el libro suena la campana y caen cuatro rastrillos. Se sale empujando la caja fuerte (súbete, salta y mantén Espacio) o tirando con Hierro de la polea del techo. En el tejado espera un Lanzamonedas: vuela como tú, dispara adonde te lleva el vuelo y deja una estela azul. Lo pierdes en la bruma, a 95 m, con Latón o Cinc, derribándolo o aguantando hasta que se queda sin monedas (35–40 s).

Recorrido entero con un robot que solo pulsa teclas: con el uniforme, 28 s hasta el libro sin que nadie te vea y entre 47 y 72 s hasta el final. Con Latón, cinco guardias calmados, 40 de latón y ninguna detección. Corriendo sin metales ya no se puede: el portón te mata y el desagüe te para en la reja.

**Decidido por el agente al probar:**

- El rojo en los bordes de la pantalla significa solo heridas. Que te descubran es un pulso pálido.
- Como mucho cuatro flechas de atención a la vez, primero quien te ataca.
- Para devolver una moneda con Acero hay que mirarla. Antes, volar con Espacio las devolvía todas sin querer.
- La porra no pasa los barrotes: el rastrillo te da un respiro para subir a la caja.
- El Lanzamonedas castiga el vuelo en línea recta: 14 de daño cada vez que acierta, un tiro cada 2,2 s.
- Los guardias suben bordillos de hasta medio metro. La mediana del bulevar los dejaba atascados.
- Fuera de los muros, los centinelas del portón te dejan en paz hasta que pisas su umbral.

**Coste.** Con doce guardias buscándote, los guardias gastan 445 µs de procesador por fotograma (antes 1006): miran por dónde pisar doce veces por segundo en vez de sesenta, y los que están a más de 90 m se mueven diez veces por segundo aunque estén en alerta. Medido en la máquina de pruebas, no en el equipo del director.

**Sin hacer:** el árbol de habilidades, el dinero, el Bronce como escáner, el Peltre con deuda, las debilidades del Estaño, una lección de Latón y Cinc en el tutorial y las calles.

## 2026-12-23, segunda ronda: el movimiento y por qué jugar

El director: «quiero seguir puliendo el movimiento y la jugabilidad. no me gusta». Medido con un robot, el vuelo cruzaba 135 m en 6 s a la misma altura, en la misma postura y sin decidir nada. Respuestas:

| Pregunta | Decisión |
|---|---|
| Volar | **Caer y rebotar.** Te lanzas hacia un farol y empujas en el último momento: cuanto más cerca del metal y más rápido caes, más fuerte sales. Empujar pronto apenas te levanta. Alternar E y Q es la forma experta. |
| A pie | **Fluido.** Con Mayús se pasa por encima de petos, cajas y huecos cortos sin frenar. Al aterrizar ruedas y sigues con la velocidad que traías. |
| Qué deja frío al jugar | Acechar guardias, pelear y la falta de un porqué. |
| Método | Una sola versión: se entrega y se corrige con lo que diga. |

**El movimiento (hecho).** Reglas y números en la biblia: S-AC-01 y S-AC-06 (vuelo), P03 (a pie), P05 (cámara) y P07 (cuerpo). Cambian dos decisiones anteriores:

- «Al aterrizar no debe deslizarse» (8 de diciembre) rige solo cuando no pides dirección.
- El reparto de un empuje entre varios metales para llegar a un punto (16 de diciembre) desaparece. De pie, con la mira en un sitio más alto a menos de 60 m, el rebote elige el ángulo que te lleva allí.

Cuatro robots durante 40 s, velocidad media sobre el suelo: machacar Q, 11 m/s; mantenerla, 14–15; acertar el momento, 19–21; alternar Hierro y Acero, 25. A pie: media vuelta corriendo de 59 a 22 fotogramas; muros de 0,3 a 2,2 m y huecos de 2 a 5 m se cruzan sin bajar de 5,7 m/s.

**Acechar (hecho).** Un solo gesto: en el aire, F te lanza sobre el guardia que miras y Q al llegar te saca rebotado hacia la bruma. Si no te ve venir queda sin sentido, y los que lo ven se asustan más que con un derribo normal. También vale rebotar en él con Q, como en un farol. Ya no pide Peltre; con Peltre haces menos ruido. Reglas: S-PE-05 y S-AC-12 R5.

**Pelear (hecho).** Golpe, Q y una dirección: el que tienes delante sale despedido y tú saltas sobre el siguiente. Quien choca contra una pared cae sin sentido, y llegar a toda velocidad pega más fuerte. Los guardias retroceden con los golpes: antes su propio andar tapaba el retroceso y no se veía. Reglas: S-AC-12 R3 y S-PE-04.

**El porqué (hecho).** Seis encargos cortos en cadena, cada uno con un metal distinto, que el juego coloca cerca de ti con los tejados, faroles y calles de la propia ciudad. Empiezan al terminar el robo o en cualquier refugio (G y luego 8). Reglas: `docs/BIBLIA/11_ENCARGOS.md`.

**Decidido por el agente al probar:**

- Rebotar en un guardia vale solo si tu caída pasa a menos de 3 m de él. Al principio bastaba con tenerlo debajo, y volar de lado por la calle te enganchaba a cualquiera.
- Caer sobre alguien que te ve venir no basta: el soldado solo cae un momento, el Matabrumas te para con el escudo y el Lanzamonedas salta a un lado salvo justo después de disparar. Sin esto, F desde el aire ganaba cualquier pelea y el duelo duraba 4 segundos.
- En pelea, Q empuja siempre al más cercano; las teclas solo dicen adónde sales tú.
- Los encargos reponen los metales y curan un cuarto de la vida, para no cortar la cadena buscando frascos. Fallar acaba la racha, nunca los encargos.
- El objetivo de los encargos se ve en pantalla, no solo en el plano: a 20 m/s no hay tiempo de mirar una esquina.
- Las filas del panel de teclas que ya has visto 12 segundos dejan de dibujarse.
- El resumen del robo dura 9 segundos en vez de 12 y da paso al primer encargo.

## 2026-12-23 (noche) — Análisis con metales: vuelo, misiones, combate, mapa y Godot 4.8

El director pidió jugar como una persona, con Acero y Hierro siempre a mano. Medidas y comparación con otros juegos:
`06_ANALISIS_COMBATE_Y_VUELO.md`. Seis rondas de preguntas:

| Pregunta | Decisión |
|---|---|
| Alcance | **Blando, y más con lo grande.** De 50 a 62 m el hilo tiembla y tira flojo. El metal grande llega más lejos. |
| Tirar, pasar y empujar | **Soltar E es pasar.** Mantener E te posa; soltar antes te lleva por encima sin frenar y Q te lanza desde ese mismo metal. |
| Anclajes | **Metal en casi todos los tejados** (nueve de cada diez). |
| Salto con moneda | Alto, pero sin flotar arriba: «se siente como un jetpack que siempre te deja en el mismo lugar». Lo decide **la velocidad que traes**. |
| Tecla Z | Fuera: «es contra intuitivo». |
| Volar en las misiones | **Tiene un precio.** Nadie te impide entrar volando, pero se entera toda la Fortaleza. Ir a pie es lento y silencioso. Los dos llegan al final. |
| Defensas contra quien vuela | Vigías en las torres, Lanzamonedas que te derriban (y a los que se puede repeler) y salas sin metal. |
| Entradas del robo | Acero y Hierro no son obligatorios, pero serán lo más usado aunque se pulan los demás. Libertad creativa. |
| **Notas y puntuaciones** | **«QUIERO QUE TENGAS CLARO QUE ODIO LAS NOTAS Y PUNTUACIONES Y CUALQUIER TIPO DE COSA DE EL ESTILO».** Ni tiempos, ni medallas, ni récords, ni rachas. |
| Coleccionables y porcentajes | Sí le gustan («soy mucho de platinar juegos»): cimas, secretos de las Casas, reliquias de metal y logros. **Para después:** «primero un buen juego». |
| Identidad del combate | **God of War Ragnarök**: el peso de los golpes, y parar y leer los avisos. |
| Caer del cielo | **Golpe de entrada.** Tumba al que no te ve venir; si ya te vieron, se apartan o levantan el escudo. |
| Monedas | **«Una moneda a la cabeza mata, fin de la historia».** |
| Apuntar y lanzar | **Como Kratos:** clic derecho apunta, clic izquierdo lanza y E la trae de vuelta, hiriendo a quien esté en medio. Fallan la cámara, la mira y que no se nota el disparo. El toque del clic derecho se quita. |
| Arma que va y vuelve | Las monedas y lo que haya en la calle. |
| Por qué deja frío pelear | No pesa, no se entiende qué pasa y siempre se hace lo mismo. |
| Mapa grande | Plano a tinta en 2D que con Q se vuelve la vista de Acero en 3D. Las láminas enviadas: «horribles y cuadradas, feas». Primero, láminas nuevas. |
| Minimapa | Con relieve, fingido con pintura. |
| Funciones del mapa | Marcar un punto y ver la ruta, y ver los encargos. |
| Godot 4.8 | Sí, ahora. |
| Tecla «esto no me gusta» | Sí, y con foto: tecla 5. |
| Orden | Movimiento, combate, misiones y mapa. |

**Movimiento (hecho).** Reglas en la biblia: S-AC-01, S-AC-04, S-HI-01 y S-HI-03. Cambian tres decisiones anteriores:

- El alcance de 35 a 42 m (y luego 50) con corte seco desaparece.
- El salto con moneda ya no fija la carrera, ni tiene apoyo, ni se queda equilibrado sobre la moneda.
- El tutorial y el robo ya no miden el tiempo ni dan medallas. Al acabar el robo se lee qué cuenta la ciudad de ti.

**Decidido por el agente al probar:**

- El metal alto (agujas, postes) se coge por la parte que se ve más cerca de la mira, no por su centro.
- Bajo cada Fortaleza hay gárgolas de hierro: sin ellas la cornisa tapaba la aguja al subir a la cima.
- Q sin metal debajo gasta una moneda que te **lleva**; Espacio dos veces gasta una que te **sube**.
- La racha de los encargos queda solo por dentro, para subir la dificultad; no se enseña.

**Combate (hecho, 2026-12-24).** Reglas en la biblia: `12_COMBATE.md` (S-CO). Medidas de antes y después:
`06_ANALISIS_COMBATE_Y_VUELO.md`. El bucle es uno: **primero lo abres, luego lo rematas**, y ningún truco repetido gana solo.

**Decidido por el agente al probar:**

- Cuatro colores de aviso (blanco, dorado, rojo y azul) y uno por respuesta: R, R justa, Mayús y Q.
- Mayús en pelea esquiva; mantenida, corre. Clic mantenido es el golpe fuerte.
- Como la moneda a la cabeza mata siempre, el freno está en ellos: quien te ve apuntarle se mueve, se tapa, embiste o te
  la devuelve, según su oficio.
- Un par de brazos: sin Peltre no se paran dos golpes casi a la vez. Así, sin metales, puedes con uno.
- Quien ha visto un truco lo espera: se plantan ante el segundo Q, se apartan del segundo golpe fuerte y del segundo cubo.
- Lo que se lanza de la calle: cubos, tapas, barriles, cascos y porras. Los sacos, cajas y mesas no son de metal y no se mueven.
- Viajando, Q y E prefieren el farol al cubo que tiene al lado. Fuera de una pelea, el objeto solo cuenta a pie y bajo la mira.
- En un grupo habla uno cada vez: los gritos se pisaban en pantalla.

**Misiones (hecho, 2026-12-24).** Reglas en la biblia: `13_ROBO.md` (S-RO) y `11_ENCARGOS.md` (S-JU).

**Decidido por el agente al probar:**

- El libro pasa de la contaduría a la Cámara de Roble, una sala sin metal. La contaduría queda como antesala.
- Los focos no te hacen daño ni te cierran el paso: avisan. El castigo es una Fortaleza despierta.
- El empujón del Lanzamonedas se devuelve con Q al llegar, como la moneda. La misma tecla para el mismo peligro (azul).
- Los encargos tienen dos mitades con un giro en medio, y ningún reloj. Lo que aprieta son personas.
- Quien huye gasta monedas, como tú: perseguirlo hasta que se le acaben es una forma válida de atraparlo.
- Si de una patrulla solo queda uno en pie, huye. Antes, quien pelea bien fallaba el encargo de asustar.

## 2026-12-24 (tarde) — Cámara lenta, pelea, rueda de los libros y una Luthadel nueva

El director, tras jugar la entrega anterior: «cuando termino un combate, el personaje queda en cámara lenta por muchísimo tiempo»; «todavía no se parece lo suficiente a GoW Ragnarok, no se si es por malas animaciones o colisiones, pero se siente mal»; «Quiero que la rueda de metales sea importada de los libros pero con un cambio de colores. nada de símbolos abstractos»; «cuando llego a "Luthadel" ya ninguna casa tiene anclajes, kredik shaw es una ilusión, etc.»; «El minimapa debe ser una interpretación de el mapa oficial de Mistborn Era 1 y el mapa obviamente debe seguir esa lógica». Tres rondas de preguntas:

| Tema | Decisión |
|---|---|
| Ciudad | «borra la que tenemos, Rehazla entera. Distribución inspirada en el mapa canónico y tamaño para un buen juego teniendo en cuenta las mecánicas». |
| Tamaño | «elige tu siempre que hagas un buen juego». Elegido: 1,7 × 1,2 km de muralla a muralla, un minuto volando; todo se pisa y todo tiene metal. |
| Kredik Shaw | Real, en el centro, con agujas de acero de las que tirar y empujar. El Lord Legislador aplaca a quien se acerca y el Cobre lo bloquea: «quiero que el paso lento de el lord legislador sea leve. luego pensamos en más cosas». |
| Barrios | Cada barrio, su vuelo: skaa, a ras y con impulsos cortos; nobles, torres separadas y saltos enormes; industrial, chimeneas y grúas para girar; el río casi no tiene metal. |
| Rueda | La rosa del mapa de los libros: ocho sectores, cada metal en la dirección de su puerta de la ciudad (Estaño N, Peltre NE, Cinc E, Latón SE, Cobre S, Bronce SO, Hierro O, Acero NO). |
| Colores | Por parejas: azul para Acero y Hierro, naranja para Estaño y Peltre, magenta para Cinc y Latón, verde para Cobre y Bronce. También en frascos, barras y mapa. |
| Minimapa | El plano nuevo en relieve, con los ocho metales como puntos cardinales. A pie se acerca, en lo alto se aleja, y al quemar Acero se vuelve azul con el metal encendido. |
| Mapa grande | Se dibuja desde las torres: cada barrio aparece al posarte en su aguja más alta. Obliga a guardar la partida. |
| Golpes | Un puñetazo que acierta corta el ataque del soldado: se dobla o gira la cabeza según dónde le des y da un paso atrás. Si insistes con el mismo ritmo, se cubre. Los Brutos solo ceden ante el golpe fuerte o el metal. |
| Golpe y metal | Pulsar Q o E justo cuando el golpe acierta: Q empuja su coraza y sale volando contra los de detrás; E lo trae de vuelta hacia tu siguiente golpe. El instante justo da el aro dorado y toda la fuerza. |
| Animaciones | «lograrás conseguir la Calidad de GoW Ragnarok?». Respuesta: en animación, no; en contacto, tiempo, pausa, reacción, cámara y sonido, sí. Las nuevas se le enseñan en vídeo antes de entrar en el juego. |
| Orden | Dos entregas: primero pelear (con la rueda y la cámara lenta), después Luthadel de una pieza. |

**Causas medidas:**

- **Cámara lenta.** La pausa de cada golpe la soltaba un temporizador que saltaba hasta un fotograma antes de tiempo, y entonces no soltaba nada: 24 de 24 veces a 30, 45 y 60 fps. Ninguna prueba lo veía porque la pausa se omite sin pantalla.
- **Puñetazos.** 5 de 7 se paraban entre 11 y 31 cm antes del cuerpo; la embestida recorre 1,3 m en 0,13 s con las piernas quietas; el golpe normal no cortaba el del guardia; la capa y la estrella blanca tapan el contacto; el golpe fuerte es un lanzamiento reutilizado.
- **Ciudad.** Fuera del cuadro jugable solo un 3–5 % de los puntos tenía metal a 50 m; en Kredik Shaw, ninguno, y se atravesaba.

**Hecho el mismo día:** la cámara lenta (la pausa se suelta por reloj, con prueba MW24) y la rueda.

**La pelea (hecho).** El director no pudo ver el vídeo y pidió medir God of War Ragnarök. Medido en clips oficiales, con pocas muestras: el enemigo cambia de postura en 0,02 s y la mantiene unos 0,2 s; el arma se frena como mucho 0,04 s; Kratos ocupa el 55 % del alto de la pantalla. El vídeo no llegaba (pausas largas, cámara demasiado cerca, protagonista erguido) y se corrigió con esas cifras. Con ellas respondió «Sí, mételo». Reglas en la biblia: `12_COMBATE.md` (S-CO-04, S-CO-09 y S-CO-10).

**Decidido por el agente al programarla:**

- Los golpes parten de grabaciones de personas (Carnegie Mellon) y las reacciones están hechas a mano. No hay remates por parejas.
- La respuesta de un guardia que ya te leyó el ritmo no la corta un puño: hay que pararla. Con Peltre se cubre y no responde.
- Traerlo con E y pegarle hace el daño de un golpe fuerte, pero no lo deja sin sentido por sí solo. Q, E y golpe, sí.
- El compás lo aprenden todos los que pelean contigo. Sin eso, cambiar de uno a otro bastaba para ganar a dos machacando.
- Donde acaba la semejanza con Ragnarök: variedad de animaciones, caras, músculos y tela.

**Luthadel (hecho, 2026-12-25).** Se borró la ciudad anterior. La nueva sale de un plano generado, inspirado en el mapa de los libros. Reglas: `docs/BIBLIA/14_LUTHADEL.md`; plano: `tools/luthadel/LEEME.md`.

**Decidido por el agente al hacerla:**

- Época: el reinado del Lord Legislador. Nombres en español («Fortaleza Venture», aunque la edición española diga «torreón»).
- Fuera de la muralla, un llano de ceniza y el mar de bruma. El río se vadea: amortigua la caída, frena y suena.
- Quince torres con fuego arriba, una por barrio; Kredik Shaw es la suya. En todas hay sitio para posarse: las de Lekal y Urbain perdieron el tejado puntiagudo.
- El juego empieza en una azotea del Barrio Noble, con la Fortaleza Venture delante y Kredik Shaw detrás. Se despierta en la Plaza Ahlstrom.
- Con el mapa abierto el juego se para. Elegir un encargo en el mapa traza la ruta; cada uno espera en un barrio y la vez siguiente en otro.
- La partida se guarda sola. Si cierras a medias del robo, el libro no se conserva. «Empezar de nuevo» pide confirmación.
- La calle vive donde estás: un grupo fijo de guardias y vecinos se recoloca alrededor del jugador, siempre donde no mira.
- El minimapa enseña siempre todos los barrios; el que se dibuja desde las torres es el grande.

**Medido:** un robot que solo usa Hierro y «tirar, pasar y empujar» subió desde la calle a las quince torres, de 2 a 3 veces de cada 3, en 3 a 25 s. Kredik Shaw, 3 de 3. El dibujo del minimapa costaba mucho por software y se abarató a la mitad; F9 mide ya lo que cuesta en el PC del director.

**Riesgo:** los símbolos son de los libros de Brandon Sanderson, redibujados. Vale para uso personal; publicar el juego exigiría permiso. El repositorio es público.

## 2026-12-25 a 29 — «Que te pida algo»: vuelo, pelea, pies, sombra y metales

El director pidió: «quiero que me digas que le falta o lo que está mal (quitando absolutamente todo lo de historia o contenido, estamos hablando sólo mecánicamente y visualmente)», y precisó: «si sientes que el combate, los metales, el movimiento, etc. están mal, en comparación con otros juegos». A la crítica respondió: «adelante. intenta arreglar todo eso». Las preguntas abiertas las decide el agente («las preguntas abiertas decidelas tu»).

**Diagnóstico.** El juego obedece a los botones, pero casi nunca te pide nada: jugar bien o mal acaba pareciéndose. Son cinco sistemas y cinco arreglos, todos hechos.

**1. Vuelo: tu velocidad sube y baja con cómo vueles.**

- Chocar contra una fachada a 8 m/s o más no te para. Corres por ella, pasas el borde con lo que traías y Espacio al tocarla te lanza de vuelta.
- El tirón suma sobre la velocidad que traes: bajar paga; subir y dar media vuelta cuestan. El empujón en el momento justo la conserva y la aumenta.
- Medido en fila recta: antes, 36 m/s hicieras lo que hicieras; ahora, de 22 a 35 si solo tiras y de 34 a 44 si tiras, pasas y empujas. Chocando a 25 m/s, metros que avanzas en 1,7 s: de frente, de 0 a 14; a 45°, de 1 a 18.

**2. Pelea: quien ha visto un truco lo espera.**

- Una sola memoria para seis trucos (objeto, su vuelta, caer, embestir, Q y golpe fuerte). El que lo recibe y los que miran lo esperan de 6 a 9 s: lo esquivan o se plantan, contestan al momento y te lo dicen. Otro truco sí les entra.
- El clic izquierdo siempre golpea, aunque no haya nadie, y alcanza al que tienes delante aunque no te haya visto.
- Medido contra tres soldados: lanzar solo un cubo ganaba 10 de 10 y ahora pierde 9 de 9; alternar gana 13 de 13.

**3. A pie: el pie se queda donde pisa.** También en guardias y vecinos. El pie que apoya resbalaba a 4,3 m/s al trotar y a 7,1 al correr; ahora, a 0,1 o menos. En un tejado cada suela busca su suelo. La sombra de cada cuerpo sale larga, huyendo del farol, del sol o de la luna: si la ves, te da la luz.

**4. Sigilo: te ven tan lejos como luz te dé.**

- De noche, a oscuras y agachado, un guardia tranquilo te ve a unos 4 m; corriendo, a unos 10. Bajo un farol, a todo lo que alcanza. Antes, de pie en lo más oscuro, te daba el alto a 12 m en menos de un segundo. Quien te busca ve algo más; quien pelea contigo, como antes.
- La luz de la regla es la misma que se pinta en el suelo.
- Tu figura lo dice sin nada en pantalla: la tinta te sube desde los pies cuanto más escondido estás.

**5. Metales por parejas: gastar uno te empuja a usar el otro.** Usar un metal deja a punto a su pareja durante 4 s. Ese uso es gratis, también con la barra vacía, y hace más. Repetir el mismo cuesta más que antes.

| Pareja | Qué pasa |
|---|---|
| Acero y Hierro | Tras empujar, tirar sale gratis, y al revés. Repetir: 3 por pulsación y 3 por segundo (antes 0,5 y 1) |
| Estaño y Peltre | Parar o esquivar con Estaño (3) deja a punto el Peltre: tu siguiente golpe lanza a cualquiera, lleve metal o no. Golpear con Peltre (5; el fuerte, 9) deja a punto el Estaño: el mundo se frena cuando llega el siguiente golpe |
| Cinc y Latón | Cuando un empujón cala en un guardia, el metal contrario entra en ese mismo guardia gratis, al instante y más hondo: asustado y luego desanimado, se rinde; intrigado y luego calmado, olvida; en plena pelea, calmar lo saca de ella |
| Cobre y Bronce | Encender uno apaga el otro. Oír a un Buscador con Bronce deja a punto el Cobre: al encenderlo te pierde. Cuando un Buscador se topa con tu nube, queda a punto el Bronce: al encenderlo ves de golpe a todos los que queman algo a 120 m, y qué queman |

- La señal es el símbolo del metal junto a la mira: Acero a la izquierda, Hierro a la derecha, Cobre y Bronce arriba, los demás abajo. Se explica con palabras las dos primeras veces.
- Medido en vuelo, por kilómetro: quien solo tira gasta 135 de Hierro y vacía la barra en unos 740 m; quien alterna, 6 de Acero y 5 de Hierro.
- Medido en la pelea, con el robot de reflejos humanos:

| Cómo pelea | Contra | Gana | Tiempo | Vida | Gasto por pelea |
|---|---|---|---|---|---|
| Machacar con Peltre, antes | tres soldados | 9 de 9 | 6,0 s | 69 | 3 |
| Machacar con Peltre, ahora | tres soldados | 8 de 8 | 6,6 s | 85 | 77 |
| Parar y golpear con Peltre | tres soldados | 12 de 12 | 4,5 s | 100 | 49 |
| Parar y golpear con Estaño y Peltre | tres soldados | 12 de 12 | 4,2 s | 100 | 46 y 1 |
| Solo Estaño, esperando a leer | tres soldados | 6 de 6 | 10,2 s | 47 | 5 |
| Parar y golpear, sin metales | tres soldados | 4 de 8 | 13,5 s | 3 | 0 |
| Parar y golpear con Estaño | dos Brutos | 9 de 18 | 8,2 s | 7 | 3 |
| Esperar a leer con Estaño y Peltre | dos Brutos | 6 de 6 | 10,3 s | 76 | 64 y 1 |

El Peltre es fuerza que se paga; el Estaño, casi gratis, pide leer al otro. Ninguno de los dos basta para las dos cosas.

**Fallos encontrados y corregidos:** el Estaño se quedaba congelado al acabar un encargo o el robo, cuando el juego retira a sus guardias; con Estaño encendido, el guardia que tenías delante se veía como un fantasma blanco que tapaba sus golpes, y ahora de cerca se le ve la ropa con solo un filo claro, y el eco no se pinta sobre tu espalda ni sobre quien pelea contigo cara a cara; el puño se quedaba a 18 cm del guardia peleando sobre un bordillo; la capa no sabía quién la llevaba y no se abría al pelear; los guardias puestos lejos de ti caían de un solo tirón y se hundían hasta 27 cm en el suelo (los de la puerta de la Fortaleza se quedaban así); el soplón se rendía a veces en el instante de despegar, porque aún rozaba el suelo, y no había persecución.

**Coste de los guardias:** la tanda los había encarecido un 4 %; ahora cuestan un 10 % menos que antes de ella, medidos a la vez en la misma máquina. Quien está lejos no hace nada entre turno y turno, salvo si está cayendo, ni calcula sus pisadas (a más de 30 m no se le ven los pies), y los cuerpos caídos se buscan en su propio grupo (`mistborn_down`).

**Fuera de esta tanda:** mando, volumen, calles con más vida y plantas bajas demasiado negras.

## 2026-12-29 y 30 — Un papel para cada mapa

Director: «me gustaría que mejores el dibujo de el mapa sacado de los libros. y que les busques una utilidad a ambos (el minimapa tendrá la esperada) porque los veo redundantes. mejora de paso eso que dices». Y al día siguiente: «me gusta el concepto de el mapa dibujado en 3d, solo que la manera en la que lo implementaste, no».

**El reparto:**

| | Minimapa | Mapa grande (M) |
|---|---|---|
| Responde a | ¿Qué hay a mi alrededor ahora? | ¿Por dónde voy a ir? |
| Enseña | Lo que perciben tus sentidos, y nada más | La ciudad entera, quieta |
| Lo que haces en él | Nada: se mira de reojo | Marcas, eliges encargo y clavas barras de bronce |

- **El dibujo.** Sigue siendo 3D, pero deja de ser una maqueta de cajas grises: cada casa se dibuja en volumen con plumilla, como un plano antiguo grabado a vista de pájaro. Se calcula una vez fuera del juego (`tools/luthadel/tinta.py`), así que abrirlo cuesta lo mismo que antes. Q sigue levantando la ciudad en vidrio azul.
- **Tres tintas.** Negra e impresa, lo que cualquiera sabe; azul y a mano, lo tuyo; dorada, solo el objetivo. En el minimapa el dorado también queda solo para el objetivo.
- **Barras de bronce** (S-LU-13), la utilidad propia del mapa grande: pones tú el metal donde falta y luego lo vuelas. Sale de los libros. Da además un segundo motivo para subir a las torres. No se clavan donde vigilan: ninguna misión se salta con ellas.
- **El minimapa cambia al volar** en un sondeo: río, muralla, avenidas y torres. Con Acero o Hierro solo se enciende el metal que puedes coger.
- **Guardias en el minimapa: solo los percibidos.** Cambia la decisión del 2026-12-18 (un cono para cada guardia a menos de 70 m): ahora hay que verlos, oírlos o sentirlos. Estaño, Bronce, Acero y Hierro llenan el minimapa.
- **Arreglado:** la zona roja no se veía en el minimapa (la tapaba el suelo de la ciudad); los refugios salen siempre en el mapa grande; los nombres no se pisan ni cruzan la muralla; el mapa dice por escrito que subir a una torre dibuja su barrio; una sola distancia al objetivo, y su marca rodea el minimapa en vez de ponerse encima; en Compatibility los dos mapas salían demasiado oscuros.
- **Coste** de dibujar el minimapa, comparado en la misma máquina: 17 % menos a pie y 30 % menos volando que el anterior.

**Descartado por ahora:** viaje rápido entre refugios y dejar dibujados en el mapa grande los guardias espiados; el director vio las dos ideas el 23 de diciembre y no las eligió.

## 2026-12-30 — Tráiler, moneda propia y el mapa a examen

Director: «Primero quiero hacer un trailer de lo que ya tenemos. […] Luego quiero investigar profundamente si lo que ya tenemos (relacionado con el mapa) nos permitirá tener un buen juego».

**Tráiler «La caída»**, decidido en cuatro rondas:

- Un minuto, para gente de confianza: «ponle mistborn. no será público, serán personas de confianza, pero quiero que parezca profesional». Lleva «Proyecto de fans, no oficial» y no lo firma nadie. El vídeo no va al repositorio, que es público.
- El hilo es una moneda. Se suelta desde la torre más alta al atardecer y mientras cae se hace de noche; un guardia la encuentra, echa a volar, y acaba en la mano de la que salió.
- Tiene que dejar la pregunta «¿qué ciudad es esa?»: manda la ciudad sobre la pelea.
- Del protagonista, solo capucha y silueta. Sin palabras hasta el título y sin música: solo la ciudad.
- Cámara de cine a 24 imágenes por segundo y, en el vuelo, la del juego. Todo sale del juego tal como está; cómo se rueda, en `tools/trailer/LEEME.md`.

**La moneda** pasa del tráiler al juego: «busca fanarts o canon de las monedas». La réplica oficial tiene autores, así que la nuestra es original. De cobre; en una cara, un ojo tachado a cuchillo con la pupila hueca de verdad; en la otra, la ciudad vista desde arriba.

**El mapa**, investigado y sin programar nada: `07_MAPA.md`. No ampliar; llenar lo que hay. Pendiente de que el director elija qué hacer con el mapa azul, con las formas de Lekal y Elariel, con las comisarías aplacadoras y con el editor.

## 2026-12-30 (2) — Diez rondas: un juego grande

Cuarenta preguntas con láminas (`docs/laminas/`). **Nada de esto está programado:** el orden está en `docs/PLAN.md` y espera el visto bueno del director. Donde choque con lo anterior, manda esto.

### Alcance

- «quiero que el juego dure unas 20-30 horas. ten eso en cuenta para el mapa».
- Con campaña: «pondremos una historia con misiones y progresión, como cualquier juego de historia, tendrá campaña».
- Primero lo jugable: «no quiero más misiones ni nada de historia hasta tener todo lo jugable montado. la historia se construirá encima de lo mecánico».
- **La escala, corregida por el director:** «creo que estás teniendo el juego demasiado pequeño. no sólo será "la noche" o "el dia". será un juego grande. basado en Assassin's creed, gta, watch dogs, etc».
- La ciudad está «abierta pero peligrosa y la ciudad aprende de ti». El tiempo corre solo.
- A futuro, otras ciudades: Fellise, Fadrex.

### La ciudad

- «quiero que sea el doble de larga. será mas honda, muchos interiores»: 3,6 km de punta a punta y unas cuatro veces más casas. Cambia el «no ampliar» de `07_MAPA.md`.
- Gótica entera, con los mil años encima: «Que se le noten los mil años que tiene pero que las casas nobles tengan su propia arquitectura y estén impecables, como en los libros». A cada clase, la suya.
- **Arcane es luz, color y pincelada.** Los edificios van siempre rectos: «no entiendo por que asumiste que el estilo de arcane significa que en las fotos los edificios estén un poco distorsionados».
- Kredik Shaw: la catedral negra.
- «Todas las [fortalezas] de los libros. Todas con el mismo cuidado por dentro. Serán impecables y ninguna igual.» Doce: las ocho de hoy más Erikell, Haught, Izenry y Geffenry. Falta también el Cantón de la Inquisición.
- Tejados: cada uno suena distinto al pisarlo, y los une el camino de los barrenderos.

### Interiores

- Unas 300 puertas con algo dentro y las demás cerradas: «Nunca entras para nada». Una luz, una ventana entornada o un cartel dicen cuáles son. A mano, las doce fortalezas, los cantones, la Guarnición y Kredik Shaw; con piezas, 40 tiendas y tabernas, 60 talleres y 200 casas.
- Debajo: la ciudad enterrada, las guaridas de bandas y los pasadizos de los nobles.
- Dentro se juega con la luz que se apaga, con el metal que enseña lo escondido y con los escondites de la casa.
- Tiendas: metales, ropa y arreglos; secretos; se roban de noche; baños, comida y cama.
- **El refugio** es el taller de Clubs: al morir se vuelve ahí. Dentro se prepara la noche, se entrena en el desván, el Cobre de Clubs te tapa y se sale de tres maneras (puerta, tejado y trampilla).

### El día y la gente

- «haremos un ciclo de noche larga y dia corto. pero también haremos que las misiones establezcan la hora a la necesaria para esa misión». Noche 35 minutos, alba 3, día 18, anochecer 4. Dormir en el refugio salta a la noche.
- «de día se hará todo lo que se hace en una ciudad de dia. de noche seremos mistborn (no será obligatorio, podemos ser mistborn también de día y algunas tiendas trabajarán de noche)». Preparar la noche, vestirte de otro, perderte entre la gente, y que la ciudad tenga horario.
- Volar de día: «ahora mismo no pasará nada».
- Carruajes, para montarse y conducir: colarte dentro, caer sobre uno en marcha, persecuciones y pasear.
- Cuerpos nuevos de una colección libre, con ropa y pintura nuestras. Andar, grabado de personas; lo demás, a mano.

### Vuelo

- Cuerpo: despacio, de pie y con la capa recta; rápido, inclinado y con la capa detrás; si fallas, manoteas; si encadenas, te enderezas. **Nunca de cabeza:** «dudo bastante que en los libros caigan de cabeza».
- Cámara: elegida por el agente a petición suya, en `09_CAMARA_DE_VUELO.md`.
- Efectos: «pintado, pero tampoco te pases. la idea es que quede bien, no exagerado».

### Pelea

- «el combate aún lo siento flojo y malo. no le llega a gow Ragnarok». Medido en ese juego: un enemigo básico aguanta 6 o 7 golpes y de 5 a 8 segundos. El soldado pasa de 4 a 6 o 7.
- Una barra de vida y otra de aturdimiento, a pincel y solo mientras peleas.
- **Líneas azules:** «TANTAS LINEAS EN PANTALLA A LA HORA DE UN COMBATE CON UN ENEMIGO, SON INCÓMODAS». En pelea brilla el metal en lugar de dibujarse la línea; el hilo sale medio segundo al empujar y, al acabar, vuelven las líneas de volar.
- En grupo, cada uno con su trabajo: el del escudo delante, el rápido a tu espalda, el fuerte te agarra y el asustado corre a la campana.
- «Solo puños y dagas, no es que los hagas nuevos, es que los hagas bien».
- Remate solo en el último de cada pelea.

### Peligro

- La ciudad aprende por dónde entras, con qué peleas y lo que cuentan de ti, y se la puede engañar dejando el pañuelo de otra Casa.
- **Un Inquisidor.** Uno solo; al principio, solo huir. Oye arder tus metales y el Cobre no te esconde del todo. Cambia la decisión de 2026-12-17/18, que los dejaba fuera.
- Nobles que se baten. Los demás enemigos nuevos: «luego veremos eso».
- Metales que se usan poco: «todo lo que quieras siempre que lo hagas bien».

### Música y mapas

- «al estilo de balatro. una sola canción (en realidad, muchas pistas reproduciéndose al mismo tiempo) y que suba y baje el volumen de ciertas pistas según la situación».
- «quiero que hagas una investigación muy profunda en busca de utilidades que buscarle a ambos mapas»: hecha, en `08_DOS_MAPAS.md`. Propuesta: fuera, tinta; dentro y debajo, azul.

### Lo que vio y no eligió

No se da por descartado para siempre, pero no se programa sin preguntarlo otra vez: robar para atreverte a más, quitarle barrios al Ministerio, cosas que pasan solas en la calle, un escondite que crece, las cavernas de Kredik Shaw, la casa que hace su vida por la noche, la sombra del palacio de día, y perros, ballesteros y bandas rivales.

### Medido para estas rondas

| Qué | Hoy | Para comparar |
|---|---|---|
| Cargar la ciudad de golpe | 3,7 s y 449 MB, 4006 edificios | Con cuatro veces más casas, 20,9 s y 1750 MB: habrá que cargarla por trozos |
| Tumbar a un soldado con Peltre | 3,7 golpes, 2,5 s | Ragnarök: 6 o 7 golpes, de 5 a 8 s |
| Hilos azules en plena pelea | De 1 a 11 según la calle, y solo uno va al guardia | — |
| Q contra un guardia a 3 o 3,5 m | Le da 3 de 16 veces; en 7 empuja una farola o una tapa y sales volando | A menos de 2,6 m le da 22 de 24 |

## 2026-12-30 (3) — Plan aprobado y entrega 1 confirmada

- El plan de ocho entregas (`docs/PLAN.md`) queda aprobado: «ya no me importa el tope. haz todo lo necesario». Sin límite de peso.
- **Regla nueva:** «hazme preguntas cada vez que vayas a integrar algo, aunque ya lo hayamos hablado, quiero confirmarlo todo».

### La gente

- «deja los modelos que ya tienes hechos. nos olvidaremos de ellos por ahora»: entran los nueve cuerpos hechos (malla base de MakeHuman, CC0; ropa y pintura nuestras). Quaternius no se deja descargar por código.
- Tú: **él**, con la cara a la vista cuando le da la luz.
- Los justos ahora: Guarnición 3 caras, Casa Venture 3, Matabrumas 2, vecinos 4. El resto, en la entrega 3. La ropa cambia de color para disimular a los repetidos.
- **Cada clase anda a su manera** (grabado de 100STYLE, CC BY 4.0): skaa encogido y mirando al suelo, viejo con pasos cortos, mensajero con prisa, noble erguido con bastón, noble joven presumido, dama con las manos juntas, Guarnición suelta y, parada, de brazos cruzados, Venture con las manos a la espalda, Matabrumas sin prisa. Más adelante, disfrazado, andarás como quien finges ser.

### La pelea

- Soldado y Matabrumas, 6 o 7 golpes; Bruto, 10. Lo que hoy tumba de una vez con metales sigue igual.
- **Las dagas son el arma principal** (decidido por el agente a petición suya: «decide tu. inspírate en Assassin's creed supongo. o que las dagas sean el arma principal»). De frente y atento aguanta lo mismo contra la daga que contra los puños; abierto, aturdido o de espaldas, una puñalada lo mata. Los puños tumban sin matar. Cambia «letales siempre» del 2026-12-18.
- Barra de aturdido a pincel bajo la de vida; llena, cae de rodillas tres segundos y **cualquier golpe lo tumba**; si no haces nada, se levanta y sigue.
- En grupo **nadie te agarra**: el del escudo tapa al herido, el rápido busca tu espalda, el fuerte te rompe la guardia y el asustado corre a la campana.
- En pelea brilla el metal y no hay líneas; al empujar, el hilo sale medio segundo. Volando, las líneas siguen.
- A tres metros, Q empuja al guardia que miras. Remate solo en el último. Puños y dagas rehechos, con una lámina antes de meterlos.

### El vuelo

- Cuerpo: al empujar, de pie y con las piernas juntas; rápido, inclinado y como mucho tumbado; en lo alto, suelto un instante; al caer, los pies por delante; al tirar, un brazo guía; al aterrizar, rodillas dobladas o carrera; si fallas, manoteas.
- Capa hasta el tobillo, de cintas sueltas. Cámara «que respira», con un ajuste para rebajarla.
- Efectos: anillo de ceniza, tu hueco en la bruma y trazos de viento. Sin tejas que se mueven.

### Sensación de juego (cuatro rondas)

- **Todo contesta, y lo pequeño, bajito:** cada escalón suena más que el anterior (andar, saltar, guardia, metal, puñetazo, Acero).
- **El peso lo decide el metal:** sin metales arrancas y frenas con peso; con Peltre, ligero y al instante; cuando se acaba, lo notas en las piernas. No es arrastre: solo se vuelve al peso de cualquiera.
- Trucos que no se ven, los cuatro: la última gota de vida vale más, la cornisa te perdona un palmo, Q y E pulsadas un poco antes esperan al metal, y quien está fuera de la pantalla suena antes de pegar y falla el primer golpe.
- Caer, según la altura: rodillas, mano al suelo o anillo de ceniza; con Peltre caes de pie y se raja el adoquín.
- **El parón crece con el combo:** 3, 5, 7 y 10 fotogramas, y solo os paráis tú y él.
- **Fotograma pintado** en blanco, negro y rojo solo en lo grande: parada justa, el último que cae y caer sobre alguien. Se puede quitar en las opciones.
- Te pegan: el mundo suena lejos medio segundo, el cuerpo se encoge por ese lado y la cámara salta un tercio que antes; con poca vida, carboncillo; casi muerto, solo tu corazón y sus pasos.
- Parada justa: silencio y una sola nota.
- Encender un metal: su símbolo a pincel, un segundo, y se deshace en ceniza, con su nota.
- Encadenar en el aire **sube la música**: viento, tambor, cuerdas y todo; al pisar se van de uno en uno y al chocar se corta. En lo alto, silencio; cuanto más subes, más lejos suena la ciudad.
- **La interfaz ya no tiene que ser casi invisible:** «no hay por que tener una interfaz casi invisible. siempre que se haga bien». Elegida la A, «Viva, a pincel»: vida y metales que arden, juntos abajo a la izquierda; junto a la mira, el metal que se acaba y la tecla que toca; paseando, nada; con Tab, todo.
- A punto de verte, todo a la vez: el mundo se calla, una cuerda se tensa, se nota en el guardia y sigue el arco, pero mejorado: «este no me gusta. y por cierto: se buguea, a veces se queda incluso después de matar al guardia».
- **Siluetas azules:** se quedaban tras la muerte y en T-pose: «creo que tendremos que cambiar el enfoque de las siluetas azules».
- La ciudad te nota: telas, faroles y humo; huellas y charcos; lo que golpeas se rompe. Sin cuervos, perros ni gente que señala.
- Teclado y ratón. El mando, más adelante si lo pide.

## 2026-12-30 (4) · ¿Tiene buena sinergia? (pregunta del director)

> «crees genuinamente que todo lo que estás metiendo tiene buena sinergia? que nada está ahi solo porque el solo queda bonito pero no pega con todo lo demas?»

Respuesta: la base sí; cuatro cosas se estorbaban, porque se aprobaron de una en una y nunca se habían probado juntas. Regla desde ahora: lo que entre te dice algo o cambia lo que haces; y antes de entregar se juega una noche con todo encendido y se propone qué sobra.

- **Una señal, un significado**, y la parada conserva la imagen pintada:
  - Silencio: casi te ven, y nada más. La parada ya no calla la calle: es una nota limpia y la imagen pintada.
  - Casi muerto: tu corazón, sus pasos y el carboncillo, con la ciudad lejos pero no muda. A quien te ataca desde donde no miras se le oye siempre.
  - En lo alto calla el viento; la música aguanta una nota y vuelve al caer.
  - El símbolo de un metal se pinta donde se queda, junto a tu vida: un solo sitio.
- **Colores de la imagen pintada:** los suyos. De noche, negro azulado y blanco; de tarde, rojo, negro y ceniza. El fondo crema del principio subía el brillo de la pantalla de 0,28 a 0,69 y se quitó; con los suyos no cambia (0,30 y 0,25).
- El peso sin Peltre solo toca arrancar, frenar y girar: nunca esquivar, saltar ni golpear.
- **Huellas:** «Solo adorno»: nadie las sigue. **Lo que se rompe:** «Solo se rompe»: no deja metal ni avisa. La bruma no delata a quien quema metales y los faroles que se balancean no avisan a nadie; telas y humo se quedan. No volver a proponerlo sin que lo pida.

## 2026-12-30 (5) — Primero, lo que sale en las fotos

- «modifica el orden. lo que nos permita hacer mejores fotos promocionales va primero». `docs/PLAN.md` pasa de ocho entregas a doce bloques con el mismo contenido. Donde este documento dice «entrega 2», ahora son los bloques 3 y 6; «entrega 3», el 7.
- La imagen pintada, siempre con los colores de noche: negro azulado, blanco frío y rojo solo en el golpe y en la ropa del guardia. Hecho.

## 2026-12-31 — Puños y dagas, aprobados

- «Sí, se quedan»: los seis cortes, el golpe fuerte, la parada y los remates, también el nuevo al que está en el suelo (rodilla en tierra; la hoja al pecho o el puño a la cara).
- **El Bruto:** parado a tiempo no muere de una puñalada, porque quema Peltre; pierde más o menos un tercio de la vida. De rodillas o por la espalda, sí.
- **Fotos promocionales:** «un poco de todo»: un cartel con el título, cuatro capturas horizontales y tres verticales; luego elige.
- **Siluetas:** «las siluetas azules de estaño yo decia. o todas las siluetas azules son de acero/hierro?». La azul en cruz que se quedaba de pie sobre el muerto era de Acero y Hierro; ya no existe: se enciende el metal que lleva encima. La de Estaño es blanca, y desde hoy tampoco queda en los muertos. Falta que diga si el Estaño le vale así.
- Medido con un robot que corta sin pensar: 4,6 s por soldado, y le cuesta de 11 a 44 puntos de vida de 100 (antes, 3,9 s y ninguno: la respuesta del guardia se quedaba congelada). Parando a tiempo, 2,7 s. Tres a la vez sin metales: gana cuatro de seis; con Peltre, siempre, en 4,9 s.

## 2026-12-31 (2) — El vuelo, hecho

- **Cuerpo:** de pie al empujar (3 a 9° de inclinación), 44° al tirar, 69° a toda velocidad y nunca más; al caer, los pies por delante. Manotea 0,9 s, o hasta que coge un metal, si pulsa Q o E sin nada a mano, si choca contra una pared a más de 9 m/s o si le dan en el aire. La voltereta sale: no se eligió.
- **Capa:** acaba a 12 cm del suelo (antes, 35). Cintas de 12 a 19 cm, enteras hasta el último cuarto. En la pelea se estrechan a la mitad y se recogen.
- **Cámara:** la de `09_CAMARA_DE_VUELO.md`, tal cual. Medido en la ciudad: el personaje va al 43 % del ancho. La estela azul se queda.
- **Efectos:** anillo de ceniza (a menos de 6 m del suelo), hueco en la bruma (se cierra en 1,9 s) y trazos de viento (antes, 90 desde 11 m/s; ahora, 36 finos repartidos alrededor desde 20 m/s, de los que se ven cuatro o cinco).

## 2026-12-31 (3) — Luz y calle, hecho

Lo elegido en la ronda de sensación («Telas, faroles y humo», «Huellas y charcos», «Lo que golpeas se rompe») y los dos defectos que se le habían contado (plantas bajas negras y bola naranja de los braseros).

- **Plantas bajas:** el muro de abajo ya no es tres veces más oscuro que el de arriba; tiene zócalo, umbral, ventanas con reja o contraventana y toldos en las tiendas. El adoquín devuelve luz al pie de las casas.
- **Fuego** pintado en braseros y refugios; **humo** en una de cada cuatro casas y en todas las fábricas.
- **A tu paso** se levantan toldos, ropa tendida y estandartes, y el farol se balancea con su luz (27 cm como mucho, unos segundos).
- **Huellas** claras en la ceniza, que se borran solas; **ondas** en los charcos.
- **Lo que se rompe:** cajas y mostradores, si les cae encima un guardia lanzado. Los pedazos se quedan hasta que te alejas 60 m. No dejan metal ni avisan a nadie.
- **De noche en el aire** el personaje se veía casi negro: conserva la tinta, que dice que estás a oscuras, con un filo de luna más ancho.
- Coste: 2,47 millones de triángulos en toda la ciudad (antes 2,11) y 420 mallas pequeñas más; el tiempo de levantarla no cambia (4,8 s). Sin medir en el equipo del director.

## 2026-12-31 (4) — La ciudad gótica por fuera, hecha

- **Formas:** «me gustan las formas, lo que no me gusta nada son las texturas». Kredik Shaw, catedral negra; las ocho fortalezas, cada una con su planta, su piedra, su tejado y su vidrio; casas por clase, con ventanas en punta en las que tienen con qué pagarlas y arcos viejos en las bajas de los skaa. Todo recto.
- **Paredes:** «A · Cada piedra». Cada clase, su material: los nobles y las fortalezas, sillar limpio; los comerciantes, ladrillo y revoque; los skaa, piedra irregular, revoque roto y tabla; fábricas de ladrillo; tejados de pizarra. Cada piedra es una pincelada con su filo de luz. Casi sin marrón: ceniza de día y negro azulado de noche. Se descartó la B (muros lisos con pocas piedras).
- Siete de las ocho piedras parten de superficies de Poly Haven (CC0), repintadas; el sillar de los nobles se dibuja por código.
- **Salón de Elariel** (bloque 4): «De las dos maneras». Puerta grande con guardias, puerta lateral de los criados, un panel de la cúpula que se abre tirando con Hierro para bajar en silencio por la cadena de la lámpara, y el vidrio, que estalla y se oye en toda la fortaleza; lo roto sigue roto hasta que descansas.
- **Estaño:** la silueta se queda blanca. Azul significa metal y blanco significa oído.
- **Voltereta en el aire:** fuera.
- Coste: 2,92 millones de triángulos en toda la ciudad (antes 2,47). La piedra nueva añade alrededor de un 4 % por imagen en el render por software. Sin medir en el equipo del director.

## 2026-12-31 (5) — El salón de Elariel, hecho

- **Entradas:** la puerta grande, con dos guardias; la de los criados, con uno; el panel de hierro de la cúpula, que se abre tirando con Hierro y no hace ruido; y el vidrio, que estalla, pone en alerta a la fortaleza y se queda roto hasta que descansas.
- **Añadidos sin pedirlos el director y aprobados después** («olvídalo, no deshagas nada, sigue como estabas»): 14 invitados (tres parejas que pasean y ocho sentados) que gritan y huyen si se rompe la cúpula; un Lanzamonedas que ronda y un Aplacador mezclado con la gente; el uniforme de Venture teñido de rojo; la cúpula dibujada como una rosa; las paredes sin ventanas, porque en los libros las vidrieras están solo en el techo.
- **La verja del patio queda abierta** y hay dos pebeteros de hierro junto a la puerta grande: «deja las dos cosas».
- Las velas de un interior arden a cualquier hora, también antes de que se enciendan los faroles.
- **Forma de trabajar:** de las tareas que él no ha mandado, «solo avisame de cosas que consuman muchos tokens».

## 2026-12-31 (6) — Fotos y vidrieras

- **Fotos promocionales:** cartel «el sol rojo. me gustaría que agregues cosas cómo la rueda y los mapas, el Allomantic sight, cosas así. y no es necesario que sea una sola imagen, damelas sueltas». Las cuatro horizontales y las tres verticales siguen sin elegir.
- **Vidrieras:** «las vidrieras de todos los lugares tendrán que romperse con sus colores». Hecho en las dos que se rompen (sala de roble de Venture y cúpula de Elariel); toda vidriera nueva que se rompa pasa sus colores a `MistbornGlassShards.burst`.
- **Brillo del metal en la ciudad:** al mirar con Acero o Hierro se encendía una caja azul alrededor de farolas, cruces y agujas. Ahora brilla el propio hierro, como ya hacía el que llevan los guardias («Brilla el metal», 2026-12-30).

## 2026-12-31 (7) — Lo que se lee en pantalla

Tras una partida con todo encendido, el director decidió qué se queda:

- **Cartel del tutorial al empezar:** fuera («está bien quitarlo»). El tutorial sigue en Esc → Tutorial.
- **Lista de teclas:** se queda y se mejora («puede mejorarse, pero lo quiero. es un menú contextual»). Aprobada la versión en lista en la que «aparecen las teclas que hacen algo en ese momento»: dice qué y a qué, con el símbolo y el color de cada metal (S-UI-10). Paseando se ven, más apagadas.
- **Texto largo del encargo:** «puede aparecer de vez en cuando», y tiene que haber «un lugar donde estén todos los encargos». Sale al cambiar lo que toca hacer y nunca en plena pelea. El lugar es el mapa (M), a la derecha: el encargo en curso dice allí lo que toca hacer ahora. Desde el mismo día son dos, pensados para un juego largo:
  - **Libro de viajes** (J; nombre del director): para leer. Se escribe solo con lo que te pidieron, lo que oyes a los guardias, cómo se tuerce el encargo y lo que falta. Los hechos se quedan escritos. Solo usa textos que ya hay: no añade historia.
  - **Lista por barrios en el mapa** (M): para saber qué hay cerca. De lejos, cada barrio con los encargos que le quedan (desde nueve); de cerca, los de lo que ves, del más cercano al más lejano.
- **Nombres de sitio:** «sólo estarán cuando entres al sitio». Se repiten cada vez que entras, salvo si solo has salido un momento (menos de un minuto) o estás peleando.
- **Capa:** se queda como está.
- **Fotos promocionales:** las horizontales y las verticales las elige el agente.

## 2026-12-31 (8) — La carga y la optimización

- **Límite de la prueba de carga:** de 6 a 8 segundos («subimos el limite»). La ciudad gótica tiene más piezas.
- **Optimizar el juego entero queda pendiente**, sin fecha: «optimizar el juego al máximo. incluyendo código y todo lo posible en todo el juego. rendimiento, código, todo, todo». Está en `docs/PLAN.md`.

## 2026-12-31 (9) — Fotos promocionales

- **La luz no es prioridad:** «la luz actualmente no me importa mucho, es algo que no se notara mucho en las fotos, ya que no es un juego con buenos gráficos». La fase 2 de `docs/HOJA_DE_RUTA_FOTOS.md` se descarta.
- **Las cruces de los tejados se quedan,** aunque no sean del canon: «me parecen un buen agregado, me gustan».
- Quiere todo lo de las fotos **en una sola entrega**.

## 2026-12-31 (10) — El aspecto nuevo: piedra real, tinta y luz a pinceladas

Cuarenta preguntas en diez rondas. El director pidió decidirlo todo: «quiero microgestionar todo lo que haras y cambiaras». Meta: «llegar al nivel de far cry 3». Láminas: `laminas/graficos.jpg`, `bordes.jpg`, `paredes.jpg`, `suelos.jpg`, `madera.jpg`. **Esto sustituye a la decisión (9) sobre la luz.**

**El estilo**
- **Rumbo:** «una mezcla entre realismo, borderlands y arcane»: texturas de piedra real, borde de tinta y luz que cae a escalones con el filo de un pincel. Sombras de verdad.
- **Bordes:** fuertes, negros. A todo, y más gruesos en personas y en el metal que se puede empujar o tirar; al quemar Acero o Hierro el metal brilla en azul, como ya hacía.
- **Sol:** rojo apagado, del mismo tono que el cielo. **Día:** cielo gris rojizo y claro, sol rojo visible y humo de las fraguas.
- **Noche:** sin luna. La bruma da un resplandor azulado suave y sin sombras; las sombras salen de faroles, ventanas y antorchas.
- **Personajes:** no se tocan. «me parece que se te da muy mal modificar cualquier cosa que tenga que ver con los personajes». Solo llevan el borde.
- **Capa:** «arregla los pinchos, no me importa que tape la cabeza».
- **Pelea:** cada corte deja un trazo de tinta, blanco con borde negro, que se rompe al acabar; chispas y polvo, igual.
- **Rendimiento:** «actualmente en mi portátil el juego va a 60 (antes de la ciudad nueva) asi que primero concéntrate en que se vea bonito».

**Los materiales** (Poly Haven, CC0)

| | Paredes | Tejado | Suelo |
|---|---|---|---|
| Nobles, fortalezas, Kredik Shaw | sillar liso (`medieval_blocks_03`) | teja gruesa (`grey_roof_01`) | losa grande (`stone_pavers`) |
| Muralla y zócalos de fortaleza | sillar rústico (`sandstone_blocks_05`) | | |
| Comerciantes | ladrillo grande (`brick_wall_001`) | teja pequeña (`roof_tiles_14`) | adoquín gastado con surcos de carro (`cobblestone_05`) |
| Skaa | tabla con clavos (`medieval_wood`): «las casas de los skaa son de madera» | tablilla (`roof_slates_02`) | adoquín roto en barro, sin verde (`cobblestone_large_01`) |
| Industria | | | tierra con escoria (`stony_dirt_path`), con rejas y chapas de hierro que sirven de anclaje |

**Las calles**
- **Plazas:** en las de Peltre, Bronce, Latón, Cinc y Estaño, su símbolo en piedra y metal, tan grande que se lee desde el aire. En las demás, la rosa de Luthadel, anillos y surcos de carro.
- **Encrucijada Cuatropozos:** la que se llamaba Plaza de los Recovecos, nombre nuestro. Es el cruce con mucho paso más cercano a la guarida de Camon, que en el libro pide limosna tres calles al oeste. Cuatro pozos, fuente de cobre con la estatua del Lord Legislador y mendigos.
- **En la calle:** puestos, carros y barriles; suciedad y vida; obras del Lord Legislador; rampas y cubos para echar la ceniza al Channerel; comedores de obreros; carros con barrotes y comisarías aplacadoras, de momento solo como edificios y objetos. Ropa tendida, toldos y cables: no los marcó.
- **Ceniza:** cae hasta que aparece la bruma. Donde se espera limpieza la barren cuadrillas; donde no, tapa casi todo el suelo, con caminos pisados en el centro y montones contra las casas. No cambia la velocidad ni el sigilo.
- **Agua:** negra, con costras de ceniza y los faroles reflejados a pinceladas.

**El día** (segunda entrega)
- **Horario:** alba, los skaa van a las fraguas; mañana, cuadrillas, mercado y carros; mediodía, comedores llenos y nobles de paseo; tarde, vuelta a casa; anochecer, faroles y bruma; noche, guardias y carruajes a los bailes.
- **Gente:** «nos basaremos en Assassin's Creed Black Flag». Hasta 100 personas alrededor, en corrillos de tres a seis; metido en uno y andando despacio, los guardias dejan de fijarse. Se mide en el portátil y, si no puede, se baja.
- **Cuadrillas:** limpian de verdad la ceniza. Solo se ve.

**Entregas:** dos. La primera, piedra, suelos, plazas, objetos de la calle, tinta, luz, noche, agua, efectos y capa. La segunda, el día y su gente. No hay sesión de fotos aparte: «las imágenes promocionales las sacaré de las imágenes que siempre me vas dando».

**Al integrar la primera entrega**
- «Sí, mételo».
- La sombra del atardecer, un poco más clara que en las láminas, para que se distingan la madera y el suelo. La noche no cambia.
- La calidad con la que arranca el juego no se toca. Primero bonito; la optimización de todo el juego sigue pendiente.

## 2026-12-31 (11) — El día y su gente

- **Encargos y hora:** «se pone la hora necesaria para empezar la misión pero el reloj no se para. si tardas mucho amanece». Un encargo empieza cuando lo eliges en el mapa o en el libro y llegas al sitio; el robo, al entrar en la fortaleza. Al acabar uno, el siguiente llega solo mientras sea de noche; de día, no.
- **La capa:** «puedes elegir ponerla o quitarla. de noche se pondrá automáticamente y ciertos guardias no harán nada si te ven con ella hasta que los ataques o algo asi». Concretado: de día el soldado raso no hace nada, Buscadores y Matabrumas te dan el alto, y con ella no te escondes en un corrillo. «de noche con la capa tampoco deben hacerte nada»: ni aunque te vean usar metales; siguen contando el ataque, la zona vigilada, el cuerpo a cuestas y los cazadores que ya te persiguen.
- **Segunda rueda** «al estilo de red dead redemption 2»: con Tab abierta, la rueda del ratón pasa de metales a ropa. Más vestimenta irá ahí.
- **Hablar con la gente:** «todo lo de las interacciones con npc se quedará para un futuro plan de IA avanzada».
- **Carruajes:** que circulen ya, con caballo de una colección libre (enseñado y aprobado). Conducirlos, en el bloque de la ciudad viva.
- **La hora** se ve en el mapa y en la rueda, y una línea la dice al amanecer, a mediodía y al caer la noche.
- **Dormir:** mantener G en un refugio; de día hasta la noche y de noche hasta el alba.
- **Sonido del día:** murmullo según la gente que tengas cerca, cascos, ruedas y escobas.
- **Medido por software, sin tarjeta gráfica:** cien personas cuestan 0,23 ms de cálculo por imagen; dibujarlas, entre un 8 % y un 35 % más en calidad alta y hasta un 12 % en baja (70 personas). En el portátil del director, sin medir.

## 2026-12-31 (12) — Prueba de combate de cero y arreglos que vienen

- **Combate:** «el combate se siente horrible. quiero hacer que se parezca lo más posible al de god of war Ragnarok». Se rehace de cero en una prueba aparte: «no solo se trata de animaciones. sino de pesos, game feel, aguante de los enemigos, cantidad de enemigos que te atacan, cámara, todo». Con las animaciones que ya hay. No entra en el juego hasta que le guste. Entró el 2027-01-01; la prueba se borró ese día y queda en el historial de git (`c2b197f`).
- **Destello de impacto:** «debería ser sólo en el último enemigo de una pelea». Se quita del golpe del cielo y de la parada justa. Hecho en el juego el 2027-01-01, con la pelea nueva.
- **Encargos:** alguien de la banda te espera en el sitio, con marca en el mapa y sobre la cabeza; te acercas, pulsas una tecla y empieza. A cualquier hora: dejan de cambiar la hora (sustituye a lo dicho en la sección 11). Hecho el 2027-01-01.
- **Pasar el tiempo:** en cualquier sitio donde nadie te persiga ni te vea te sientas y eliges alba, mediodía, anochecer o medianoche; el cielo corre a la vista. Hecho el 2027-01-01.
- **Paredes:** solo te agarras si mantienes Espacio; correr por la pared al llegar rápido sigue igual. Hecho el 2027-01-01.
- **Tirar con E:** no se toca hasta que enseñe dónde falla.
- **Personaje en 3D a partir de su hoja:** para después.
- **Rendimiento:** «el juego ya va fluido, no hace falta mejorar eso por ahora».
- **Ciudad:** «me sigue pareciendo demasiado pequeña»; hay que pensar en cómo mejorarla en general y en mejores formas de entrar en los sitios. Para después de la prueba y los arreglos.

## 2026-12-31 (13) — La prueba de combate, comparada solo con God of War

- **Lo que falló en la primera versión:** «fallan los avisos no me dejan claro cuando contraatacar y a veces no aparecen, y las animaciones creo que son muy lentas». «El impact frame debería durar un poco mas, unos 3 frames».
- **Vara de medir:** «compara sólo con god of war. busca un vídeo de combate contra minions y desde ahi recrearas». Se copia cómo se juega y cuánto dura cada cosa; nada de sus animaciones, sonidos, modelos ni interfaz.
- **Medido a ojo, fotograma a fotograma, en Ragnarök contra saqueadores básicos** (±0,05 s): golpes ligeros cada 0,45–0,7 s, con el arma cruzando en 0,05–0,1 s; cada golpe mueve al enemigo cerca de un metro y lo deja mirando a otro lado; el último lo lanza por el aire; 5–7 golpes y 2,5–4 s por enemigo; ataca uno y los demás esperan a 5–8 m sin pararse; el enemigo carga con todo el cuerpo unos 0,4 s y se queda doblado 0,6–0,85 s después; los golpes especiales llevan un anillo amarillo o rojo que crece unos 0,6 s y se rompe, y los normales no llevan ninguno; quien no ves sale como una flecha pegada a la cintura, amarilla, y roja 0,55 s antes del golpe; Kratos queda a un tercio de la pantalla y ocupa la mitad del alto; se rehace de un golpe en 0,55–0,7 s.
- **Diferencia a propósito, por confirmar:** en la prueba **todos** los golpes llevan anillo (blanco, dorado o rojo) y se pone blanco y grueso justo mientras la parada funciona. En Ragnarök los normales no lo llevan. T lo cambia para comparar.
- **Impact frame:** ya eran tres imágenes (0,05 s a 60 por segundo). Ahora son tres dibujos distintos de dos imágenes cada uno, 0,1 s. Solo en el último enemigo.

## 2026-12-31 (14) — La prueba de combate, segunda opinión

- **Vale como está:** «me parecen bien todos los golpes en general»; «me parecen bien todos los anillos». El anillo sale en todos los golpes; la tecla T desaparece.
- **Colores:** «no entiendo por que algunos son blancos». Quedan dos: dorado, guardia (y parada si es a tiempo); rojo, esquivar. La guardia frena todos los dorados.
- **El anillo se cierra:** «me gustaría que el anillo se vaya cerrando, no abriendo, sería más intuitivo». Se cierra sobre un círculo pequeño fijo; cuando llega, arde 0,24 s, que es lo que dura la parada.
- **Marcar:** «debería existir algun tipo de marcar al enemigo cómo en el GoW». Clic central o X; ratón a un lado cambia de enemigo; al morir pasa al más cercano.
- **Por la espalda:** «siento injustos los ataques por detrás porque no avisan bien». El soldado rodea hasta que lo ves antes de cargar. Si le das la espalda más de 2,6 s, su anillo se cierra sobre ti, con una flecha grande, un grito y la mitad más de tiempo. La guardia te gira hacia él y la cámara te sigue si lo paras.
- **Impact frame:** «sigue estando flojo». Tres dibujos con encuadre, giro y luz propios, 0,25 s en total, con el mundo parado y en silencio, y después una caída lenta. Sigue siendo solo del último enemigo.

## 2026-12-31 (15) — La parada de la prueba de combate

- «muchas veces fallo el parry, deberías dar un margen según lo que otros juegos dan». El margen ya era parecido (0,24 s; las cifras que circulan para Sekiro y Ragnarök son de 0,20 a 0,23 s, sin fuente oficial). Fallaba la tecla: un toque corto bajaba la guardia antes del golpe, y en mitad de tu propio combo no se leía.
- **Ahora:** cuenta el momento en que pulsas, no si sigues pulsando, y vale también en mitad de tu golpe. El margen es de 0,30 s y perdona 0,08 s después del golpe. Un toque deja la guardia puesta 0,45 s. Pulsar dos veces en 0,35 s deja la segunda con la mitad del margen, para que machacar la tecla no sirva.

## 2027-01-01 (1) — Monedas a las piernas y pelea con metales

- **Piernas, aprobado:** «me cansé de lanzarles a las piernas y siguen caminando igual». Ninguna moneda en la pierna tumbaba. Ahora la rodilla tumba a la primera; el muslo, la espinilla o el pie, a la segunda; con Peltre, a la tercera. Está 2,7 s en el suelo. Desde la segunda herida cojea a 1,15 m/s y ya no corre (`legs_give_way`, `LAME` en `guard.gd`).
- **La pelea nueva entra en el juego:** «ya probé la v4. me encantó, ponla en el juego y haz lo que haya que hacer».
- **Solo los metales físicos cambian la pelea:** «como son peleas fisicas, haremos que los combates solo sean modificados por los metales físicos». Latón y Cinc no.
- **Unos contra otros:** empujar a un soldado contra otro o contra una pared, sí; «los soldados que puedes empujar dependerán de su peso».
- **Peltre y golpe rojo:** si quemas Peltre, paras el rojo de un enemigo normal, pero no el de uno que también lo quema. Si no lo quemas, no puedes parar ningún golpe de un enemigo con Peltre.
- **Estaño:** «no es que oigas al de tu espalda antes, sino que tienes más tiempo para hacer el parry».
- **Lanzamonedas:** nada de moneda atascada entre los dos. Desvía o para las tuyas y «me obligue a pelear cuerpo a cuerpo con el».
- **Atraedor:** roba la bolsa de monedas.
- **No marcada:** moverte con su coraza (salir por encima o acabar a su espalda).

## 2027-01-01 (2) — La pelea nueva, en el juego

- La pelea de la prueba v4 sustituye entera a la anterior, con las reglas de la sección de arriba. Cómo quedó y cuánto mide: `docs/BIBLIA/12_COMBATE.md`.
- **Reglas que desaparecen con ella:** la parada con R ya no quita la porra ni deja sin sentido con Peltre (rompe su equilibrio; cae cuando se vacía y se remata con F).
- **El peso:** la coraza la llevan unos sí y otros no. Un soldado de cuero sale volando; uno con coraza te aparta a ti, salvo que quemes Peltre o tengas una pared detrás.
- **Teclas:** «Espacio me gusta para esquivar y rodar». En pelea, Espacio esquiva y dos veces rueda, como en Ragnarök en PC; con Mayús salta, y lejos de una pelea también. R sigue siendo la guardia (en Ragnarök es Q, aquí el Acero) y el clic derecho apunta.
- **Imágenes:** «no quiero fotos de peleas / sólo quiero el sistema de pelea bien hecho». El combate se entrega para jugar, sin láminas.

## 2027-01-01 (3) — Paredes, encargos y pasar el tiempo

- «Sí, los tres»: se hacen los tres arreglos de la sección 2026-12-31 (12).
- **Paredes:** sin Espacio mantenido no te agarran nunca.
- **Encargos:** seis personas de la banda, una por encargo, cada una en su barrio. G habla y empieza. Se quita el arranque a 60 metros, el encadenado automático y la noche forzada, también en el robo.
- **Decidido al hacerlo, por confirmar:** «Apaga los faroles» no se puede empezar de día, porque no hay faroles encendidos; quien te espera te lo dice.
- **Pasar el tiempo:** sustituye a dormir en el refugio; allí, mantener G hace lo mismo. Sentarte no cura ni repone metales.

## 2027-01-01 (4) — Orden nuevo, limpieza, volumen y F9

- **Orden:** «desde lo que menos tokens gasta a lo que más», sin lo que no puedo hacer yo («quita todo lo que no puedas hacer tu»). La lista está en `docs/PLAN.md`.
- **Limpieza:** se borra `prueba_combate/`, se ponen al día los documentos y se cierran sin mezclar las dos propuestas de GitHub del 8 de diciembre. Sus ramas se quedan.
- **Volumen:** una barra para todo el sonido en Opciones. Cuando haya música, tendrá la suya.
- **F9:** «tu benchmark está mal», y era verdad. Quitaba los recortes automáticos con los que se juega, y su cifra de procesador era la del peor fotograma de cada segundo. Ahora hace primero el vuelo tal como juega el director y después con todo encendido. El mismo error hacía creer al recorte automático que el freno era el procesador.
- **Lanzamonedas y Atraedor juntos:** «No, déjalos así».
- **Pantalla de créditos:** ofrecida y no marcada. Los créditos siguen en los `CREDITOS.txt` del proyecto.
- **El mercado:** sin decidir. El director preguntó antes si la ciudad se borra: no, se agranda (bloque 6).

## 2027-01-01 (5) — Mercado, pasos, fallos de las fotos y tutorial

El director: «haz todo lo que piensas que se puede hacer completo incluyendo la entrega». Los detalles los elegí yo.

- **Mercado:** cada puesto cercano tiene su vendedor, hasta el 65 % de la gente que cabe; compradores, solo en los primeros. Sigue habiendo cien personas como mucho. De noche, quien estaba en medio de una plaza también se va a casa.
- **Pasos:** suenan distinto en piedra, tierra y ceniza, madera y pizarra. Los tejados de tabla (skaa y muelles) suenan a madera; los demás, a pizarra. Es solo sonido: los guardias oyen lo mismo en todos.
- **Fallos de las fotos:** la ceniza de los tejados y la costra del río ya no parecen camuflaje; los manteles de Elariel son de tela. Los demás de la lista ya estaban bien.
- **Tutorial:** dos lecciones nuevas, PELEAR y LATÓN Y CINC, antes de VISIÓN. Encargos, pasar el tiempo, mapa y libro de viajes se explican en el cartel del final.

## 2027-01-01 (6) — Rondas de preguntas para la semana siguiente (69 en adelante). Nada de esto está programado

Petición: «quiero microgestionar cada cosa para cuando empiece la semana siguiente ya sepa todo lo que haremos». Entre comillas, sus palabras.

- **69 · Qué le falla al Acero y al Hierro** (el juego elige, sale siempre a tope, el Hierro va recto, no se nota el metal): «todas esas pasan, pero no los siento mal, los siento bien». No se tocan.
- **70 · Balancearse con el Hierro:** «haremos uso de el focus para eso. ya pensaremos en eso después de las preguntas».
- **71 · Fuerza de Q:** siempre a tope, como hoy.
- **72 · Antes de pulsar Q o E:** brilla más el metal elegido y sale un trazo corto hacia donde irás. En la pelea no.
- **73 · Cuándo falla:** «excepto lo de que el metal se acabe. no me gusta el sistema de recargarlo. debería ser pulsando R cuando estás señalando al metal en la rueda, no en un botón debajo».
- **74 · Anclajes propios:** «no, puras monedas y anclajes de la ciudad. (y quitaremos las barras de metal que hay hoy)». Son las de bronce que se clavan desde el mapa (78: «las que ponemos nosotros»).
- **75 · Inventos:** subirse encima de un carruaje; abrir puertas con metal; «también que se puedan trancar(aprovecharemos el estilo de los menús contextuales para trancar las puertas cómo en watch dogs)»; que cedan las puertas de metal de Venture, la caja fuerte y cosas así; «haremos un sistema que involucre peltre y acero/hierro para conseguir ciertas cosas».
- **76 · Metal de los demás:** robar llaves y bolsas. **84:** «siempre de un tirón y siempre se dan cuenta. para robar hay que matar».
- **77 · Frascos:** «al principio llevarás un frasco por metal, los cuales se usaran pulsando R señalando el metal en la rueda. y uno que los tenga todos, el cuál será un botón en la interfaz de la rueda que se activará como se activan hoy los metales(la cantidad es provisional hasta estudiar el diseño) luego se podrán llevar mas». **83:** las ampliaciones salen de todo: «encargar, comprar, explorar, la historia. al estilo de hollow knight con las máscaras».
- **79 · Trancar una puerta:** «aguanta un rato y gasta acero. tendrá un tiempo específico para que no se gaste todo»; con poco metal, se gasta y abren; «el metal utilizado dependerá de hacia donde abre la puerta desde donde tu estas».
- **80 · Peltre con Acero o Hierro:** «con peltre te plantas y puedes aguantar para tirar. gastará mas metal. con el focus activado podrás ver goznes, cerrojos, marcos, puntos debiles en general que te permitirán hacerlo gastando poco metal».
- **81 · Torres:** «una cinemática que te diga todo lo que se te desbloqueó. al estilo far cry con las torres de radio y también quiero que se dibuje en el mapa con una cinemática también. me gustaría que sea un viaje rápido (ahora mismo no es necesario pero espero que la ciudad se agrande tanto que si lo sea)».
- **82 · Focus:** «la cámara lenta es lo que cuesta. con el focus puesto no podrás disparar ni luchar».
- **85 y 89 · Guardias que rodean:** «yo amo los sistemas de ia npc complejas, pero: encajaría?». Listos al perseguirte (se reparten, te cortan el paso y lo gritan); en la pelea, las reglas de hoy.
- **86 · Dónde te buscan:** tu silueta en el último sitio donde te vieron, solo con Estaño.
- **87 · Ceniza que cae y te delata:** no.
- **88 · La ciudad aprende de:** monedas a la cabeza, entrar siempre por arriba, matar a muchos y abusar del Acero. Las cuatro.
- **90 · La gente:** bandos que chocan solos. **93:** Casas nobles, bandas de ladrones y el Ministerio; «las casas nobles al principio estarán bien. a medida que pase la historia y tu vayas haciendo cosas se irán tensando las relaciones».
- **91 · Por el aire:** si la alarma sube mucho, te sigue un Lanzamonedas volando.
- **92 · Escapar:** quitarte la capa, entrar y trancar, callar al que avisa y dejarlos atrás. Las cuatro.
- **94 · Culpar a otro:** sí, dejando la insignia de otra Casa.
- **95 · Choques:** «me gustarían muchos, pero que encajen con lo que podría pasar canónicamente».
- **96 · Dañar a inocentes:** se puede, sin más; te persiguen un rato y se olvida.
- **97 · Viaje rápido:** torres de noche y carruajes de día, pagando; el reloj avanza lo que se tarda.
- **98 · Coleccionables:** mezcla de los que cambian algo, trozos de mejoras e historias. **99 · Cómo se encuentran:** «para más adelante, ahora mismo no se me ocurre nada y necesito que hagas una investigación extensa de diseño de coleccionables».
- **100 · Al cien por cien:** nada se pierde, porcentaje por barrio, logros de habilidad y algo al llegar al final.
- **101 · Enemigos:** «sólo los canónicos. gente que no puede quemar metal. brumosos de los 8 metales. a veces solos, a veces en grupos completos, a veces en grupos incompletos. a veces nacidos de la bruma, a veces grupos de varios alomanticos de el mismo tipo, a veces mata brumas. los enemigos de "elite" serán inquisidores». Fuera perros, ballesteros, escuderos y sargentos.
- **102 · Armas:** «tendremos bastón de duelos(no letal) y dagas(letal). sin puños. para elegir si matamos o no a ciertos ejemplares de las casas».
- **103 · Movimientos que se aprenden:** no; todos desde el principio. **104 · Dificultad:** una sola.
- **105 y 109 · Bronce:** cada metal tiene su pulso. Nadie quema todo el rato. El silencio no dice nada; lo que delata a un Ahumador es un pulso que se corta al entrar en su nube. Con él derrotado se oye a los demás.
- **106 · Aplacador y Encendedor enemigos:** parte de «un complejo sistema de moral para los npc que quiero implementar para que influya que aliados tiene, donde está, que tipo de aliados son, etc»; también cuenta quién los aplaca o enciende: con un aplacador en el grupo «será fácil para ese aplacador aplacar el miedo de un compañero y difícil para mi encender su miedo». El Buscador en la pelea: lo decido yo.
- **107 · Inquisidores:** «no hay uno solo».
- **108 · Inconscientes:** «depende de como lo hayas noqueado. como en gta 6».
- **110 · Moral, qué la mueve:** lo que te ha visto hacer, lo que se cuenta de ti, su jefe y su Casa, cuántos compañeros tiene y de qué tipo. La noche y la bruma, no.
- **111 · Cómo se ve:** «las emociones al estilo de Life is Strange True Colors».
- **112 · Hasta dónde:** huir o rendirse, atacar a lo loco, volverse contra los suyos, ayudarte. «no debe estar nada bloqueado. si por casualidad enfuereces a un npc que odia a su compañero, probablemente se vuelva contra el. quiero un sistema complejo y que ningún npc sea igual. que sean aleatorios, siempre se cargarán con una lista de parámetros aleatorios y otros fijos(como la ubicación, no podemos poner que spawnee en la fortaleza lekal un guardia venture, por ejemplo)».
- **113 · Halo de emociones:** «se verán quemando cinc y latón».
- **114 · Al azar en cada NPC:** valor y genio, lealtad, odios y amistades, lo que piensa de los alománticos; «puedes poner incluso más».
- **115 · Que te recuerden:** no. «los enemigos son minions, no creo que quede bien que te recuerden».
- **116, 119, 120 y 122 · Lo que saben de ti, como en GTA 6:** «saben de ti(el arma si la vieron, tu cara si la vieron, la ropa si la vieron, etc)». Te libras cambiando lo que vieron. Nada de carteles: iconos a pincel de ropa, cara, arma y metal. «el arma también puede ser una moneda, o incluso si te ven agarrar y lanzar un objeto de el entorno, sabrán que eres un mistborn, pero si te ven solo lanzarlo, pensaran que eres un lanzamonedas, si los empujas también pensaran que eres un lanzamonedas, si los jalas con hierro de la armadura pensarán que eres atraedor, cosas complejas asi. también serán inteligentes»: si ven lanzar un barril que no pudo llegar allí empujado, «intuiran que lo atrajiste para lanzarlo y sabran que eres un mistborn, actuando en consecuencia». Cuánto dura inconsciente cada uno queda sin decidir.
- **117 y 121 · Encender metales:** los testers piden atajos para «pasar de lanzar monedas a empujar emociones»; «me gusta mucho la rueda». «peltre y cobre está bien que actuen todo el rato mientras arden, pero estaño y bronce no, yo quiero elegir cuando escucho con estaño(solo esto, pero quiero separar escuchar de quitar bruma, quiero que quitar bruma si sea solo activarlo y que ya actue, pero escuchar y que aparezcan siluetas me gustaría que sea pulsando) y cuando escucho con bronce».
- **118 · Conjuntos de metales:** vienen hechos y los cambias.
- **123 · Nivel de búsqueda:** cinco púas de hierro junto al minimapa, que se clavan una a una; con la quinta viene un Inquisidor.
- **124 · Sitio caliente:** hasta que amanezca.
- **125 · Escuchar:** con V, Estaño y Bronce a la vez, «y ambos se gastarán, si no hay alomanticos en la zona, no gastará nada, si sí hay pero hay una nube de cobre, gastará muy muy poco y más a medida que más alomanticos haya». **130:** ese gasto mínimo delata al Ahumador; es un secreto que el juego no explica.
- **126 · La rueda, por parejas:** «haremos que la rueda se active por parejas y servirá para rellenar los metales como ya dijimos. acero/hierro activarán Allomantic Sight. Peltre/Estaño activarán no ver las brumas y todo lo que hacen Peltre y Estaño cuando están activos(excepto Escuchar). Cobre/Bronce Activarán tu nube de cobre». **129:** Cinc/Latón, ver las emociones. **131:** Peltre y Estaño, cada uno por su lado: «esos deberán ser activado uno solo pero que quede bien diseñado».
- **127 · Lo que creen que eres:** cambian contra un Lanzamonedas, un Atraedor o un nacido de la bruma, y si no lo saben dudan. «dependerá también de sus posibilidades, no sería justo que puedan spawnear matabrumas si son unos enemigos random que te aparecieron en un techo y no tienen manera de buscar refuerzos». **128 · Engañarlos:** «estarían mal colocados y su moral cae».
- **132 · Cinc y Latón:** «solo será posible en el entorno de el sigilo, cómo en watch dogs. supongo que tendremos que implementar las coberturas».
- **133 a 136 · Coberturas:** con una tecla, nunca solas; de una a otra con un trazo en el suelo, y a las altas con Acero o Hierro en silencio. Desde ahí: moneda de señuelo, empujar cosas lejanas y escuchar mejor; agarrar al que pasa, no. Escuchando a alguien con V aparece una línea con el porqué de lo que siente.
- **137 · Dibujo de la rueda:** la rosa de hoy con ocho pétalos; las parejas unidas por un trazo, Peltre y Estaño sueltos; cada pétalo enseña cuánto queda y sus frascos; en el centro, el frasco con todos.
- **138 · Orden de la semana que viene:** sin decidir; «aún faltan cosas que planear creo».
- **139 · Confirmar antes de integrar:** «Solo lo que no esté decidido». Lo escrito en estas rondas se hace y se entrega; se pregunta solo si algo no encaja o aparece una duda nueva.
- **141 · Fortalezas:** «serán rejugables y ENORMES. tendran varias formas de entrar. esas formas de entrar pueden ser recordadas por los npc o no, dependiendo de si lo descubren, y la próxima vez que intentes entrar, de alguna manera ese lugar por el que entraste será más seguro. estará tapiado, con más seguridad, cualquier cosa. las fortalezas deberán ser de el tamaño de fortalezas, que tengan espacio para moverse dentro, ya que habrán muchas habitaciones, túneles entre ellas, atajos entre una habitación y otra que pueden ser o no descubiertos por los npc y los bloqueen, cosas asi».
- **142 · Interiores:** sin corte, siempre; se montan al acercarte y se quitan al alejarte.
- **143 · Trepar:** «siempre se podrá trepar cómo en Assassin's creed. creo que no estás teniendo en cuenta que en algún momento se acaban los metales en medio de una misión». Trepar no gasta nada.
- **144 · Ciudad al agrandarla:** dos alturas, patios y pasajes, huecos grandes y fuera de la muralla. «respetaremos en la medida de lo posible la arquitectura de el mapa canónico, pero ciertas consesiones están permitidas, porque no es un mapa bien pensado y faltan miles de cosas(como casas menores, las comisarías no aparecen creo, cosas asi)».
- **145 · Fortaleza por dentro:** zonas con su carácter (salones, cocinas y servicio, cuartel, aposentos, sótanos, tejados), cada una con su gente, su ropa y su peligro, y un gran salón en medio que se ve desde casi todas.
- **146 · Entradas aprendidas:** «que este tapiado o vigilado no quiere decir que sea infranqueable. pero de todos modos pondremos un balance para cuando ya hayan "tantas entradas usadas" de "tantas entradas posibles" se vayan aflojando algunas(al azar)».
- **147 · Por qué volver:** cambia lo que hay que hacer, zonas que no pudiste abrir y lo que tú dejaste. «por la historia también tendrás que volver. la vez pasada tuviste que matar a un noble de esa casa, hoy tienes que intentar meter un cuerpo de un noble asesinado en otra casa y dejarlo en un cuarto de esa fortaleza».
- **148 · Sin metal en plena misión:** quitarles los frascos a los alománticos. «los frascos serán escasos, con un ratio de obtención, no los tendrán siempre, y no siempre atacarán todos los tipos de brumosos, obviamente».
- **149 · Volar con un cuerpo a cuestas:** «vuelas distinto, puedes elegir llevarlo caminando/corriendo si deseas, o puedes, de alguna manera, conseguir un carruaje». Vuelas distinto: con Peltre, pesas el doble, subes menos, caes antes, suenas más y lo que empujas cede más.
- **150 · Dinero y monedas:** «tendrás los dos tipos de moneda. se contarán como decimales (los números enteros serán oro y los decimales serán bronce, o no se, eso se me ocurrió) puedes llevar cierta cantidad máxima de monedas en la bolsa, esas te servirán tanto para comprar como para volar. el resto de tu dinero se queda en la guardia. si te gusta andar con mucho dinero, te tienes que preocupar de no gastar muchas monedas peleando o volando(o recogerlas) en cambio si te gusta gastar muchas monedas lanzandolas o volando, es recomendable traer muchas de cobre, pero no podrás comprar nada hasta que vayas a la guarida».
- **151 · De dónde sale el dinero:** robando en fortalezas, encargos y asaltar envíos. Trabajos de día, no para ganar dinero.
- **152 · El refugio (taller de Clubs):** se llena de lo que robas, crece con dinero, llega gente y corre peligro.
- **153 · La bolsa:** solo el tope, contando monedas y no valor; no suena.
- **154 · Recoger monedas:** «se recojen al pasar y con E cuando no apuntas a ningún metal específico o cuando lo mantienes cuando estás apuntando a alguna moneda en un principio».
- **155 · Tiendas:** perista escondido, quien vende metales, sastre y tabernas. «los alias pueden ser descubiertos, pueden existir, pero dependiendo de la situación pueden ser descubiertos. brisa y dockson lo dejan claro. investiga tu cómo lograrlo».
- **156 · La ropa:** abre sitios y pide comportarte; los de su mismo oficio sospechan antes.
- **157 · Alias:** se montan por piezas: ropa del sastre, papeles falsificados y alguien que te avale. Con dos vale para la calle; con las tres entras por la puerta de una fortaleza.
- **158 · Qué lo delata:** alguien ata dos caras, te portas mal para tu papel, quemas metal cerca de un Buscador sin Cobre y el Ministerio comprueba tus papeles en uno o dos días, sin que lo sepas hasta que vuelves.
- **159 · Cara a cara:** eliges entre dos o tres respuestas cortas mientras aplacas o enciendes. Es la excepción a la 132: aquí Cinc y Latón se usan hablando, sin cobertura.
- **160 · Alias quemado:** el nombre se pierde, y quien lo avaló acaba interrogado y puede que tengas que sacarlo. Montas otro con otra cara (barba, maquillaje, plataformas, como Dockson).
- **161 · Preparar la noche:** «una maqueta en la mesa con planos y cosas. ESE SERÁ EL MAPA 3D. pero no elijes por donde entras, sino lo que sabes y lo que crees saber(por ejemplo si crees que la mansión tiene cierto tamaño y tu sabes que has explorado tanto. cosas asi)».
- **162 · Qué averiguas de día:** entrar con un alias; sobornar y amenazar.
- **163 · Carruajes:** se conducen de verdad, pesados y lentos al girar: para mover un cuerpo, colarte como cochero o huir.
- **164 · Edificios que se añaden al mapa canónico:** cuarteles de la Guarnición, sedes del Ministerio (Finanzas, Recursos, Ortodoxia, Inquisición), Casas menores y forjas y fábricas.
- **165 · El mapa M y la maqueta:** «M enseña la maqueta cuándo estás dentro de el lugar, no se dibuja lo nuevo que aprendes ahi mismo, sino cuando vuelves al taller, el personaje lo dibuja de memoria. como en hollow knight».
- **166 · Saber y creer:** «cosas simples. lo que sabes es rígido y lo que no sabes es descontinuado».
- **167 · Lo que te cuentan puede ser mentira,** y se nota si miras sus emociones mientras habla.
- **168 · Quién la rellena:** «será un puzzle de todo lo que sabes. te dan opciones y el personaje coloca las cosas según tu elegiste. al final de lo que sabes se te pregunta si confirmas. puedes editarlo siempre que quieras excepto cuando tienes la fortaleza completa y bien hecha».
- **169 · Si colocas algo mal en la maqueta:** lo descubres dentro; nadie te corrige.
- **170 · Fortaleza completa y bien hecha:** la maqueta se pinta y queda expuesta, y cuenta para el cien por cien.
- **171 · La vista azul de la ciudad se cambia por una maqueta:** «será una maqueta de la ciudad completa, cuando lo abres te permite elegir qué edificio quieres revisar. no serán solo las fortalezas (que no son 8, sino 10 creo) sino todo edificio importante (cantones, comisarias, bandas de ladrones[aunque estas ultimas no tendrán maqueta en la guarida a no ser que sean muy importantes])». Comprobado en las fichas de los libros: son diez Grandes Casas; en el juego faltan **Erikell y Haught**.
- **172 · Sobornar y amenazar:** «depende de la persona y de sus emociones. si consigues llevarlo a la emoción correcta, hasta el más leal resbalará».
- **173 y 174 · Árbol de habilidades:** «creo que quitaré el árbol de habilidades. todo se podrá hacer desde el principio. que crees?». Le he dicho que sí, que se quite. Sustituye a «Progresión: árbol de habilidades» de diciembre y a los niveles del Bronce por nodos; se crece con frascos, dinero, ropa, alias y maquetas.
- **175 · Inquisidores:** «serán como la araña de el principio de Elden Ring o Ishin Ashina al principio de Sekiro(no se si a ese se le puede ganar al principio)»: pensados para matarte al principio, pero se les puede ganar.
- **176 · Debajo de la ciudad:** cerca de la superficie, atajos a fortalezas y cantones; más abajo, secretos; en el fondo, miedo, casi sin metal ni luz.
- **177 · Sin árbol, cómo se aprende:** la primera hora presenta los metales de uno en uno; al acabarla lo tienes todo, para siempre.
- **178 · Acero y Hierro:** nada nuevo aparte del balanceo con el focus; pulir lo que hay.
- **179 · Ganar a un Inquisidor antes de tiempo:** el mundo se entera: se habla de ello, los guardias te temen más, el siguiente viene preparado, y da un logro.
- **180 · Cómo se le mata:** cansarlo, ponerse a su espalda y arrancarle el clavo con Hierro y Peltre a la vez, plantado, mientras se resiste. Las heridas normales solo lo frenan. Nadie te lo dice.
- **181 · Voces:** «por qué no puedes grabar actores? no hay una IA, como Suno, para hacer eso?». Sí la hay: Chatterbox (MIT, clona voces, multilingüe) y Kokoro (Apache, muy ligera) se pueden descargar desde este entorno; ElevenLabs pide plan de pago para uso comercial. Falta oír cómo suenan en español con emoción.
- **182 · Arco de detección:** «al estilo de far cry 3 me encantaría».
- **183 · Inconscientes:** «cómo en watch dogs 2. aparecen Zzz que se van quitando».
- **184 · Mando:** al final de todo, cuando las teclas ya no cambien.
- **185 · Voces con IA:** una prueba de oído la semana que viene (guardia, noble y skaa; tranquilos, asustados y furiosos) y decide oyéndola.
- **186 · Idioma:** español, con los textos en un solo sitio para poder traducirlos.
- **187 · Música:** «La hago yo» (opción: por código, cuerdas graves, campanas y tambor). Le he dicho que entiendo que la hago yo, el agente; si no lo corrige, así queda.
- **188 · Tipos de encargo:** robar y colocar, matar o perdonar, sacar a alguien, escuchar y mover voluntades.
- **189 · Cuando pierdes:** «vuelves al punto de control». Falta decidir dónde están.
- **190 · Acompañante:** te sigue agachado, se esconde si te escondes y nunca te delata; con Peltre te lo llevas a la espalda y vuelas pesado.
- **191 · Orden:** «y optimización de todo el juego?»; pidió un documento con todo lo que hay, todo lo pendiente y por qué. **192:** «ponme de lo que más impacto tiene hasta lo que menos». Está en `docs/LO_QUE_HAY_Y_LO_QUE_FALTA.md`; el orden de trabajo que propone no está confirmado.
- **193 · Focus con Hierro (sustituye al balanceo de la 70):** «con ctrl activas el focus, cuando marcas algo(supongo que la mayor cantidad de veces será con E) y sueltas E, se desactiva el focus y sales disparado hacia ese punto».
- **194 · Abanico de monedas (V):** «Quitarlo». V queda para escuchar.
- **195 · Cubrirse:** mantener C junto a algo; un toque agacha.
- **196 · Conjuntos de metales:** ya no. Sustituye a la 118.
- **197 · Focus:** «sales disparado, y cierto tiempo después de que se desactiva el focus, vuelve a ser un tirón normal(el Focus serviría solo para redirigir la trayectoria y en el caso de buscar puntos debiles como ya dijimos)».
- **198 · Puntos de control:** «me gustan los puntos de control de watch dogs o far cry 3».
- **199 · Encargos de noche:** «"apaga los faroles" me parece un encargo de mierda. pero entiendo la idea. si te ofrecerá esperar con el».
- **200 · Orden:** «todo asi, excepto que la ciudad grande y las fortalezas van primero. QUIERO RONDA DE PREGUNTAS ACERCA DE TODO TODO TODO TODO EN LA CIUDAD Y FUERA DE ELLA después de que termines todas las que ya tienes pensadas». Orden: ciudad y fortalezas; metales, bastón y dagas, trepar y arco; partir el código de los guardias, coberturas, emociones y personas; lo que saben de ti, grupos y bandos; dinero, taller y alias.

### Rondas de la ciudad (2027-01-02)

- **201 · Cómo crece:** «este mapa no importa mucho que esté vacío, ya que será un patio de juegos(como spiderman). de todos modos no estará vacío. ya se nos ocurrirán cosas. será más larga, mas alta, habrán cosas nuevas(siempre respetando lo mayor posible el canon). QUIERO QUE SEA DIVERTIDO VOLAR, PERO QUE NO SE ACABE EN DOS SEGUNDOS».
- **202 · Abierta:** «Como Breath of The Wild y Tears of the Kingdom. Puedes ir a donde sea(pero ciertas zonas son dificilisimas)».
- **203 · Qué distingue a un barrio, además de casas y vuelo:** quién manda y cómo te tratan.
- **204 · Cuánto se tarda en cruzarla:** «qué distancia son 4 minutos? no me importa tanto eso cómo que encaje con las dimensiones que quiero darles a las fortalezas y edificios importantes».
- **205 · Tamaño de una fortaleza:** «un palacio aristócrata de mil años. con arquitectura realista. cuánto tamaño le darías para que tenga varias entradas(por lo menos 8), sótanos, túneles por debajo que conectan, atajos entre habitaciones, todas las habitaciones, salón de baile, etc etc».
- **206 · Altura:** «busca en el canon, pero me gustaría que fuese predominantemente alta».
- **207 · Al volar:** grandes desniveles, avenidas con ritmo, pasos estrechos y anclas que se mueven.
- **208 · Zonas dificilísimas:** Kredik Shaw, Cantón de la Inquisición y cuartel de la Guarnición. La Fortaleza Venture, no.
- **209 · Medidas de las fortalezas:** Venture, recinto de 280 × 220 m, palacio de 160 × 110, cinco plantas, torres de unos 80 m, dos sótanos, unas 90 habitaciones y una docena de entradas. Medianas: recinto de 200 × 160, palacio de 110 × 80, cuatro plantas, un sótano, unas 55 habitaciones y ocho entradas.
- **210 · Casas:** cinco pisos casi en todas partes (canon: dos pisos, y bloques de vecinos skaa de cinco); suburbios de madera, dos o tres; centro, seis o siete.
- **211 · Para qué sirve cada habitación:** esconderte y pasar, averiguar, robar, y usarlas contra ellos.
- **212 · Atajos de dentro:** los tres: antiguos y secretos, los del servicio y los que abres tú haciendo ruido.
- **213 a 216 · Las doce fortalezas, aprobadas todas, cada una un problema distinto:**
  - **Venture, la luz** (canon: muralla con luces, contrafuertes, vidrieras con alambre que sirve de ancla): casi sin sombra y dos docenas de brumosos.
  - **Lekal, la pirámide** (canon: salón en pirámide y desagüe roto bajo la muralla): gradas alrededor de un centro; te ven los de enfrente.
  - **Hasting, la torre** (canon: la torre): casi todo hacia arriba, montacargas de cadenas en medio; cuanto más subes, menos salidas.
  - **Elariel, el cristal** (canon: salón bajo con vidrieras en el techo): andas sobre cristal, te ven desde abajo, y con Peltre una caída fuerte lo rompe.
  - **Tekiel, los cinco oídos** (canon: cinco Ojos de Estaño en círculo): el problema es el ruido.
  - **Erikeller, la armería** (inventada): forja dentro, metal por todas partes, para ti y contra ti.
  - **Buvidas, el agua** (inventada): el canal entra en los sótanos; compuertas y nivel que sube y baja.
  - **Urbain, la fiesta** (inventada): siempre con invitados; alias y emociones.
  - **Erikell, la casa sin metal** (inventada): madera, hueso y piedra; Acero y Hierro no sirven dentro.
  - **Haught, la ruina** (inventada): un ala habitada y el resto cerrado, suelos que ceden y pasadizos olvidados.
  - **Izenry, la devota** (inventada): capilla, obligadores y a veces un Inquisidor de visita.
  - **Geffenry, el jardín** (inventada): invernadero enorme con plantas rojas y amarillas.
- **217 · Comisarías aplacadoras** (canon: 34): encontrarlas con Bronce y cerrarlas despierta al barrio; cuentan para el cien por cien. «las comisarías están por todo el mapa, no solo en una parte».
- **218 · Cantones:** Finanzas, el dinero (cambiar un papel arruina a una familia); Recursos, el metal (cuándo sale cada cargamento); Ortodoxia, los papeles (se comprueban los alias, y puedes hacer verdadero el tuyo); Inquisición, el miedo (guarda lo que saben de ti; si lo quemas te olvidan).
- **219 · Kredik Shaw:** entero y siempre abierto; el peso crece hacia dentro; el centro, cerrado hasta que la historia lo abra.
- **220 · Cuartel de la Guarnición:** sacar presos, uniformes y órdenes falsas, y su paga. Sabotear, no.
- **221 a 224 · Barrios aprobados:** Nidos de Ceniza, nadie manda, el mejor sitio para esconderse; Los Recovecos, una banda; Las Grietas, otra enemiga; Industrial, las Casas, con forjas; Comercial, mercaderes y guardias privados; Puente del Sur, contrabando y el perista; Altos de la Fuente, el poder y los obligadores; Hilera de Álamos, Casas menores; Los Hoteles, los de paso, para estrenar alias; alrededor de Kredik Shaw, un anillo vacío casi sin metal; junto a la muralla, chabolas, huertos de ceniza y cementerio.
- **Correcciones del director:** «nunca hay skaa al anochecer»; «las grandes casas están repartidas por la ciudad, no en un solo barrio».
- **225 · Cómo son los barrios (corrige 221 a 224):** «dime cosas con sentido, no tan genéricas. una ciudad no se mueve por bloques, los skaa son los mismos en toda la ciudad, los nobles también. excepto en los lugares donde obviamente no, como la zona comercial o las fuentes de indigentes o las casas nobles, donde obviamente no deben haber skaa». Nada de un tema por barrio: la ciudad es una mezcla.
- **226 · De noche:** patrullas con faroles, carruajes de nobles, otros alománticos y bandas trabajando. Ningún skaa más.
- **227 · Puertas:** siempre abiertas; solo se cierran si te buscan mucho.
- **228 · El agua:** barcazas y tirar cosas (lo que flota aparece al día siguiente río abajo). Ni nadar ni bucear.
- **229 · Cómo se mezcla la gente:** por cercanía a una fortaleza: alrededor de cada gran Casa, lo mejor (criados, sastres, caballerizas); cuanto más lejos, más pobre, hasta que empieza la siguiente.
- **230 · Parar a los skaa que no trabajan:** no.
- **231 · Fuera de la muralla:** solo el campo de alrededor; más allá la bruma no deja seguir, y a Fellise se va con un corte.
- **232 · Qué hay en el campo:** la hilera de barras a Fellise (canon). Ni plantaciones, ni esclusas, ni fugitivos.
- **233 · Lo que pasa solo en la ciudad:** ejecuciones en la plaza, bailes de las Casas, redadas del Ministerio y ataques entre Casas.
- **234 · Las 300 casas con algo dentro:** «ahora mismo eso quedara como pendiente, no se hara hasta que dentro de mucho tiempo, cuando estemos puliendo cosas, se vuelva a activar». La 235 (iguales o únicas) quedó sin contestar: se pregunta entonces.
- **236 · Fellise y Fadrex:** «para después también, ahora nos concentraremos en hacer bien Luthadel.»
- **237 · Lo primero que se entrega:** «muéstrame primero una fortaleza terminada. y recuerda que luthadel completa debe respetar las dimensiones de las fortalezas y de todo. no podemos tener fortalezas de 400 metros y casas de 10 creo. todo debe estar dimensionado. termine de el tamaño que termine». El tamaño de la ciudad sale de sus edificios, no al revés; los 3,6 km dejan de ser un tope.
- **238 · Dónde van las doce fortalezas:** repartidas por igual, en un círculo ancho alrededor de Kredik Shaw.
- **239 · Bailes:** con alias e invitación, de criado o de músico, por arriba, y bailando (sacas a alguien y mientras dura la pieza habláis sin que os oigan, le quitas una llave o ves quién os mira).
- **240 · Ejecuciones:** aprovecharlas; no se pueden parar; durante esa hora el resto de la ciudad está casi sin guardias.
- **241 · Proporciones de toda la ciudad:** casa normal, 16 m de fachada, 13 de fondo y cinco pisos (unos 19 m); avenidas de 26 m, calles de 9 y callejones de 3; cantones, unos 180 m; cuartel, unos 250; Kredik Shaw, unos 500, con torres de más de 200 de alto. Salen unos 3,5 km de lado a lado. Hoy la casa media mide 10 × 10 y Kredik Shaw, 170.
- **242 · La primera fortaleza:** Elariel, el cristal. Molde de las otras once; después, Venture.
- **243 · «Terminada» quiere decir:** todo el edificio, su gente, un robo que se pueda jugar y su maqueta en la mesa. «creo que para esto primero hay que completar todos los sistemas».
- **244 · Dónde se prueba:** sola, con unos 150 m de calles en la proporción nueva alrededor; se entra desde el menú.
- **245 · Orden (corrige 200 y 237):** «TODOS LOS SISTEMAS VAN PRIMERO, TODO LO RELACIONADO CON LA CIUDAD VA DESPUÉS».
- **246 · Shan Elariel:** «estaría genial, pero no sé cómo implementar un combate vs. un mistborn».
- **247 · Qué se roba:** la reserva de atium, las cartas de Shan, el libro de cuentas, o lo que tú quieras, sin objetivo.
- **248 · La fortaleza de prueba (corrige 242):** «creo que para probar no me gusta elariel. quiero una más normal para probar las mecánicas también». El cristal de Elariel queda como idea para cuando le toque.
- **249 · Duelo contra un nacido de la bruma:** persecución y choques. Voláis por los tejados lanzándoos metal; cada poco, unos segundos de cuerpo a cuerpo con la pelea que ya hay, y uno vuelve a saltar.
- **250 · Cómo se gana:** dejarlo sin metales (gasta igual que tú; con Bronce oyes qué quema; puedes romperle el frasco), el engaño (ve tus metales; lo que no es metal no lo ve venir) y «matarlo», sin más. Ni empujar contra empujar ni el sitio como condición.
- **251 · Atium en los duelos:** «me parece una mecánica dificilisima de implementar bien. la dejamos pendiente».
- **252 · La fortaleza de prueba (corrige 242 y 248):** Venture.
- **253 · Orden de los siete bloques:** no lo ha confirmado todavía; pidió verlo detallado: «hazme un artifact con todo eso. bien detallado sobre que hara casa cosa, que falta para hacerlo, etc etc».
- **254 · Las Z:** «cinco minutos, tres Z».
- **255 · Cinc y Latón desde una cobertura:** «menú contextual estilo watch dogs».
- **256 · «Apaga los faroles»:** «Quitarlo y ya está».
- **253 · Orden cerrado (corrige 200, 237 y 245):** «Bloque 1, 2, 3, 6, 4, 5, 7 creo que este orden me gusta, ya que sin una buena luthadel no podré manejar bien los carruajes, ni tendrá sentido coger encargos, etc etc». Queda: 1 metales, bastón y trepar; 2 coberturas, emociones y personas; 3 lo que saben de ti, búsqueda y grupos; 4 Luthadel; 5 dinero, ropa, alias y encargos; 6 nacidos de la bruma e Inquisidores; 7 voces, música, campaña y mando.
- **Falta detalle:** «creo que no hemos microgestionado lo suficiente el tema de la busqueda y tampoco el de las emociones».
- **Magnitud (vale para todo):** «estás seguro de que le estás dando la magnitud necesaria a cada cosa? quiero que tengas clarisimo que será un juego, no una serie de cosas que solo pasan una vez».

### Rondas de la búsqueda (2027-01-02)

- **257 · Quién viene:** según a quién enfades.
- **258 · Cómo buscan cuando te pierden:** se reparten por zonas con alguien que dirige, siguen pistas y piensan adónde irías. Abrir escondites uno a uno, no.
- **259 · Testigos:** depende de quién sea (un noble grita, un mercader corre a avisar, un skaa puede callar); se les corta el paso, se les asusta, aplaca o paga.
- **260 · Cómo bajan las púas:** salir de la zona las desclava despacio; cambiar lo que vieron, de golpe.
- **261 · La escalera (sustituye a la 123):** «depende de a quien enfades tendrás tantas puas, y si los enfadas mucho llamarán al siguiente escalón (por ejemplo si enfadas a una banda tendras 1 pua, pero si matas a muchos de esa banda llamarán a una casa noble, la casa noble a una gran casa, guarnición e inquisidor. en el orden que quieras».
- **262 · Qué los enfada:** lo que has hecho, no el tiempo que dure.
- **263 · Cómo se avisan, y todo se puede cortar:** gritos y silbatos, campanas, mensajeros y señales de luz.
- **264 · Pistas:** cada cosa que dejas cuenta algo; los listos las juntan, los torpes no; puedes limpiarlas o fabricar falsas que apunten a otro sitio o a otra persona.
- **265 · Escalones:** 1 banda, 2 Casa menor, 3 Gran Casa, 4 Guarnición, 5 Inquisidor. Empiezas en el de quien enfadas; los de abajo no se van.
- **266 · Cuándo llaman al de encima:** cuando pierden mucho y uno consigue avisar; si lo paras, no sube.
- **267 · Qué ves tú:** la zona a tinta en el minimapa, que se mueve con sus pistas; lo que dicen; quién dirige; qué pista han encontrado.
- **268 · Lo que queda:** el barrio cambia dos o tres días (patrullas, puertas tapiadas, habladurías, controles en los puentes).
- **269 · Cómo caza cada escalón:** banda, emboscada, sin gritos, quiere tu bolsa y no avisa a la Guarnición; Casas, cacería, la menor con uno o dos brumosos y la Gran Casa con un grupo completo que se ayuda, y aflojan lejos de su casa; Guarnición, marea de gente sin alomancia que cierra calles y puentes, se pasa por arriba; Inquisidor, uno solo, ve el metal a través de las paredes: o lo sueltas o corres.
- **270 · Duración:** depende solo de ti; mientras no cortes las pistas, siguen.
- **271 · Escondites nuevos:** chimeneas y aleros, carros y carruajes en marcha, casas de la gente (según quién viva) y la bruma, de noche, quieto y lejos de un farol.
- **272 · Por los pelos:** un último gesto: se frena el tiempo un segundo y haces una sola cosa (golpe, moneda, empujón o aplacar). Si aciertas, nadie se entera.

### Rondas de las emociones (2027-01-02)

- **273 · La regla:** «si, sólo sube o baja lo que hay, pero se pueden hacer combos: aplacar la calma para que suba la ansiedad y de ahí se enciende la ansiedad y pasa a terror (una locura que se me ocurrió, no se que tan buena idea sería)».
- **274 · Cuáles:** «serían las que tu quieras, siempre dos que consigan hacer buenos combos y te lleven a buenas cosas».
- **275 · Fuerza:** un toque y ya. **276 · Quién lo nota:** solo los alománticos.
- **277 · Tapa y fondo:** cada persona lleva encima calma, lealtad, orgullo o cansancio, y debajo ansiedad, rencor, culpa o curiosidad. Un toque de Latón quita la tapa; uno de Cinc enciende el fondo.
- **278 a 281 · Los dieciséis finales, aprobados todos:**

| Tapa | Ansiedad | Rencor | Culpa | Curiosidad |
|---|---|---|---|---|
| Calma | Terror: huye gritando y contagia | Estallido: pega al que tenga al lado | Confesión: dice en voz alta lo que esconde | Se aleja: deja el puesto y va a mirar |
| Lealtad | Deserta: tira la insignia y se va | Traición: ataca a su jefe o a los suyos | Te ayuda: abre, calla o te da lo que lleva | Habla de más: llena la maqueta |
| Orgullo | Se rinde: suelta el arma y baja la moral | Duelo: reta a otro y se forma un corro | Pide perdón: suelta a un preso, devuelve algo | Presume: enseña su metal |
| Cansancio | Falsa alarma: a la tercera nadie le cree | Planta: se sienta y otros se le unen | Se duerme o se va | Se distrae: dados y charla con el de al lado |

- **282 · Un solo toque:** Latón enseña el fondo unos segundos y actúa según él sin estallar; Cinc refuerza la tapa. El combo siempre es mucho más.
- **283 · Dibujo:** dos capas de tinta; la tapa, halo grande y tranquilo por fuera; el fondo, una mancha dentro que late.
- **284 · Contagio:** el final de uno enciende a quien ya llevaba ese fondo; alguien leal lo corta.
- **285 · La moral es lo firme que está la tapa:** un solo sistema. Con compañeros y su jefe cerca pide más Latón; solo y tras ver un cuerpo, se cae sola. Sigue siendo un toque.
- **286 · Con quién más:** testigos, mercaderes y nobles, una multitud y tus propios compañeros.
- **287 · Cuando te lo hacen a ti:** te cambian lo que percibes (pasos y halos falsos; líneas y avisos apagados), nunca el control; con Cobre no te afecta.
- **288 · Quién se resiste:** Ahumador, quien tiene un Aplacador o un Encendedor al lado, e Inquisidor. «recuerda que sólo se puede usar en una cobertura o marcando especialmente a ese npc. marque al que tiene un aplacador al lado, pero el que tiene un aplacador al lado debe evitar que quites la tapa(o lo de dentro, no se me grabó bien). y el que tiene un encendedor pues lo contrario. si ambos están en el grupo, no te dejan influir en ellos con alomancia». Como dudaba, aplico la lógica de los metales: el Aplacador apaga el fondo que tú enciendes; el Encendedor aviva la tapa que tú quitas.
- **289 · Marcar sin cobertura:** «mantener la rueda de el ratón. en combate no se puede».
- **290 · Los finales:** «se descubren y se apuntan. debes tener claro que la teoría de el color aqui influirá mucho. cada emoción debe tener un color que combine con los otros y que el final también tenga sentido». Propuesta (sin aprobar): calma azul, lealtad oro, orgullo púrpura, cansancio gris; ansiedad amarillo, rencor rojo, culpa índigo, curiosidad naranja; el final, la mezcla.
- **291 · Qué crece en treinta horas:** la gente se mezcla más, las Casas se tensan, tú tienes más, y «la historia te abrirá unas puertas y cerrará otras».
- **292 · Cuántos encargos:** «todavía no iremos a eso».
- **Regla nueva, la prueba de la décima vez:** toda pieza que se repite tiene que decir qué hace distinta la décima. Las que no lo saben están marcadas en `docs/LO_QUE_HAY_Y_LO_QUE_FALTA.md`.

### Rondas de las piezas que no pasaban la décima vez (2027-01-02)

- **293 · Encontrar comisarías:** las dos maneras: atando cabos (gente apagada, V que gasta de más por el Ahumador, relevo de noche) o robando la lista en el Cantón de la Ortodoxia. Canon: dentro hay dos o tres Aplacadores, un Ahumador y un Buscador.
- **294 · Sitios:** piso de vecinos, taller en marcha, ático sin escalera, sótano, carro que se mueve y trampa.
- **295 · Dentro:** «de todos modos tengo mi cobre». Con Cobre encendido el Buscador no te oye; el límite es lo que dure.
- **296 · Después (corrige la 217):** «serán mias, tendré mis propios aplacadores y encendedores ahí. los precios serán mejores, las bandas de ladrones pueden defenderme, etc etc». Se conquistan, no se cierran.
- **297 · Qué dan:** según el barrio (la del mercado, precios; la de los muelles, cargamentos; la de una fortaleza, quién entra y sale).
- **298 · Tu gente:** la pone la banda.
- **299 · Si atacan una:** se defiende sola con tus amigos y los tuyos; si vas, inclinas la balanza; si no, puede perderse, y se recupera.
- **300 · Para qué aplacas:** «yo las aplaco para bien. aplaco el temor, la desconfianza, las emociones malas. y enciendo las buenas».
- **301 · Torres, en qué se distinguen:** «no sabría decirte, hay tanta libertad de movimiento que no se. además es un juego en tercera persona. elige tu». Elijo: con vuelo libre, subir no es el acertijo; cada torre se distingue por quién la ocupa (campanero con horario, vigía, Ojo de Estaño, banda, nadie) y por el metal que tiene arriba.
- **302 · Para qué volver a una torre:** solo viajar.
- **303 · Ejecuciones:** cambian quién sube al cadalso, qué Casas miran (sus fortalezas quedan medio vacías) y qué siente la plaza; se anuncian el día anterior.
- **304 · Redadas y ataques entre Casas:** el papel que elijas cada vez: pasar de largo, robar, ayudar a un lado, llevarte a un herido o dejar una insignia.
- **305 · Qué hace bajar por décima vez:** túneles que se abren y unen dos sitios de arriba, gente que vive allí y la parte enterrada de cada fortaleza (sin ella la maqueta no se completa). No marcó «bajar más cada vez».
- **306 · El fondo:** un Inquisidor que baja de vez en cuando por los túneles de Kredik Shaw; se oye antes de verlo.
- **307 · Fuera de la muralla:** asaltar envíos (cada escolta distinta; cuándo y por dónde se averigua en el Cantón de Recursos) y volar sin límites por la hilera de barras.
- **308 · Río:** saca cosas pesadas (caja fuerte, cuerpo, herido) y te saca a ti tumbado.
- **309 · Bailes:** los hacen distintos la Casa que invita, quién ha venido (dos que se odian en la misma sala), el secreto de esa noche y lo que tú hiciste antes.
- **310 · El taller:** su gente tiene vida propia y habla de lo que acabas de hacer, es tu mesa de trabajo, y cada pocos días pasa algo que hay que resolver. Nunca tareas de llevar comida.
- **311 · Carruajes:** conducir con metales (el carruaje es un ancla que se mueve), pasar inadvertido conduciendo como un cochero y pelear por los techos.
- **312 · Nacidos de la bruma:** unos seis en toda la ciudad, uno por Gran Casa importante, con nombre y manera propia; si alguno escapa, os volvéis a ver y se acuerda.
- **313 y 317 · Los seis nacidos de la bruma:** el que no salta (Peltre y peso: lo llevas a un sitio que no aguante), el que miente (metales colocados, apaga su Cobre para engañarte, miedo falso), el que te copia (aprende lo que repites), la que usa a la gente (Shan Elariel), el que no lleva metal (solo se encuentra con Estaño o con los ojos) y el que manda el metal del sitio (empuja más fuerte que tú). Descartados: la que nunca baja y los hermanos.
- **314 · Hasta la próxima:** cambia él (otra arma, sin metal, acompañado) y cambia la ciudad (tejados que vigila, gente que pregunta por ti, una cicatriz); tú también puedes buscarlo y atacar primero.
- **315 · Inquisidores:** «todos los inquisidores serán iguales. será como una sola figura».
- **316 · Tu Cobre no sirve con ellos:** sí, y nadie te lo avisa. Canon: oyen a través de las nubes de cobre (L3 cap. 73).
- **318 · La décima vez con el Inquisidor:** cambian el sitio y lo que llevas; tú lo lees mejor; matas a uno y días después hay otro idéntico, sin saber cuántos hay; muy al final, a veces vienen dos que se mueven a la vez.
- **319 · Cuándo aparece:** quinta púa, túneles, alrededores de Kredik Shaw, quieto y lejos en un tejado alguna noche, y pasando revista cuando muchas comisarías son tuyas. En las ejecuciones, no.
- **320 · Cómo se nota:** la ciudad se calla (se corta la música, la gente se aparta, los guardias se ponen firmes; con Estaño, un paso de metal contra la piedra). Nada en pantalla.
- **Corrige la 179:** como el Inquisidor es una sola figura, el siguiente no «viene preparado»: es idéntico. Se queda que el mundo se entera, los guardias te temen más y hay un logro.

### Emociones, otra vuelta (2027-01-02)

- Literal: «creo que el sistema de emociones tiene huecos. siento que manipular una sola emoción no tiene suficientes cosas».
- **321 · Cuatro gestos:** Cinc sube y Latón baja, y cualquiera de los dos vale para la tapa o para el fondo.
- **322 y 323 · Usos sueltos:** marcó los ocho, con duda: «crees que se diferencian lo suficiente usarlas solas que en conjunto? vale la pena?». Respuesta mía: tal como los escribí, no (ver 325).
- **324 · Hacia quién:** «No, que sea más simple»: la emoción no apunta a nadie concreto.
- **325 · La regla (sustituye a la 282, a la 322 y a la 323):** emoción suelta, la persona sigue en su puesto pero trabaja de otra manera; combo, deja de trabajar.
- **326 · Cada emoción mueve una sola cosa:** calma, cuánto tarda en alarmarse; cansancio, lo rápido que va; lealtad, si avisa a los demás; orgullo, si espera a los suyos; ansiedad, por dónde camina; rencor, a quién mira; culpa, lo que guarda; curiosidad, lo que oye.
- **327 · Cuánto dura suelta:** medio minuto; el halo se va apagando, sin reloj.
- **328 · El menú:** dice en dos palabras lo que hará una suelta; los finales de los combos, no.
- **329 · Quien no es guardia:** testigo, mercader, compañero e invitado en un baile; cada emoción mueve una sola cosa de lo que esa persona esté haciendo.
- **330 · Combo que ayuda:** apagar el fondo y encender la tapa, cuatro finales: calma, valiente toda la noche; lealtad, te hace un favor; orgullo, planta cara a quien lo pisaba; cansancio, duerme de verdad y se cura. Con un enemigo juega en tu contra.
- **Puesto por mí, sin preguntar:** un combo son dos toques en la misma persona dentro del medio minuto, en cualquier orden.

### Luthadel primero y movimiento (2027-01-02)

- **Orden (corrige la 253):** «cambiaremos hacer luthadel para el primero bloque». Queda Luthadel, 1, 2, 3, 5, 6, 7 con la numeración de la 253: 4, 1, 2, 3, 5, 6, 7.
- Preguntó si soy capaz de mejorar los gráficos «(de todo tipo)», cómo y cuántos anclajes para trepar, y pidió preguntas de movilidad «a ver si por casualidad me doy cuenta gracias a ti de lo que me molesta».
- **331 a 338 · Qué molesta del movimiento:** solo volar (ni andar, ni subir, ni el cambio). Al **encadenar** un metal con otro. Sensación: «Floto» y «Todos los vuelos son iguales». El mando y la cámara, sin marcar. De Spider-Man 2, Just Cause 3, Titanfall 2 y Gravity Rush: «no he jugado ninguno de los 4».
- **Medido, por qué todos los vuelos son iguales:** un rebote nunca da menos de 21 m/s (`BOUNCE_BASE`), así que caer a 0, a 10 o a 18 m/s te lanza igual. Ruta de 9 remates a 32 m: soltar a 3, 5 o 12 m del metal da el mismo tiempo (10,1, 9,8 y 10,4 s) y casi el mismo techo (21, 21 y 24 m, con salida a 14).
- **339 · Lo que de verdad molesta:** «no me refiero a eso, sino que jalar un anclaje lejano se siente MAL --------------- algo así». No es el empujón: es tirar (E) de un metal lejano, una raya recta. Las demás de la ronda, sin contestar.
- **Medido, tirar de lejos:** a 50 m, 2,3 a 2,6 s a 20 m/s constantes (alcanzados en 0,1 s) y nunca a más de 3 m de la línea recta.
- **340 · Qué molesta del tirón lejano:** la línea recta, la velocidad fija y la espera. La llegada, no.
- **341 · Cómo debería ser:** cada vez más fuerte: sales despacio, con caída, y cuanto más cerca más te arrastra, con un acelón al final.
- **342 · Cómo se hace:** una sola versión, esa, y se corrige. Antes que Luthadel.
- **Aplazado:** sobre programar el tirón nuevo, «NO LO HAGAS AHORA». Queda decidido cómo será, sin hacer. No se empieza hasta que lo pida.
- **Agarres para trepar (propuesta, sin aprobar):** salen del plano de cada casa al tocar la pared, no se colocan uno a uno; nunca más de 1,5 m entre uno y el siguiente; de 100 a 160 por casa nueva.
- **343 · Gráficos de Luthadel:** las cuatro: fachadas planas (ventanas hundidas, marcos, cornisas, balcones y tuberías que sobresalen y sirven de agarre), bordes dentados (suavizarlos y medir el coste en su portátil), sombras sin vida (que la luz rebote y tiña lo de al lado) y lejanía igual de nítida que lo cercano (ceniza y bruma a distancia).
- **344 · Dónde hay agarres:** todas las casas se trepan, unas mejor que otras: la skaa casi recta, la noble de lado buscando la cornisa, las fortalezas las más difíciles, siempre con un camino. Queda aprobado el metro y medio como máximo entre un agarre y el siguiente.
- **345 · Cuánto tarda trepar:** unos quince segundos en cinco pisos (19 m). Se nota el esfuerzo y te pueden ver colgado.
- **346 · Cómo se reconoce un agarre:** por cómo es la pared: lo que sobresale se agarra, sin excepciones y sin marcas.
