# Lectura, HUD y tutorial (S-UI)

Pilares: P06, P10. Problemas: V11–V14.

- **S-UI-01 — Una instrucción a la vez,** ≤ 8 palabras, con el icono de la tecla,
  abajo en el centro. Kelsier da contexto en subtítulo, no teclas. Nada de bandas de
  tres líneas.
- **S-UI-02 — Líneas de metal canónicas:** azules, finas, más brillantes cuanto más masa
  tiene el metal; el objetivo elegido un poco más gruesa. Nada de haces blancos.
- **S-UI-03 — Marcadores de objetivo pequeños y diegéticos:** un farol encendido, una
  bandera, humo; nunca columnas de luz que tapan el cielo ni conos que llenan la pantalla.
- **S-UI-04 — Reservas de metal en un solo bloque** junto a la retícula al usarlas y
  oculto cuando no; legible a 720p.
- **S-UI-05 — Altura legible:** bruma en capas, tejados con colores/materiales
  distintos por altura, hitos (Kredik Shaw) siempre visibles como orientación.
- **S-UI-06 — Tutorial:** cada lección se aprende en un espacio que obliga a usar el
  verbo, sin texto si es posible; la prueba cronometrada final se conserva.

## Controles (informe: `docs/INVESTIGACION/05_CONTROLES.md`, manda sobre este bloque)

- **S-UI-07 — Esquema de teclado y ratón (R44).** Una tecla tiene como mucho dos significados, separados por un
  contexto excluyente y visible (apuntando o no; aire o suelo; icono de contraataque o no; pulsar o mantener),
  nunca por el metal elegido. Mapa: WASD moverse; Espacio saltar (mantener en el aire = Empujar abajo; ×2 =
  moneda); Shift correr; C agacharse; Q/E empujar/atraer (apuntando: la pieza); clic der. mantener = apuntar;
  R = contraataque (solo con icono sobre el enemigo); clic izq. apuntando = moneda, sin apuntar = golpe si un enemigo que te ha visto
  está a ≤ 2,5 m; Ctrl en el aire = Foco de travesía, en el suelo con Estaño = escuchar, nunca aviva; F = cuerpo
  (derribar, coger, soltar; apuntando = lanzar); Tab mantener = rueda de metales y frascos (metal marcado + soltar =
  encender o apagar; frasco marcado + R o clic izq. = beber, como Red Dead Redemption 2); X soltar objetivo / cancelar lanzamiento; botón central fijar; rueda del ratón
  ciclar; laterales = alias de Q y E. Libres: V (preajuste «moneda en tecla propia»), G, Z (moneda en una
  pulsación), 1–0.
- **S-UI-08 — Reasignar y accesibilidad (R42, R43).** Todas las acciones del jugador se reasignan, en teclado y en
  mando, con tecla principal y alternativa; se guarda en `user://controles.cfg` con tipos simples (nunca
  `get_var(true)`). Los avisos leen el `InputMap` en vivo y muestran el icono del último dispositivo. «Mantener o
  alternar» por verbo: correr, agacharse (alternar por defecto), apuntar, Foco, escuchar, rueda. Z = moneda en una
  pulsación; ventana de doble pulsación 0,3–0,8 s; ventana de contraataque ×1,0–×2,0; sensibilidad ×0,25–×4 por
  separado normal y apuntando; invertir Y por dispositivo.
- **S-UI-09 — Mando (propuesta; el director lo decide al probarlo con un mando).** RT/LT empujar/atraer (analógicos; se mantienen a la vez). LB mantener = apuntar. RB: en el aire Foco de travesía, en el suelo con Estaño escuchar; apuntando = moneda.
  A saltar; B agacharse (apuntando: cancelar); X cuerpo; Y golpe y, con icono, contraataque; L3 correr; R3 fijar. Cruceta arriba mantener =
  rueda (stick der. elige; frasco marcado + X = beber). Zona muerta 0,2 en sticks y 0,1 en
  gatillos.
- **S-UI-10 — Panel de controles, estilo Assassin's Creed (director 2026-12-10, hecho).** Arriba a la derecha, qué hace
  cada tecla **ahora**, leído del estado real 10 veces por segundo: nada cerca, guardia desprevenido (F derribar),
  cuerpo en el suelo (F coger), cargando (F soltar; Shift y Espacio atenuados), apuntando (clic izq. moneda, F lanzar
  con Peltre), en el aire (Ctrl Foco, F derribo aéreo), combate (clic izq. golpe, R contraataque con el icono).
  Perfil bajo / alto: Shift mantenido moviéndote; lo que cambia sale en dorado (hoy solo el ruido de los pasos,
  18–24 m). Las teclas sin uso se atenúan, nunca se esconden. Se oculta en Opciones. `scripts/ui/controls_panel.gd`.
- **S-UI-11 — Minimapa 3D, estilo Watch Dogs (director 2026-12-10, hecho).** Abajo a la izquierda, 300 × 210 px.
  La ciudad vista desde una cámara inclinada 58° detrás de ti, que gira con la cámara del juego; edificios extruidos
  a su altura real (de `building_footprints` del distrito), canal en azul, flecha del jugador con línea al suelo
  cuando estás alto. 70 m a cada lado, edificios hasta 130 m. Dibujado en 2D (polígonos), sin segundo render: barato
  en la HD 620. Sin guardias ni objetivos (pendiente de decidir por legibilidad del sigilo). `scripts/ui/minimap.gd`.

Estado (2026-12-09, regresión 19/19): **hecho** de S-UI-07 — Ctrl nunca aviva; Ctrl en el suelo con Estaño escucha,
si no es el Foco (el modo se fija al pulsar); la rueda enciende y apaga el metal marcado y Acero/Hierro encendidos
son la Visión; V, R y F sin tecla por defecto. **Pendiente:** E-3 (apuntar con clic der., moneda con clic izq.),
contraataque en R, golpe, tecla del cuerpo (F), frascos en la rueda, S-UI-08 (reasignar, mantener/alternar) y
S-UI-09 (mando).
