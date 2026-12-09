# Un esquema de controles para todo el juego

Los cuatro informes de metal cambiaron casi todas las teclas, cada uno por su lado. Este documento las junta en un solo esquema de teclado y ratón, lo pasa a mando y añade lo que falta para que cualquiera pueda jugar: reasignar teclas y elegir entre mantener y alternar.

Hoy el juego tiene estos problemas de control:
- **Las teclas no cumplen las decisiones.** Ctrl aviva los metales que no son Acero ni Hierro, la rueda no enciende nada y V y R encienden metales.
- **No hay mando.**
- **No se puede reasignar ninguna tecla.** Solo se puede invertir el eje Y.

La propuesta, en cinco puntos:
- **Pocas teclas con un solo dueño claro.** Q y E son el metal, el clic derecho apunta, F es el cuerpo, Ctrl es el Foco o la escucha, y Tab es la rueda.
- **Toda tecla con dos significados los separa por un contexto excluyente que se ve en pantalla.** Por ejemplo, apuntando o sin apuntar; en el aire o en el suelo.
- **El contraataque va en el clic derecho pulsado** cuando aparece el icono sobre el enemigo. Mantenerlo apunta. Es el patrón de Arkham.
- **Mando:** RT empuja y LT atrae, LB apunta y RB es la moneda cuando apuntas.
- **Opciones del estilo de TLOU2:** reasignación completa, mantener o alternar por verbo y una alternativa a la doble pulsación.

Coste estimado en la HD 620: ninguno en el renderizado. Lo que cuesta es trabajo: la pantalla de reasignación y los iconos de teclas, unas 100–200 líneas más la interfaz. Nada de esto se ha jugado.

> **Precedencia.** Manda `docs/INVESTIGACION/00_DECISIONES.md`; después `01_ACERO.md` a `04_PELTRE.md`; después, la biblia. Este documento no cambia ninguna decisión de metal: las coloca en el teclado.
>
> El mapa de hoy está en `research_notes/Controles frente a juegos de éxito/juego_actual_controles.md`, leído del código en el commit fe223fa. Las fuentes están en la misma carpeta: `controles_referentes.md`, `controles_mando_accesibilidad.md` y `controles_verificacion.md`.

## Hoy: el teclado va por detrás de las decisiones

| Tema | Hoy (leído del código) | Brecha | Propuesta | Prioridad | Coste |
|---|---|---|---|---|---|
| Ctrl | Foco con Acero/Hierro; **aviva** cualquier otro metal | Contra «nada de avivar» | Foco de travesía en el aire; escuchar en el suelo con Estaño; nunca aviva | A | 0 |
| Rueda (Tab) | Solo elige el metal de foco; tiempo ×0,40 | La rueda debe encender y apagar | Enciende y apaga cada metal; varios a la vez | A | 0 |
| V y R | V: Vista o encender; R: Peltre | Sobran: todo se enciende en la rueda | Quedan libres | A | 0 |
| Clics | Izq. = empujar y elegir Acero; der. = atraer y elegir Hierro | E-3 | Der. mantener = apuntar; der. pulsar con icono = contraatacar; izq. apuntando = moneda | A | 0 |
| F | Escuchar | Escuchar pasa a Ctrl | Tecla del cuerpo (derribar, coger, soltar) | A | 0 |
| G | Frasco único | Bolsa con 3 ranuras | 1–3 beben la ranura; G = ranura 1 (Peltre) | B | 0 |
| Espacio | Saltar; ×2 moneda; mantener en el aire = Empujar abajo | La doble pulsación es lo que XAG pide evitar | Se mantiene, con una tecla alternativa | B | 0 |
| Mando | No existe | «Cada propuesta debe poder pasarse a mando» | Mapa completo (abajo) | B | Trabajo |
| Reasignar | No existe; solo invertir Y | XAG 107 y GAG nivel básico | Reasignar todo, teclado y mando | A | Trabajo |
| Mantener/alternar | Fijo por acción | TLOU2, GAG | Opción por verbo | A | Trabajo |

## Seis frentes de los controles

Cada frente sigue el mismo orden: **Hoy · Referentes · Brecha · Propuesta · Prioridad**.
- **Prioridad:** A = antes de cualquier contenido nuevo; B = siguiente pase; C = después.
- **Marcas de fuente:** [V] verificado con cita literal; [S] solo un resumen de buscador; [sin verificar] web con 403 o sin fuente.

### 1. Una tecla, un dueño; si tiene dos, un contexto que se ve

**Hoy.** Siete teclas cambian de significado según el metal elegido (V, Ctrl) o hacen dos cosas a la vez (los clics eligen metal además de actuar).

**Referentes.**
- **Assassin's Creed** es el ejemplo de lo que falla. Kotaku (2015): «Tell him to climb a wall, and he'll leap to a nearby lamppost» [V]. La tecla elige sola entre varios objetivos cercanos.
- **Arkham Asylum** pone tres verbos en el clic derecho: contraataque, derribo silencioso y preparar un gadget. Funciona porque los contextos se excluyen (te atacan; estás detrás sin ser visto; ninguno de los dos) y el contraataque tiene un icono sobre el enemigo (manual PC) [V].
- **Dishonored 2** separa pulsar de mantener en la misma tecla: «Block/Choke (hold) – LEFT CTRL» [V].
- **Hitman** pone en teclas distintas los verbos que coinciden junto a un cuerpo [V].

**Brecha.** Hoy los contextos que cambian una tecla no se ven: el metal elegido está en la rueda, no en la mano.

**Propuesta: regla para todo el esquema.**
- Una tecla puede tener **como mucho dos significados**.
- Esos dos significados se separan por un contexto **excluyente y visible**:
  - apuntando o sin apuntar (zoom);
  - en el aire o en el suelo;
  - icono de contraataque sobre un enemigo, o ninguno;
  - pulsar o mantener.
- Nunca se separan por el metal elegido.
- Ninguna tecla elige el objetivo por proximidad si hay varios candidatos. Para eso está el marcador de Acero y Hierro (S-AC-02).

**Prioridad.** A.

### 2. El esquema de teclado y ratón

**Propuesta.** Junta las decisiones de los cuatro metales. **Negrita** = cambia respecto a hoy.

| Tecla | Sin apuntar | Apuntando (clic der. mantenido) | Origen |
|---|---|---|---|
| W A S D | Moverse | Moverse (lento) | — |
| Ratón | Cámara | Apuntar (sensibilidad ×0,46) | S-CAM-01 |
| Espacio | Saltar; mantener en el aire = Empujar abajo; ×2 = moneda (salto, freno, aterrizaje) | Saltar | S-AC-04, S-PE-03 |
| Shift | Correr | — | E-2 |
| C | Agacharse | Agacharse | — |
| Q | Empujar (travesía) | **Empujar la pieza apuntada** | E-3 |
| E | Atraer (travesía) | **Atraer la pieza apuntada; desarmar** | E-3, S-HI-05 |
| Clic izq. | **Golpe** si un enemigo que te ha visto está a ≤ 2,5 m; si no, nada | **Moneda** | E-3, S-PE-04 |
| Clic der. | **Pulsar con icono = contraataque**; mantener = apuntar | — | E-3, S-PE-04 |
| Ctrl (mantener) | **En el aire: Foco de travesía. En el suelo con Estaño: escuchar.** Nunca aviva | — | S-AC-02, S-ES-02 |
| F | **Derribar** (guardia vivo desprevenido); **coger o soltar** (cuerpo) | **Lanzar el cuerpo cargado** | S-PE-05 |
| Tab (mantener) | **Rueda: enciende y apaga cada metal**; tiempo ×0,40; soltar confirma | — | Rueda |
| 1 / 2 / 3 | **Beber la ranura de frasco 1 / 2 / 3** | — | S-PE-06 |
| G | **Beber la ranura 1 (Peltre)**: alias de 1 | — | S-PE-06 |
| X | Soltar el objetivo | **Cancelar el lanzamiento** | S-AC-09 |
| Botón central | Fijar objetivo | Fijar pieza | — |
| Rueda del ratón | Ciclar objetivo | Ciclar pieza | S-AC-09 |
| Laterales del ratón | Alias de Q y E | Alias de Q y E | Arkham |
| Esc | Opciones; cancela la rueda | — | — |

**Quedan libres:** V, R, Z y 4–0.
- **Z** es la tecla alternativa a la doble pulsación de Espacio (frente 5).
- **V** se propone para el preajuste «moneda en F». En ese preajuste, la moneda pasa a V mantenida, porque F es ya el cuerpo. Es decir: «moneda en F» se convierte en «moneda en una tecla propia», V por defecto.

**Por qué el contraataque va en el clic derecho y no en F.**
- **Una tecla nueva para pelear.** En Black Flag 2013 el contraataque comparte la tecla de interactuar («E: Interact / Counter» [V]). En nuestro esquema esa tecla sería F, la del cuerpo: junto a un guardia que te ataca puede haber un cuerpo que coger. Por eso F no puede llevarlo.
- **Las dos opciones de Arkham.** El patrón de Arkham es una tecla para dos verbos: Arkham Knight, «Aim gadget (hold) / Counterattack (press)» [S], y el manual PC de Arkham Asylum para el clic derecho [V].
- **No interfiere con apuntar.** Al pulsar, el contraataque gana solo si hay icono. Sin icono, la pulsación empieza a apuntar como siempre.

**Prioridad.** A.

### 3. Mando

**Hoy.** No existe.

**Referentes.**
- Lo habitual: gatillo izquierdo apunta y derecho dispara (TLOU2, Horizon [sin verificar]).
- **Godot.** `get_action_strength` da 0/1 con tecla y 0–1 con gatillo, así que empujar y atraer valen para los dos con el mismo código [V]. Los mandos van por SDL 3 desde Godot 4.5 [V].
- **Steam Input.** Si no se integra, Steam presenta cualquier mando como uno de Xbox y deja reasignar desde Steam [V]. Es una red de seguridad, no un sustituto.

**Brecha.** Q y E deben ser analógicos y mantenerse los dos a la vez; en mando eso pide los dos gatillos. Mantener los dos gatillos no es una combinación de botones: es el gesto natural del Acero y el Hierro juntos.

**Propuesta.**

| Mando | Sin apuntar | Apuntando (LB mantenido) |
|---|---|---|
| Stick izq. / der. | Moverse / cámara | Moverse / apuntar |
| RT / LT (analógicos) | Empujar / atraer | Empujar / atraer la pieza |
| LB | Mantener = apuntar; pulsar con icono = contraataque | — |
| RB (mantener) | En el aire: Foco de travesía; en el suelo con Estaño: escuchar | **Moneda** |
| A | Saltar; ×2 moneda; mantener en el aire = Empujar abajo | Saltar |
| B | Agacharse | Cancelar el lanzamiento |
| X | Cuerpo (derribar, coger, soltar) | Lanzar el cuerpo |
| Y | Golpe (si un enemigo te ha visto a ≤ 2,5 m) | — |
| L3 / R3 | Correr / fijar objetivo | — / fijar pieza |
| Cruceta arriba (mantener) | Rueda de metales: se elige con el stick der.; tiempo ×0,40 | — |
| Cruceta izq. / der. / abajo | Ciclar ranura de frasco / beber | — |
| Menú / Vista | Opciones / mapa | — |

- **Contraataque.** Va en LB, el mismo botón que apunta: es la regla del teclado (pulsar con icono = contraataque, mantener = apuntar). Y es golpear, como el clic izquierdo sin apuntar.
- **Ciclar objetivo.** En mando, con el objetivo fijado, un toque del stick derecho cambia al siguiente objetivo en esa dirección [sin verificar como referente].

**Prioridad.** B: después de reasignar. Es más barato que cualquier verbo nuevo.

### 4. Reasignar todas las teclas

**Hoy.** No se puede.

**Referentes.**
- **XAG 107** pide «remap all of the controls within the game itself», también Esc, y que los avisos en pantalla muestren la tecla nueva [V].
- **Game Accessibility Guidelines** pone la reasignación en el nivel básico [V].
- **TLOU2** tiene más de 60 opciones y reasignación total [V].

**Propuesta.**
- **Pantalla de controles con dos columnas:** teclado y ratón, y mando. Cada acción admite una tecla principal y una alternativa.
- **Guardado.** Se guarda en `user://controles.cfg` con `ConfigFile`, en tipos simples: código físico de tecla, botón, eje y signo.
  - No se usa `store_var` ni `get_var(true)`: la documentación de Godot avisa de que puede ejecutar código [V].
  - Al reasignar se borran solo los eventos del mismo tipo de dispositivo (`InputMap.action_erase_events` y después `action_add_event`) [V].
  - «Restaurar por defecto» vuelve a `MistbornInputSetup.ensure_defaults()`.
- **Conflictos.** Si una tecla ya está en uso, se avisa y se ofrece intercambiarlas. Se permiten las parejas que el esquema ya comparte por contexto, como clic derecho apuntar/contraatacar.
- **Avisos en pantalla.** Leen el `InputMap` en vivo y muestran el icono del último dispositivo usado: teclado o mando, según el tipo del último `InputEvent`. Nunca se guarda el icono en caché (pauta de Steam Input) [V].
- **Zona muerta.** Por acción en mando, con `action_set_deadzone`. Godot usa 0,5 en las acciones del editor y 0,2 en las creadas por código con `add_action`, como las nuestras [V]. Propuesta: 0,2 en los sticks y 0,1 en los gatillos.

**Prioridad.** A. Es el punto de partida de todo lo demás. Coste estimado: 100–200 líneas más la pantalla de controles.

### 5. Mantener o alternar, y alternativas a la doble pulsación

**Referentes.**
- **XAG 107** pide evitar mantener mucho rato, pulsar dos botones a la vez y las pulsaciones rápidas [V].
- **Game Accessibility Guidelines** pide ofrecer alternar en lugar de mantener (nivel intermedio) y avisa de que «toggle is marginally slower» [V].
- **TLOU2** da la opción «mantener o alternar» por verbo (apuntar, escuchar, correr; en escuchar y correr, alternar es «Briefly hold») y convierte «every rapid press into a hold» [V].

**Propuesta.**
- **«Mantener o alternar» por verbo:**

  | Verbo | Por defecto |
  |---|---|
  | Correr | Mantener |
  | Agacharse | Alternar |
  | Apuntar (Foco de combate) | Mantener |
  | Foco de travesía | Mantener |
  | Escuchar | Mantener |
  | Rueda | Mantener |

  Con «alternar» en Foco y rueda, el tiempo lento dura hasta la segunda pulsación.
- **Apuntar + moneda** son dos teclas a la vez. Con «alternar» deja de serlo: se pulsa para apuntar y luego se lanza.
- **Doble pulsación de Espacio (moneda).** Se mantiene por defecto, porque es la decisión del 2026-12-08. Además:
  - **Z = moneda** en una sola pulsación, en el mismo momento (salto, freno, aterrizaje).
  - Ventana de doble pulsación ajustable de 0,3 a 0,8 s (hoy 0,42 s).
- **Ventana de contraataque.** Multiplicador de ×1,0 a ×2,0 en Opciones. Es la licencia de accesibilidad que da TLOU2 a los momentos rápidos.
- **Sensibilidad.** Ratón y sticks de ×0,25 a ×4, por separado en la cámara normal y apuntando. XAG pide «a range of at least ± 50% of the default» por cada entrada analógica (docs.xbox.com) [V]. Se invierte Y por separado en ratón y en mando.

**Prioridad.** A (mantener o alternar, sensibilidad) y B (Z, ventanas).

### 6. Lo que se quita del código

**Propuesta.**
- **Se quita:**
  - el avivado con Ctrl (`allomancy_router.gd`, `_physics_process`: «Flare»);
  - V como encender o apagar (`_toggle_selected`);
  - R (`burn_pewter`);
  - F como escuchar (`listen`);
  - G como frasco único;
  - `power_keys_select_steel_iron`: los clics ya no eligen metal.
- **La rueda** pasa a encender y apagar (`select_metal` → encender o apagar ese metal). La Vista de Acero y Hierro sale al encenderlos (decisión de la rueda).
- **Las teclas de depuración** (F1–F10) siguen fuera del esquema del jugador y no aparecen en la pantalla de controles.

**Prioridad.** A. Coste cero: se borra código.

## Tres decisiones delegadas: Z para la moneda, V para el preajuste, nada en 4–0

**Z, moneda en una pulsación (decisión).** La doble pulsación es justo lo que XAG pide evitar. Pero el director decidió Espacio×2, así que no se quita: se añade Z como alternativa. Z está libre desde el 2026-12-08 y queda cerca del pulgar izquierdo.

**V para el preajuste «moneda en tecla propia» (decisión).** «Moneda en F» se aprobó antes de que F pasara a ser la tecla del cuerpo. V queda libre y al lado.

**4–0 sin asignar (decisión).** Dishonored usa los números para lanzar poderes más rápido que con la rueda [V, Kotaku 2012]. Aquí los metales se encienden y se dejan encendidos, no se lanzan: la rueda basta. Las teclas quedan libres para que el jugador las asigne.

## Decisiones para el director

1. **Contraataque.** ¿En el clic derecho pulsado cuando hay icono (Arkham), o en otra tecla propia (por ejemplo, R)?
2. **Golpe cuerpo a cuerpo.** ¿Clic izquierdo sin apuntar cerca de un enemigo que te ha visto, o una tecla aparte?
3. **Frascos.** ¿1, 2 y 3 beben cada ranura (y G sigue como alias de Peltre)?
4. **Mando.** ¿Apruebas el mapa (RT/LT metal, LB apuntar y contraatacar, RB Foco/escuchar y moneda)?
5. **Métricas.** ¿Cuáles de las tres candidatas (abajo) se aceptan?

## Cambios a la biblia, código a código

### 08_LECTURA_HUD_TUTORIAL.md

**NUEVO** S-UI-07 (esquema de controles), S-UI-08 (reasignación, mantener o alternar y accesibilidad) y S-UI-09 (mando). Texto aplicado en la biblia.

### 03_REFERENCIAS.md

**NUEVO** R42 (XAG 107 y Game Accessibility Guidelines), R43 (TLOU2: opciones de controles) y R44 (manual PC de Arkham Asylum: una tecla por contexto).

### 09_CHECKLIST.md

**NUEVO** Q-A10 (ninguna tecla tiene más de dos significados, ni cambia según el metal elegido) y Q-A11 (todas las acciones del jugador se pueden reasignar, en teclado y mando).

## Tres métricas candidatas además de la fija

**La fija: menos de 1 objetivo no deseado por minuto.** Para los controles cuentan como no deseados:
- un contraataque o golpe que sale cuando se quería apuntar;
- un derribo cuando se quería coger un cuerpo;
- un Foco cuando se quería escuchar.

Se mide con el registro por pulsación.

**Candidata 1 — Sin acordes obligatorios.** Con todas las opciones en «alternar», ninguna acción exige pulsar dos teclas a la vez. Es el requisito de XAG 107. Se comprueba en una tabla, acción por acción.

**Candidata 2 — Reasignación al 100 %.** Todas las acciones del jugador se pueden reasignar en teclado y en mando, y los avisos en pantalla muestran la tecla nueva. Se comprueba con un test automático que recorre el `InputMap`.

**Candidata 3 — Primer uso correcto ≥ 80 %.** En el tutorial, el primer intento de cada verbo hace lo que pedía la instrucción. Mide si el esquema es legible. Se mide en partidas grabadas.

## Lo que sigue sin verificar y sin probar

**Nada de esto lo ha jugado una persona.** El mapa de mando no se ha probado con un mando.

**Sin verificar:**
- los mapas de mando concretos de AC IV, Arkham Knight, Horizon, Dishonored 2, Spider-Man y Tsushima;
- la tecla de cargar cuerpo en Dishonored y MGSV;
- si la rueda de AC IV ralentiza el tiempo;
- la fila de Arkham Knight «Aim gadget (hold) / Counterattack (press)»: la etiqueta existe en Gamepressure, pero la tecla es una imagen. El contraataque en el clic derecho se apoya en el manual de Arkham Asylum, que sí está verificado.

**Webs que rechazaron el acceso automático** (no se intentaron esquivar): Prima, StrategyWiki, PCGamingWiki, GameStar, GameSpot, Konami y el soporte de Insomniac.

## Conclusión

Cada metal decidió sus teclas pensando en sí mismo; aquí se juntan. Las dos reglas que lo sostienen:
- **Una tecla, como mucho dos significados, separados por algo que se ve.** Nunca por el metal elegido en la rueda.
- **Todo se puede reasignar y todo lo que se mantiene se puede alternar.**

Con eso, el contraataque cabe en el clic derecho como en Arkham, el cuerpo tiene su tecla como en Hitman y el mando sale casi solo: los gatillos son el Acero y el Hierro.
