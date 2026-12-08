# PRIMERO — Pass 25: lo que pidió el beta tester

- Build: Mistborn 004 · Pass 25 (`0.1.0-pass25`). Incluye los controles de Pass 25 y el tutorial.
- **Más peso y más fuerza:** gravedad 15 m/s², saltas 2 m, flotas menos en vuelo y los empujes pegan casi el doble.
- **Caídas:** sin Peltre, hasta unos 12 m sin daño, y el daño es menos de la mitad. El Reflejo de Peltre (Pass 22) sigue gastando Peltre de la reserva en vez de dejarte morir.
- **Agarre a pared:** en el aire, muévete contra una pared y te quedas agarrado.
  - **Espacio** salta; si pulsas otra vez, es un salto con moneda.
  - **C** te suelta.
- **Estaño:** quemarlo ya despeja la bruma y marca a la gente en azul hasta 75 m, también a la vista. Avivar solo llega más lejos.
- **Salto con moneda:** la moneda sale rápida contra el empuje. Con WASD inclinas el salto y corriges la trayectoria.
- Detalle, medidas y decisiones pendientes: `docs/PASS_25_FEEDBACK_BETA.md`.
- Ejecutado en Godot 4.7.2: 15 suites, 299 casos, 0 fallos. Sin probar con una persona.

---

# PRIMERO — Tutorial

- **Nuevo: tutorial jugable.**
  - En el primer arranque, pulsa **T** cuando lo ofrezca. Cuando quieras: **Esc → Tutorial**.
  - Ocho lecciones cortas y una prueba final contra el reloj con medallas.
  - Caer a la bruma te devuelve al instante. Se puede saltar desde Esc.
- Diseño, referencias y cómo ajustarlo: `docs/TUTORIAL.md`.
- Ejecutado en Godot 4.7.2: Tutorial 14/14 (bot con entradas reales, prueba final en 21,1 s). Regresión sin fallos: Pass 22 32/32 · Player Core 46/46 · Traversal Feel 22/22 · Pass 16–17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 56/56 y 14/14 · Pass 21 22/22 y 6/6. Sin probar con una persona: tiempo real de un primerizo, legibilidad y baliza con bruma.

---

# PRIMERO — Build activa Pass 22

- Build: Mistborn 004 · Pass 22 — **movimiento, caídas, apuntado y rendimiento**. Incluye todo Pass 21.
- **Ratón:** clic izquierdo = Acero, clic derecho = Hierro (Q/E siguen). F2 ya no existe: hay un solo apuntado.
  - Acero va adonde miras.
  - Retícula quieta sobre un metal pesado = «Q · ESTE», empujas ese.
  - **Opcional, para comparar:** Opciones → Juego → «Acero al soltar» (estilo Dishonored): mantienes Q para apuntar («SUELTA Q») y al soltar empujas.
- **Q/E mantenidos** enganchan el siguiente metal cuando acaba el impulso.
- **Pass 25 (controles del director, ejecutado en Godot 4.7.2, 16 suites sin fallos):**
  - **C** agacharse. La capa es solo visual.
  - **Moneda = siempre Espacio×2:** salta y vuelve a pulsar = salto con moneda; cayendo = frena; justo al tocar suelo (círculo blanco) = aterrizaje sin daño.
  - **C mantenida + Peltre, luego Espacio** = salto cargado.
  - Puedes ir de tejado en tejado a saltitos sin metales (chimeneas medianeras como escalones).
  - Ver `docs/PASS_25_CONTROLES_NPC_TEJADOS.md`.
- **Pass 24 (sigue vigente):** barra de fatiga del Peltre; avivar Estaño cerca de un farol o de un ruido fuerte te aturde. Ver `docs/PASS_24_BIBLIA_PELTRE_ESTANO.md`.
- **Pass 23 (biblia, ejecutado en Godot 4.7.2, 12 suites sin fallos):** para subir ya no hay que mirar arriba. Espacio mantenido en el aire empuja el metal de debajo (o una moneda). Saltar y mantener = salto con moneda. Ya no se usa el doble Espacio. Ver `docs/PASS_23_BIBLIA_ACERO_HIERRO.md`.
- **Caídas:**
  - Espacio en el aire frena con una moneda.
  - El Reflejo de Peltre absorbe golpes (Opciones → Juego).
  - El daño de una caída normal no pasa de 70.
  - Un aviso «IMPACTO» te avisa antes de tocar el suelo.
- **Cornisas** con los poderes activos; Hierro termina subiéndote al anclaje.
- **Calidad:** Bajo/Medio/Alto ya se distinguen. VSync viene desactivado. **F9** dice si el límite es la CPU o la GPU.
- Informe, ajustes y prueba de 10 minutos: `docs/PASS_22_MOVIMIENTO_RENDIMIENTO.md`.
- Ejecutado en Godot 4.7.2: Pass 22 32/32 · Player Core 46/46 · Traversal Feel 22/22 · Pass 16–17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 sistemas 56/56 · Pass 20 ciudad 14/14 · Pass 21 guardias 22/22 · Pass 21 ciudad 6/6. FPS en tu gráfica: sin medir (F9).

---

# PRIMERO — Build activa Pass 21

- Build: Mistborn 004 · Pass 21 — **guardias y sigilo**: 8 guardias que te ven y te oyen, investigan, dan la alarma, te persiguen y golpean. Incluye todo Pass 20.
- Agáchate (Z) y quédate en la oscuridad; lanza monedas para distraerlos o derribarlos; huye por los tejados. Los arcos alrededor del centro indican quién te está notando.
- Opciones → Juego: «Guardias en la ciudad» e «Indicadores de detección».
- Informe y prueba de 10 minutos: `docs/PASS_21_GUARDIAS_SIGILO.md`.
- Ejecutado en Godot 4.7.2: Pass 21 22/22 y 6/6; regresión 51/51, 22/22, 12/12, 14/14, 19/19, 56/56 y 14/14. FPS en tu gráfica: sin medir (F9).

---

# PRIMERO — Build activa Pass 20

- Build: Mistborn 004 · Pass 20 — rueda de metales (Tab), Peltre completo, frascos con cargas y refugios, Estaño visual, escucha y **Noche de bruma**. Incluye todo Pass 19.
- Escena `scenes/luthadel.tscn`. Arranca en Noche de bruma: **F10** cambia al Atardecer.
- **Tab** rueda · **V** Visión (Acero/Hierro) o quemar el metal elegido · **Ctrl** Foco (Acero/Hierro) o avivar · **G** frasco / descansar · **F** escuchar · **R** Peltre directo.
- Informe, controles, medidas y protocolo de 15 min: `docs/PASS_20_RUEDA_PELTRE_ESTANO_BRUMA_ESCUCHA.md`.
- Ejecutado en Godot 4.7.2: 51/51, 22/22, 12/12, 14/14, 19/19, 56/56 y 14/14. FPS en tu gráfica: sin medir (F9).

---

# PRIMERO — Build activa Pass 19

- Build: Mistborn 004 · Pass 19 — **Peltre** (R; Shift lo aviva), reservas de metal, vida y daño por caída, agarre de cornisas, frascos de metal. Incluye todo Pass 18.
- Detalle, números medidos y prueba de 5 minutos: `docs/PASS_19_PELTRE.md`.
- Ejecutado en Godot 4.7.2: 51/51, 22/22, 12/12, 14/14 y 19/19.

---

# PRIMERO — Build activa Pass 18

- Build: Mistborn 004 · Pass 18 — Luthadel rehecha desde cero, pintada, y preparada para i3 + gráfica integrada. Incluye todo Pass 17.
- Escena inicial nueva: `scenes/luthadel.tscn` (renderer Compatibility). El distrito antiguo sigue en `scenes/traversal_test.tscn`.
- **Esc** opciones · **F3** rendimiento · **F7** calidad · **F9** benchmark (guarda en `user://benchmark.txt`).
- Detalle y prueba de 10 minutos: `docs/PASS_18_CIUDAD_RENDIMIENTO.md`.
- Ejecutado en Godot 4.7.2: 51/51, 22/22, 12/12 y 14/14. FPS en tu gráfica: sin medir (usa F9).

---

# PRIMERO — Build activa Pass 17

- Build: Mistborn 004 · Pass 17 — apuntado híbrido: Acero elige el metal que te lleva adonde miras (puede estar detrás, flecha en el borde); Hierro, lo que marca la retícula. Incluye todo Pass 16.
- **F1** controles · **F2** apuntado (híbrido/retícula/dirección) · **F4** nivel de flotación.
- Detalle y prueba: `docs/PASS_17_APUNTADO_HIBRIDO.md` (y `docs/PASS_16_FLOTACION_LINEAS_IMAN.md`).
- **No se ejecutó Godot al preparar esta pasada.** Revisa la consola primero.

---

# PRIMERO — Build activa Pass 16

- Build: Mistborn 004 · Pass 16 — flotación (trípode / moneda), Q+E a la vez, imán de objetivo y Visión a través de paredes. Godot 4.7.2.
- Escena inicial: `scenes/traversal_test.tscn`. **F1** controles · **F2** modo de apuntado · **F4** nivel de flotación.
- En el aire, mantén Q sobre metal de debajo para formar un trípode y flotar. Espacio sube, Z baja.
- Todo lo nuevo, cómo ajustarlo y la prueba de 15 minutos: `docs/PASS_16_FLOTACION_LINEAS_IMAN.md`.
- **No se ejecutó Godot al preparar esta pasada.** Abre el proyecto en el editor y revisa la consola primero.

---

# PRIMERO — Build activa Pass 15

- Build: Mistborn 004 · Pass 15 — cámara cómoda, física coherente, Sight de los libros, Foco tiempo-bala y arte pictórico. Godot 4.7.2.
- Escena inicial: `scenes/traversal_test.tscn`. **F1** muestra los controles.
- Q = Acero, E = Hierro: usan el metal marcado con el rombo en la retícula. V = Visión. Ctrl (mantener) = Foco (tiempo bala).
- Todo lo nuevo y cómo desactivarlo pieza a pieza: `docs/PASS_15_CAMARA_PODERES_ARTE.md`.
- **No se ejecutó Godot al preparar esta pasada.** Abre el proyecto en el editor y revisa la consola primero. Algunas pruebas antiguas fallarán porque comprueban contratos de Pass 14 que cambiaron a propósito.

---

# PRIMERO — Build activa Pass 13

- Build: Mistborn 004 Traversal Feel Pass 13 — Allomantic Focus Maneuver Assist. Motor Godot 4.7.2.
- Abre `project.godot` con Godot 4.7.2 y ejecuta el proyecto. La escena inicial es `scenes/traversal_test.tscn`.
- `F8` alterna Forward+ / Compatibility reiniciando la instancia de juego. F3 muestra el renderer real y su driver; el cambio no conserva la posición actual.
- Focus se activa manteniendo Ctrl. **No pausa completamente el juego ni congela al jugador.** El mundo dinámico registrado ralentiza hacia 0.20×; jugador, cámara, input y UI siguen a 1×.
- Durante Focus el jugador conserva movimiento y caída, con gravedad descendente 0.45×, steering aéreo 1.80× y límite de caída 8.5 m/s. Al soltar Ctrl hay una ventana de continuidad de 0.55 s mientras desciende. No hay impulso ascendente artificial ni hover.
- Mantén Q/E durante Focus para preparar un anclaje. Si había una acción activa, se suspende y libera su objetivo viejo sin borrar la inercia. Al soltar Ctrl, Q/E mantenido comienza sobre el nuevo objetivo válido. El objetivo preparado resiste pequeños desplazamientos del retículo mientras siga a rango y con línea de visión. Steel e Iron no pueden borrar los objetivos activos del otro. Mantener `W + E + Ctrl` no debe bloquear el movimiento.
- Sight es `V` (toggle). La moneda y demás actores registrados siguen en cámara lenta, no se congelan. Los NPC/proyectiles futuros deberán integrarse explícitamente al controlador de tiempo del mundo.
- Guía técnica: `docs/ALLOMANTIC_FOCUS_MANEUVER_ASSIST_PASS_13.md`. Playtest: `docs/PLAYTEST_VERIFICATION_PASS_13.md`.

# Mistborn — Luthadel Traversal Test District 004 · Pass 13

## Abrir y ejecutar

1. Extrae el ZIP completo.
2. Abre `project.godot` con **Godot 4.7.2**.
3. Pulsa **F5 / Ejecutar proyecto**. La escena inicial es `scenes/traversal_test.tscn`.
4. Apareces en el distrito de Luthadel preparado para probar movimiento y alomancia.

`scenes/main.tscn` sigue siendo la escena base de Luthadel. `scenes/traversal_test.tscn` la instancia y añade el distrito de recorrido.

## Estado técnico

Renderer solicitado Forward+; FSR1 0.82 por defecto y F7 recorre 0.70/0.78/0.86/0.94. Si Godot cae a Compatibility, la escala 3D vuelve a 1.0 para evitar desenfoque bilineal. Xvfb no ofrece `VK_KHR_surface`, por lo que Forward+ no se certifica en las pruebas headless; debe comprobarse localmente.

## Controles

- **WASD:** movimiento.
- **Shift:** sprint.
- **Space:** salto normal; doble pulsación según la mecánica existente de Coin Jump.
- **Q:** Steel.
- **E:** Iron.
- **Ctrl (mantener):** Allomantic Focus: ralentiza el mundo dinámico registrado y mejora el control aéreo; el jugador sigue moviéndose. Mantener Q/E prepara un anclaje y soltar Ctrl ejecuta la fuerza sobre el nuevo objetivo válido.
- **F3:** mostrar/ocultar depuración.
- **F5:** reiniciar al punto inicial North Skaa (dentro del distrito de prueba).
- **F6:** iniciar/detener una grabación de traversal.
- **V (toggle):** Allomantic Sight; muestra hasta doce líneas metálicas.

No hay alternancia de Iron A/B durante el juego. Iron utiliza un único modelo activo: **atracción radial continua**. El prototipo de tether queda archivado, no conectado a controles ni al Inspector. Steel mantiene la asistencia direccional vertical en 0 por defecto.

## Iron — contrato activo

- La primera pulsación válida de E adquiere un objetivo.
- Ese objetivo permanece fijado hasta soltar E; no hay retargeting automático.
- La dirección de la reacción se recalcula cada tick físico desde el origen alomántico actual del personaje hacia el punto metálico actual del objetivo.
- La fuerza se añade a la velocidad existente. No se reemplaza ni se proyecta el vector de movimiento.
- La gravedad permanece activa. El balanceo y las trayectorias curvas emergen de fuerza radial + gravedad + inercia.
- Se usa el resolver compartido de masa y soporte para decidir si se mueve el personaje o el objetivo.
- Pass 22: la bonificación cuadrática de cono superior y la asistencia contextual de llegada a farolas se eliminaron (estaban desactivadas). La llegada es ahora una subida de cornisa a ≤ 2,6 m del anclaje.

El contrato técnico completo está en `docs/TRAVERSAL_FEEL_PASS_03_IRON_CANONICAL_RADIAL_PULL.md` y `docs/CURRENT_ALLOMANCY_SPEC.md`.

## Ensayos de traversal

F5 devuelve al inicio repetible de North Skaa. F6 inicia una medición; al pulsar F6 otra vez se guarda una fila en `user://traversal_trials_v3.csv`.

La grabadora registra duración, distancia recorrida y desplazamiento neto, velocidades media/máxima, tiempo en aire/suelo, tiempo por encima de 15 y 25 m/s, activaciones y adquisiciones de Steel/Iron, usos de Coin Jump, transiciones de poder, distancia media del objetivo durante Iron, componentes radial/tangencial de la velocidad y FOV medio/máximo.

Las bandas corto (8–12 s), medio (15–25 s) y largo (30–45 s) son etiquetas de análisis, no objetivos que el juego imponga ni duraciones óptimas demostradas.

## El distrito

- Longitud geométrica calculada: **4.850,16 m**.
- 22 puntos de control con superficie física verificada.
- 318 edificios generados.
- 24 pasarelas elevadas en 6 grupos, rampas de acceso y plataformas de madera/metal.
- 4 grúas industriales con pasarelas superiores y escaleras de mantenimiento.
- Muralla oriental, paseo superior y accesos.
- 4 patios de obstáculos con muros escalonados y mástiles metálicos targetables.
- Canal sur con dos puentes y caminos de ribera.
- Suelo continuo de 1.260 × 880 m y calles transversales para crear rutas alternativas.

Los tiempos teóricos del recorrido completo son estimaciones geométricas según velocidades configuradas, no tiempos de partida medidos.

## Archivos relevantes

- `scenes/traversal_test.tscn`: escena de inicio del laboratorio.
- `scenes/main.tscn`: escena base de Luthadel.
- `scripts/iron_controller.gd`: atracción radial Iron activa.
- `scripts/traversal_trial_recorder.gd`: registro de ensayos F6.
- `docs/TRAVERSAL_FEEL_PASS_03_IRON_CANONICAL_RADIAL_PULL.md`: decisión y contrato de Iron.
- `docs/experiments/`: prototipos retirados y snapshots históricos.
- `tools/test_traversal_district_static.py` y `tools/test_luthadel_expansion_static.py`: pruebas estáticas.
- `VALIDATION_REPORT.md`: resultados y límites de validación.

## Estado y limitaciones

El editor Godot 4.7.2 escanea el proyecto sin errores de parseo. El test específico de traversal verifica el modelo único, el reset, el FOV en reposo y el CSV. Las pruebas estáticas verifican el distrito y Luthadel. El smoke test verifica los 22 puntos con suelo.

Esto **no** certifica que el movimiento sea divertido ni que Iron ya tenga el tacto definitivo. Falta probarlo manualmente con teclado y ratón. El entorno automatizado usa Mesa `llvmpipe` (renderer por CPU), no la Intel HD 620 del equipo objetivo; sus FPS no predicen el rendimiento allí. Algunas pruebas headless dejan avisos de recursos gráficos/RID al cerrar, aunque alcanzan sus marcadores de validación.


## Novedades del Pass 05

- Allomantic Focus implementado como habilidad de mantener Ctrl. Mundo dinámico registrado a 0.20× con transición de 0.08 s; personaje, cámara, input y UI permanecen a 1×. `Engine.time_scale` global permanece en 1.
- Las monedas se registran en el controlador temporal. Velocidad, gravedad, fuerzas, impulsos y timers propios respetan la escala temporal. Q/E y la selección fija de objetivos no cambian.
- Los parámetros `focus_world_time_scale` y `focus_transition_duration` se editan en el Inspector de la raíz de `scenes/main.tscn`.
- Player Core reparado: 35/35 pruebas, con fixtures de suelo/targets adecuados y aserciones alineadas con Coin Jump y targeting actuales.

## Novedades del Pass 04

- La cámara usa la velocidad 3D para el FOV y mantiene el encuadre dinámico durante el planeo rápido después de soltar Q/E.
- La cámara añade hasta 1.15 m de look-ahead según la velocidad horizontal. No cambia la velocidad, el apuntado ni la adquisición de objetivos.
- Activar Steel/Iron quieto no debe ampliar el FOV.
- Sight muestra la distancia del objetivo seleccionado, no la de todos los previews.
- Steel no aplica sesgo vertical artificial por defecto (`vertical_assist_strength = 0.0`).
- La moneda calcula la separación de impacto según radio y grosor para reducir clipping en suelo y paredes.

## Qué verificar manualmente

Sigue `docs/PLAYTEST_VERIFICATION_PASS_05.md`. Prioridades: comodidad de cámara en aceleración/planeo, legibilidad de la distancia en Sight, dirección natural de Steel, conservación de velocidad tangencial con Iron y contacto físico de Coin Jump. **Allomantic Focus ya está implementado como primer prototipo funcional.** Su cobertura de mundo actual es limitada a monedas dinámicas registradas; aún no hay NPC/proyectiles de combate. La utilidad real sobre anclajes estáticos y el tacto requieren playtest humano.


## Limitación específica de Focus
El distrito actual contiene edificios estáticos y monedas dinámicas, pero no enemigos ni NPC móviles. Focus ralentiza las monedas y cualquier actor que se integre explícitamente en `MistbornWorldTimeController`; no ralentiza automáticamente cada nodo de la escena. Para futuros NPC, su IA, animaciones, timers y movimiento deberán usar el delta temporal del mundo.


## Traversal Feel Pass 07 — WASD, UAL2 bridge and quality

- Grounded movement is camera-relative strafe: W/S move along camera heading; A/D strafe without rotating the avatar into each lateral vector. In air, the visual may face actual travel direction.
- `Visual` supports an external humanoid `AnimationLibrary` resource (default library name `UAL2_Standard`) with retargeted tracks rooted at the character instance. The actual user GLB/UAL2 files are not included in this development archive; final clip/axis validation remains pending.
- `Model Forward Offset Degrees` is editable in the Inspector, including at runtime.
- Allomantic Sight permits up to eight lines, with thicker brighter ribbons for the reduced-resolution compatibility renderer. Roof anchor density was increased in Pass 07 relative to Pass 06.
- Default 3D render scale is 0.50 for integrated GPUs; F7 cycles 0.55, 0.60, 0.45 and 0.50. At 1280x720 these scales render 640x360, 704x396, 768x432 and 576x324 respectively. Interface remains native resolution. The Compatibility renderer uses bilinear scaling; FSR is not available in that renderer.
- Focus is activated by holding Ctrl; V toggles Sight.

## Pass 08 — WASD, Character Facing and Visual Clarity (histórico; reemplazado por Pass 10)
- Fixed grounded input/facing contract: W/S follow camera forward/back and A/D strafe. Ordinary WASD does not rotate the Player root; the visual follows camera heading while grounded and only faces travel direction during active airborne Steel/Iron.
- Added an independent `ModelFacingCorrection` parent. `Model Forward Offset Degrees` defaults to 180° provisionally for the reported backward-facing mesh; set to 0° if the supplied GLB already faces Godot -Z.
- Raised default 3D render scale from 0.45 to 0.50. F7 cycles 0.55 / 0.60 / 0.45 / 0.50. At 1280x720 these correspond to 704x396 / 768x432 / 576x324 / 640x360. UI remains native resolution; Compatibility renderer still uses bilinear scaling.
- Sight now permits eight lines; simplified roof anchors are selectable more often (72% placement in the Performance profile).
- HUD states Ctrl=hold Focus, V=toggle Sight, F7=render scale.
- Actual character/UAL2 animation tracks remain unverified because the supplied handoff archive does not include the user's GLB assets. The library connection passes a synthetic attachment test only.
- Current tests: Player Core 40/40; Traversal Feel 16/16; district static 14/14; Luthadel static 16/16; Godot editor parse and Luthadel runtime smoke test pass. Headless dummy renderer still emits RID/resource leak warnings at shutdown.



Para importar el modelo y clips incluidos en UAL1 Standard, sigue `docs/UAL1_STANDARD_ANIMATION_INTEGRATION.md`.


## Cambios Pass 10 — estado vigente

- Mantener Ctrl activa Focus. El HUD superior indica `[CTRL HELD]` y 0.20× para mundo registrado; el personaje sigue a 1×, pero Focus mejora el giro aéreo a 1.65× y reduce la gravedad descendente a 0.55× mientras se sostiene. No crea elevación artificial.
- Sight: V toggle, hasta 12 líneas.
- Q/E adquieren según la intención completa en 3D: W, Space y W+Space. Los objetivos se eligen por la reacción física real, no por un vector inventado. El target queda fijo hasta soltar.
- Once placas metálicas físicas rodean la zona de inicio y existe rigging elevado: Steel puede reaccionar hacia arriba contra placas debajo del personaje; Iron puede tirar hacia arriba desde anclajes elevados.
- Renderer Forward+: FSR 0.82/sharpness 0/MSAA off. Si cae a Compatibility, se usa resolución 3D nativa para evitar blur.
- Pruebas: Player Core 43/43; Traversal Feel 22/22; distrito estático 15/15; Luthadel estático 16/16.
- Ver primero `docs/PLAYTEST_VERIFICATION_PASS_10.md`.

## Estado operativo actual — Pass 10

- Build ID: `MISTBORN_004_TRAVERSAL_FEEL_PASS_010_DIRECTIONAL_INTENT_FOCUS_AIR_FORWARD_PLUS`.
- Pruebas: Player Core 43/43, Traversal Feel 22/22, distrito estático 15/15, Luthadel estático 16/16.
- Forward+ está solicitado en `project.godot`; Xvfb solo verificó el fallback Compatibility, no la ruta Vulkan real.
- El perfil de anclajes del spawn contiene once placas metálicas y rigging elevado. La batería runtime comprueba candidatos compatibles para W, Space y W+Space en Steel e Iron.
- La integración visual/animaciones UAL2 es aún responsabilidad del import local del usuario; el archivo UAL2 no está incluido en este ZIP.
