> **Vigencia (2026-12-08):** describe la build Pass 20. Donde choque con Pass 25 (`docs/PASS_25_CONTROLES_NPC_TEJADOS.md` y `docs/PASS_25_FEEDBACK_BETA.md`), manda Pass 25. Índice: `CURRENT_DOCUMENTATION_INDEX.md`.

# Pass 20 — Rueda de metales, Peltre completo, frascos, Estaño, escucha y Noche de bruma

Build: `MISTBORN_004_PASS_020_WHEEL_PEWTER_TIN_MIST_LISTEN` · versión `0.1.0-pass20` · Godot 4.7.2 · renderer Compatibility.
Escena principal: `scenes/luthadel.tscn`. Todo lo descrito se ejecutó en Godot 4.7.2 (ver §9).

---

## 1. Auditoría de continuidad (antes de tocar código)

**Ejecutado al empezar, sobre Pass 19:** Player Core 51/51, Traversal Feel 22/22, Pass 16–17 12/12, Pass 18 14/14, Pass 19 19/19. Línea base de rendimiento guardada (CPU 3,8–6,4 ms/frame en la ciudad; 71–109 draw calls en 7 vistas).

**Estado real de Pass 19 (código y pruebas, no documentos):**

| Sistema | Estado real en Pass 19 |
|---|---|
| Acero / Hierro / Coin Jump / Visión / Foco | Implementados y probados (pruebas de Pass 13–17). |
| Reservas de metal | Implementado para Peltre y Estaño; Hierro y Acero infinitos. Sin Zinc/Latón/Cobre/Bronce. |
| Peltre | Parcial: solo multiplicadores (velocidad, salto, aceleración), caídas, cornisas y un agotamiento fijo. Avivar con Shift. |
| Vida | Daño por caída, regeneración rápida pasiva, reaparición en el último suelo tranquilo. |
| Frascos | Recogida automática de +40 a cada metal; sin cargas ni uso voluntario. |
| Estaño | Solo una entrada en las reservas: sin ningún efecto. |
| Rueda, escucha, noche de bruma | No existían. |

**Discrepancias documentales encontradas:**
1. `PROJECT_STATE.md`, `CURRENT_DOCUMENTATION_INDEX.md` y `MISTBORN_HANDOFF_PROMPT.md` seguían describiendo Pass 13–14 (Forward+, `traversal_test.tscn` como escena principal, controles antiguos). **Corregido:** reescritos para Pass 20.
2. `docs/CURRENT_ALLOMANCY_SPEC.md` es de Pass 13. **Corregido:** cabecera que indica qué sigue vigente (Acero/Hierro/targeting) y qué cambió (controles, Foco contextual).
3. **La auditoría P-04 analiza otro árbol de código** (snapshots PR137/PR138: `metal_selection_controller.gd`, `world_time_scale_coordinator.gd`, G/H para el Peltre…). Esos archivos no existen en Mistborn 004. Reutilizo sus **contratos** (MW-01..24, leases de tiempo, separación Tin/Sight/Bronze/Copper, estados del Peltre), no su código.
4. P-04 mantenía `DEC-025 — bloqueo de investigación`. Queda superado por la autorización explícita del usuario en la orden de Pass 20.
5. **El usuario cambia recomendaciones de P-07.** P-07 recomendaba no tocar salto ni caídas, no curar con Peltre y tomar Estus solo como analogía. La orden de Pass 20 pide el Peltre canónico completo y frascos al estilo Estus. Se implementa la decisión del usuario, y aquí queda registrado el cambio respecto a P-07.
6. `DEC-020` pide eliminar la ceniza persistente. La ceniza sigue en el Atardecer (ambiente heredado) y no existe en la Noche de bruma. **Pendiente** de que el usuario decida si también se quita del Atardecer.
7. P-09 menciona "Coin Aim" al abrir la rueda. Mistborn 004 no tiene Coin Aim, así que ese caso no aplica.

---

## 2. Matriz de controles definitiva

| Tecla | Acción | Notas |
|---|---|---|
| WASD · Espacio · Shift · Z | mover · saltar / Coin Jump (doble) · correr · agacharse | sin cambios |
| **Q / E** | Acero / Hierro, siempre | Usarlos hace que Acero/Hierro pase a ser el metal elegido (opción `power_keys_select_steel_iron`), así Ctrl vuelve a ser Foco en pleno vuelo |
| **Tab (mantener)** | rueda de metales | soltar confirma · Esc cancela · centro = sin cambio · el mundo y el jugador van a ×0,40 |
| **V** | Acero/Hierro elegido → **Visión** (como antes) · otro metal → **quemar / apagar** ese metal | El Estaño se alterna (DEC-008) |
| **Ctrl (mantener)** | Acero/Hierro elegido → **Foco** (como antes) · otro metal → **avivarlo** | Solo se aviva el metal elegido; el resto sigue igual |
| R | Peltre directo (quemar/apagar) | Se mantiene: atajo como Q/E |
| **G** | beber frasco · junto a un refugio: **descansar** | |
| **F (mantener)** | escuchar | movimiento al 45 %, sin correr |
| **F10** | Atardecer de ceniza ↔ Noche de bruma | también en Opciones |
| Esc | opciones (o cancelar la rueda si está abierta) | |
| F1 / F3 / F7 / F9 | controles / rendimiento / calidad / benchmark | |

No se eliminó nada: el Foco y la Visión siguen en Ctrl y V con Acero/Hierro elegidos. Shift ya no aviva el Peltre por defecto (Opciones → "Correr aviva el Peltre" lo recupera).

---

## 3. Una sola autoridad temporal

`scripts/world_time_controller.gd` usa ahora **leases con nombre**: `request_lease(id, mundo, jugador)` / `release_lease(id)`. Para cada canal manda la escala más lenta. El Foco (`&"focus"`) y la rueda (`&"metal_wheel"`) son leases. `Engine.time_scale` sigue siempre en 1,0, así que la interfaz, la cámara y el ratón van a tiempo real. El jugador lee su escala del controlador (antes se la calculaba él mismo). Las reservas se gastan con el tiempo de simulación: con la rueda abierta, el Peltre gasta 0,4 por segundo real en vez de 1 (prueba MW22). Con el juego en pausa no se gasta nada. Un reloj de mundo hace que la bruma se ralentice con el Foco.

## 4. Rueda de metales (Tab)

- `scripts/metals/allomancy_router.gd`: selección, rueda, V/Ctrl contextuales y cancelaciones; `scripts/metals/metal_wheel_ui.gd`: el dibujo de la rueda.
- 8 sectores; cada pareja canónica ocupa un cuadrante con su tono. Cada sector muestra la reserva, un punto si arde (dorado si se aviva) y "pendiente" si su poder aún no existe.
- Cerrar la rueda pasa siempre por la misma rutina, que se puede llamar varias veces sin efecto: soltar Tab (confirma), Esc, pérdida de foco de ventana, muerte, F5, salida del árbol. Libera la lease una sola vez y restaura el modo de ratón exacto que había antes.
- Al perder el foco de la ventana se sueltan todas las teclas que estuvieran mantenidas y se cancelan los avivados.
- Con la rueda abierta, las teclas de poder pulsadas *después* de abrir se ignoran (MW-17). Las que ya se mantenían siguen funcionando.
- Elegir Acero/Hierro en la rueda **enciende** la Visión sin apagarla nunca (DEC-013). Cambiar de metal no apaga ninguna quema.
- Zinc, Latón, Cobre y Bronce se pueden elegir y tienen reserva, pero **no tienen poder todavía**. V lo dice ("todavía no está implementado") y no gasta nada.

## 5. Peltre completo

| | Canon (Coppermind) | Diseño de juego | Implementación |
|---|---|---|---|
| Fuerza | fuerza sobrehumana | romper y mover lo que un cuerpo normal no puede | fuerza ×2,2 (×3,4 avivado). **Cajas y barriles** rompibles si velocidad × fuerza ≥ 20. **Vagoneta de 500 kg** sobre raíles: avanza a 0,25 × fuerza² m/s |
| Velocidad, salto, aceleración | sí | Pass 19 | sin cambios (1,26 → 2,61 → 3,76 m) |
| Reflejos, equilibrio | reflejos rápidos, movimientos fluidos | ventanas de entrada más amplias, mejor pie, sin tropiezos | coyote y buffer ×1,4; suelo caminable de 50° a 62°; sin Peltre, un aterrizaje a ≥ 9 m/s hace tropezar 0,35 s |
| Resistencia al daño | sobrevivir a heridas mortales | menos daño | daño ×0,70 (×0,50 avivado) |
| Curación | el cuerpo quema Peltre para curarse | curar **gasta** Peltre | 12 PV/s (22 avivado), 0,35 de Peltre por PV, 1 s tras el golpe. Sin Peltre: solo 1,5 PV/s pasados 6 s |
| Funciones vitales | un Bruto inconsciente sobrevive si se le da Peltre | **al límite** | un golpe mortal con el Peltre ardiendo te deja en 1 PV; el cuerpo gasta +3/s para mantenerte; si el Peltre se acaba o se apaga antes de volver a 25 PV, mueres |
| Arrastre | correr muchísimo y pagar días después | la consecuencia depende del esfuerzo | tensión: avivar +1/s, correr ardiendo +0,3/s, romper +1,5. Al dejar de quemar con ≥ 4: dura tensión × 1,6 s (máx. 45 s) y su gravedad va del 80 % al 45 % de velocidad. Se recupera el doble de rápido quieto |
| Quedarse sin metal | puede matar tras una herida o un arrastre | peligro real, con causa | quedarse seco con tensión ≥ 25 → 35 de daño |

Estados: `OFF`, `BURNING`, `FLARING`, `DRAG`, `EXHAUSTED` (`get_state()`). No se ha implementado lo que depende del combate (más daño cuerpo a cuerpo, resistencia a interrupciones): no hay combate todavía.

## 6. Frascos (cadencia Estus) y refugios

- **Canon:** los frascos de metal en alcohol **reponen metal**, no salud; los de Kelsier llevan los ocho metales.
- **Integración elegida:** frasco → metal → (Peltre) → salud. Un frasco nunca cura directamente; la curación llega quemando Peltre. Así no se confunden la regeneración del Peltre y el uso del frasco, y hay economía real: sin Peltre no hay curación rápida.
- **G:** 1 carga por trago. Animación comprometida de 1,1 s: el efecto llega a los 0,6 s, te mueves al 35 % y no puedes saltar ni correr. Acero/Hierro siguen disponibles para no romper un vuelo.
- Cada trago da +45 a cada metal que se agota (limitado a la capacidad). El HUD muestra solo lo que se añadió de verdad.
- El trago se rechaza sin gastar carga si las reservas están llenas o no quedan cargas.
- **3 cargas** (máximo 6). Los **frascos sueltos** de la ciudad dan +1 carga (no se recogen si estás lleno). Hay **3 frascos dorados** de mejora en sitios altos: azotea de la Fortaleza Venture, muralla oeste y torre del reloj.
- **6 refugios** (braseros): Plaza (por defecto), Fortaleza Venture, Cantón skaa, Muelle del canal, Avenida de las Fundiciones y Puerta de la muralla. Descansar (G) devuelve la salud, las cargas y los metales, quita el arrastre, repone los frascos sueltos y las cajas rotas, y fija el punto de reaparición.
- **Muerte:** reapareces en el último refugio donde descansaste, con todo repuesto.

## 7. Estaño (sentido visual) — separado de Visión, escucha y Bronce

| | Quemando (V) | Avivando (Ctrl) |
|---|---|---|
| Bruma | densidad ×0,28 | ×0,07 |
| Visión nocturna | luna ×1,6, luz ambiental y farolas más fuertes | más fuerte todavía |
| Distancia de dibujado en la bruma | 420 m / 170 m / 95 m (sin Estaño: 170 / 95 / 60) | 900 / 230 / 130 |
| Brillo del metal usable y de los frascos | ×2 | ×2,9 |
| Siluetas `#008CFF` | hasta 45 m | hasta 75 m |
| Oído | ×1,6 | ×2,4 |
| Dolor | — | sin parpadeo rojo, la curación con Peltre empieza al instante, el arrastre del Peltre se suspende |
| Deslumbramiento | — | mirar una lámpara a < 16 m: velo blanco y pico de luz |
| Consumo | 0,4/s (250 s) | 2,4/s (~42 s) |

**Siluetas (DEC-008, P-06):** se usa `material_overlay` sobre las mallas reales del cuerpo, así que siempre tienen la pose actual y no hay cápsulas sustitutas. El shader compara su profundidad con la de la escena píxel a píxel y solo pinta las partes **tapadas** por algo opaco: donde el cuerpo se ve, no se duplica. La lógica de profundidad está preparada para Compatibility y para Forward+.

**Color medido** en la Noche de bruma: exactamente (0, 140, 255). Medirlo descubrió que en Compatibility cualquier cambio de exposición desviaba ese color. Por eso la visión nocturna sube la luna y la luz ambiental, y no la exposición (`tests/tin_color_probe.tscn`). En el Atardecer, el tonemapper AgX lo desvía; ver §10.

Los cuerpos detectables por ahora son las **entidades de prueba**: cuerpos articulados con animación procedural de andar, correr, agacharse, rebuscar y mirar. Un personaje con esqueleto futuro funcionará igual, porque el overlay se aplica a sus mallas.

## 8. Escucha (referencia: The Last of Us Part II)

**Referencia:** el Listen Mode de TLOU2 consiste en mantener un botón para concentrarse en el oído, moverse despacio y ver dónde suena el ruido. El *Enhanced Listen Mode* es una función de accesibilidad: un escaneo con pitido en la posición del objetivo, cuyo tono indica la altura relativa, con alcance de 10–30 m y escaneo de 1–5 s configurables (blog oficial de PlayStation, recogido en P-06).

**Arquitectura (desacoplada):**
- `scripts/perception/sound_bus.gd`. Los emisores llaman a `emit_sound(posición, volumen_en_m, tipo, fuente)`. Para cada oyente, el bus calcula:
  - **alcance** = volumen × oído × oclusión × (1 − enmascaramiento);
  - **oclusión** por rayos, multiplicando por cada material atravesado (piedra 0,35, metal 0,5, madera 0,6, tela 0,8; hasta 3 obstáculos);
  - **enmascaramiento** por ruido ambiental cerca del oyente (canal, fundiciones).
- El oyente recibe **solo una estimación**: posición con un error que crece con la distancia y la oclusión y se reduce con la precisión (escucha, Estaño). Nunca recibe la posición real.
- El mismo cálculo decide el volumen del sonido 3D real que oyes: 10 voces como máximo, y si hacen falta más se sustituye la más débil.
- **Emisores:** pasos (andar 7–8 m, correr 16–24, agachado 2–2,5), respiración (3 m, 6 corriendo), toses (13 m), rebuscar (9 m), golpes y aterrizajes, cajas rotas (30 m), beber un frasco (5 m).
- **Escucha del jugador (F):** oído ×1,6 y precisión ×1,5; con Estaño, ×1,6 / ×2,4 más. Cada sonido oído crea un rastro: un eco cálido de anillos en la posición estimada, que **dura 2,5 s** y solo se renueva con un nuevo sonido. Los que caen fuera de pantalla se marcan con un arco en el borde.
  - **No es un radar:** quien está quieto y en silencio no aparece. A 10 m la respiración no se oye; a 1,5 m sí (pruebas LIS07/LIS08).
- **Escucha mejorada** (opción): pitido periódico en el rastro más cercano dentro del alcance, más agudo si está por encima. Alcance (10–30 m) e intervalo (1–5 s) se configuran en Opciones.
- **Separación:** Estaño = cuerpos (relleno azul); Visión = metales (líneas azules); escucha = origen de sonidos (ecos cálidos); Bronce = pulsos alománticos (futuro, aparte de este bus).

**Entidades de prueba (no enemigos):** 13 en la ciudad. Patrullan, rebuscan y se paran. Cada acción física suya es un evento sonoro. También **oyen**: al oír al jugador se detienen y giran hacia donde creen que sonó durante 3 s. `get_last_heard()` es el punto de conexión para la IA real (percepción → sospecha → investigación, DEC-016). **No hay IA de combate, ni pathfinding, ni enemigos:** la integración con enemigos no está terminada.

## 9. Noche de bruma

**Técnica (elegida pensando en el movimiento y en la HD 620):** un único pase a pantalla completa (`scripts/atmosphere/mist_volume.gdshader`):
- recorre el rayo de vista a través de un ruido 3D animado (64³, una sola lectura por paso, cizalla analítica con la altura);
- pasos con espaciado cuadrático: más muestras cerca de la cámara, para que los jirones pasen junto a ella, con dithering;
- se adapta a la profundidad: menos pasos si hay una pared cerca;
- los halos son luz dispersada por las farolas más cercanas, calculada dentro del propio recorrido;
- la bruma es más brillante arriba (iluminada por la luna) y los jirones densos captan más luz, así que se leen como volumen;
- el tramo lejano se resuelve de forma analítica.

Se descartaron los planos transparentes apilados: se leen como cartulinas grises, cuestan overdraw y cortan las paredes.

- Sin Estaño: visibilidad de unos 30 m a pie de calle (estimación con 5 % de contraste: 45 m; prueba `mist_visibility_about_30m`).
- **Remolino alomántico:** mientras arde cualquier metal o usas Acero/Hierro, la bruma gira alrededor del jugador. Al empezar un empujón o tirón, una onda la aparta.
- Las líneas de la Visión, las siluetas y los ecos se dibujan **después** de la bruma: siempre se ven.
- Cielo nocturno sin sol, luna tenue con un brillo pequeño, luz de luna fría, farolas y ventanas cálidas. En la noche no cae ceniza.
- La bruma es la única niebla de la noche (la niebla del entorno se apaga), así que nada se niebla dos veces.
- Con la bruma, la ciudad dibuja menos lejos: 170 / 95 / 60 m.
- Calidad: 4 / 6 / 8 pasos y 4 / 5 / 8 farolas en Bajo / Medio / Alto.

**Medido (Godot 4.7.2, Mesa llvmpipe = render por software en CPU, 1280×720):**

| Vista | Noche ms/frame | Atardecer ms/frame | Draw calls noche / atardecer |
|---|---|---|---|
| calle con farolas | 162 | 101 | 94 / 127 |
| bulevar en vuelo | 170 | 113 | 76 / 108 |
| calle skaa | 140 | 110 | 77 / 107 |
| canal | 171 | 117 | 64 / 97 |
| azoteas altas | 174 | 126 | 121 / 149 |
| mirando arriba | 148 | 66 | 51 / 55 |

En software, la noche cuesta entre un 27 % y un 60 % más por frame en las vistas de ciudad y dibuja un 14–34 % menos de llamadas. **El coste real en la HD 620 no está medido**: el render por software no lo representa. Para eso está F9 en Bajo, Medio y Alto. CPU de juego (sin render) con 13 entidades, bus sonoro y bruma: 4,8 ms/frame de proceso y 1,9–2,3 de física, igual que la línea base de Pass 19.

## 10. Terminado, parcial y pendiente

**Terminado y probado:** rueda (MW-01..07, 10, 12, 15, 17..23), leases de tiempo, V/Ctrl contextuales, Peltre completo (§5), frascos y refugios, muerte y reaparición, Estaño (§7), bus acústico, escucha y escucha mejorada, entidades de prueba que oyen, Noche de bruma y cambio de ambiente.

**Parcial:**
- **Color del Estaño en el Atardecer:** el tonemapper AgX lo desvía. **Decisión pendiente:** pasar el Atardecer a tonemapper lineal (cambia un poco su aspecto) o aceptarlo solo en ese ambiente.
- **Oclusión acústica:** los edificios de una misma celda comparten cuerpo físico, así que como mucho cuenta un obstáculo por celda.
- **Sonidos:** son marcadores procedurales (`tools/gen_sfx.py`), sin sonido distinto por material del suelo.
- **Fuerza del Peltre:** solo se ve en las cajas, los barriles y la vagoneta. No se pueden cargar ni lanzar objetos.

**Pendiente (depende de sistemas que no existen):**
- Poderes de Zinc, Latón, Cobre y Bronce.
- Combate (Peltre aplicado al cuerpo a cuerpo).
- IA de enemigos conectada a `get_last_heard()`.
- Personaje con esqueleto.
- Medida en la HD 620.
- Ceniza del Atardecer (DEC-020).

## 11. Pruebas ejecutadas (Godot 4.7.2)

| Suite | Resultado |
|---|---|
| Player Core (`scenes/player_core_playtest.tscn`) | 51/51 |
| Traversal Feel | 22/22 |
| Pass 16–17 | 12/12 |
| Pass 18 ciudad | 14/14 (ahora fija el Atardecer para probar los presets) |
| Pass 19 Peltre | 19/19 (actualizada: avivar = Ctrl con Peltre elegido; frasco suelto = +1 carga; arrastre leve tras 5 s) |
| **Pass 20 sistemas** (`tests/pass20_systems_playtest.tscn`) | **56/56** |
| **Pass 20 ciudad** (`tests/pass20_city_playtest.tscn`) | **14/14** |

Herramientas de QA visual: `tests/mist_screenshot_probe.tscn` (vistas, estados del Estaño y coste noche/atardecer), `tests/perception_screenshot_probe.tscn` (silueta, escucha, rueda, HUD) y `tests/tin_color_probe.tscn` (color medido).

Durante este pase las pruebas encontraron y se corrigieron:
- la rueda se confirmaba sola si se abría sin Tab pulsado;
- el empuje de la vagoneta se perdía por el rozamiento y el jugador se colaba por su lado (ahora va sobre raíles);
- el color de la silueta se desviaba con la exposición;
- la reaparición podía guardar un punto en el aire.

## 12. Protocolo de prueba manual (15 min)

1. **Rueda:** mantén Tab, mueve el ratón, suelta en Estaño. Repite y pulsa Esc: no cambia nada. Ábrela y cambia de ventana con Alt+Tab: al volver no hay cámara lenta ni rueda abierta.
2. **Estaño en la bruma:** con Estaño elegido, V (se nota la diferencia), luego mantén Ctrl (casi desaparece la bruma) y mira una farola de cerca (deslumbra).
3. **Siluetas:** junto a un patio del suburbio skaa con Estaño encendido, busca el cuerpo azul tras la pared.
4. **Escucha:** en la plaza, mantén F; los pasos dejan ecos. Quieto junto a alguien parado solo oyes su respiración muy cerca.
5. **Peltre:** R, Peltre elegido + Ctrl corriendo contra las cajas del patio del Bruto (suroeste de la plaza); empuja la vagoneta sin y con Peltre.
6. **Al límite:** con Peltre ardiendo, cae desde muy alto o recibe un golpe grande; mira cómo la barra del Peltre baja más rápido. Apágalo antes de 25 PV: mueres y vuelves al refugio.
7. **Frascos:** gasta Peltre, G (animación, +45). Bebe con todo lleno (se rechaza). Descansa en el brasero (G).
8. **Ambiente:** F10. Compara FPS con F3 y haz F9 en cada calidad.
