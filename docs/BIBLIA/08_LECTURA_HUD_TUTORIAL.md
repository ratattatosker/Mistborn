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
  moneda); Shift correr; C agacharse; Q/E empujar/atraer (apuntando: la pieza); clic der. mantener = apuntar,
  pulsar con icono = contraataque; clic izq. apuntando = moneda, sin apuntar = golpe si un enemigo que te ha visto
  está a ≤ 2,5 m; Ctrl en el aire = Foco de travesía, en el suelo con Estaño = escuchar, nunca aviva; F = cuerpo
  (derribar, coger, soltar; apuntando = lanzar); Tab mantener = rueda (enciende y apaga cada metal); 1–3 beben la
  ranura de frasco, G = ranura 1; X soltar objetivo / cancelar lanzamiento; botón central fijar; rueda del ratón
  ciclar; laterales = alias de Q y E. Libres: V (preajuste «moneda en tecla propia»), R, Z (moneda en una
  pulsación), 4–0.
- **S-UI-08 — Reasignar y accesibilidad (R42, R43).** Todas las acciones del jugador se reasignan, en teclado y en
  mando, con tecla principal y alternativa; se guarda en `user://controles.cfg` con tipos simples (nunca
  `get_var(true)`). Los avisos leen el `InputMap` en vivo y muestran el icono del último dispositivo. «Mantener o
  alternar» por verbo: correr, agacharse (alternar por defecto), apuntar, Foco, escuchar, rueda. Z = moneda en una
  pulsación; ventana de doble pulsación 0,3–0,8 s; ventana de contraataque ×1,0–×2,0; sensibilidad ×0,25–×4 por
  separado normal y apuntando; invertir Y por dispositivo.
- **S-UI-09 — Mando.** RT/LT empujar/atraer (analógicos; se mantienen a la vez). LB mantener = apuntar, pulsar con
  icono = contraataque. RB: en el aire Foco de travesía, en el suelo con Estaño escuchar; apuntando = moneda.
  A saltar; B agacharse (apuntando: cancelar); X cuerpo; Y golpe; L3 correr; R3 fijar. Cruceta arriba mantener =
  rueda (stick der. elige); izq./der. ciclar ranura de frasco; abajo beber. Zona muerta 0,2 en sticks y 0,1 en
  gatillos.
