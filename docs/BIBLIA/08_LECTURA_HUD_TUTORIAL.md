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
  verbo, sin texto si es posible; la prueba final junta todos los verbos, sin reloj ni medallas
  (director 2026-12-23: nada de notas ni puntuaciones).

## Controles (informe: `docs/INVESTIGACION/05_CONTROLES.md`, manda sobre este bloque)

- **S-UI-07 — Esquema de teclado y ratón (R44).** Una tecla tiene como mucho dos significados, separados por un
  contexto excluyente y visible (apuntando o no; aire o suelo; icono de contraataque o no; pulsar o mantener),
  nunca por el metal elegido. Mapa: WASD moverse; Espacio saltar (mantener en el aire = Empujar abajo; ×2 =
  moneda); Shift correr; C agacharse; Q/E empujar/atraer (apuntando: la pieza); clic der. mantener = apuntar;
  R = guardia y, a tiempo, parada; clic central o X = marcar en pelea; clic izq. apuntando = moneda, sin apuntar = golpe si un enemigo que te ha visto
  está a ≤ 2,5 m; Ctrl en el aire = Foco de travesía, en el suelo con Estaño = escuchar, nunca aviva; F = cuerpo
  (derribar, coger, soltar; apuntando = lanzar; en el aire = caer sobre el guardia que miras); Tab mantener = rueda de metales y frascos (metal marcado + soltar =
  encender o apagar; frasco marcado + R o clic izq. = beber, como Red Dead Redemption 2); X soltar objetivo / cancelar lanzamiento; botón central fijar; rueda del ratón
  = cambiar de pareja, Acero y Hierro o Latón y Cinc (2026-12-23), y con Latón y Cinc a mano, apuntando, 1–4 = los
  cuatro empujones (S-ZI-06); G = ponerse o quitarse el uniforme junto a un guardia inconsciente, descansar en el
  refugio, hablar con quien te espera con un encargo y, mantenida, sentarte a pasar el tiempo; laterales = alias de Q y E.
- **S-UI-08 — Reasignar y accesibilidad (R42, R43).** Todas las acciones del jugador se reasignan, en teclado y en
  mando, con tecla principal y alternativa; se guarda en `user://controles.cfg` con tipos simples (nunca
  `get_var(true)`). Los avisos leen el `InputMap` en vivo y muestran el icono del último dispositivo. «Mantener o
  alternar» por verbo: correr, agacharse (alternar por defecto), apuntar, Foco, escuchar, rueda. Ventana de doble pulsación 0,3–0,8 s; ventana de contraataque ×1,0–×2,0; sensibilidad ×0,25–×4 por
  separado normal y apuntando; invertir Y por dispositivo.
- **S-UI-09 — Mando (propuesta; el director lo decide al probarlo con un mando).** RT/LT empujar/atraer (analógicos; se mantienen a la vez). LB mantener = apuntar. RB: en el aire Foco de travesía, en el suelo con Estaño escuchar; apuntando = moneda.
  A saltar; B agacharse (apuntando: cancelar); X cuerpo; Y golpe y, con icono, contraataque; L3 correr; R3 fijar. Cruceta arriba mantener =
  rueda (stick der. elige; frasco marcado + X = beber). Zona muerta 0,2 en sticks y 0,1 en
  gatillos.
- **S-UI-10 — Menú de las teclas (director 2026-12-10, rehecho 2026-12-31).** Arriba a la derecha, solo las teclas que
  hacen algo **en ese momento**. Seis sitios, siempre en el mismo orden: tu mano (clic), tu guardia (R), Acero (Q),
  Hierro (E), tus pies (Espacio: esquivar en pelea; ×2 en el aire, moneda) y lo que tienes delante (F, G). Cada fila dice qué pasaría y a
  qué («Empujar la farola», «Quitarle la porra»), con el símbolo y el color de lo que lo mueve: azul metal, rojo pelea,
  blanco cuerpo, dorado lo que pide pulsarse ya («¡Parar el golpe!», «¡Esquivar el golpe!», «Derribar sin ruido»).
  Pulsada, la tecla se llena de ese color. Clara tres segundos al cambiar; luego, más apagada. Lo que no sirve no sale:
  sin Hierro no hay E, y con un cuerpo a cuestas solo queda F. Se oculta en Opciones. `scripts/ui/controls_panel.gd`.
- **Libro de viajes (director 2026-12-31, hecho).** Tecla J; el juego espera. Página izquierda: el encargo en marcha,
  los que quedan por hacer (del más cercano al más lejano) y los hechos. Página derecha: quién lo pide y con qué
  palabras, lo que has oído, lo que te pidieron, en qué se convirtió (escrito a mano, en rojo, solo cuando ya te ha
  pasado) y lo que falta. Desde ahí se sigue un encargo, se repite uno hecho o se abre el mapa. La rueda mueve la página
  sobre la que está el ratón. `scripts/ui/journal.gd`.
- **S-UI-11 — Minimapa 3D, estilo Watch Dogs (director 2026-12-10).** Sustituido por el plano a tinta de S-UI-13.
- **S-UI-13 — Interfaz casi invisible, a pincel (director 2026-12-22, hecho).** Manda sobre todo este capítulo; lo que
  no menciona sigue como en S-UI-12.
  - **Regla:** nada fijo salvo el punto de mira y el plano. Cada cosa se pinta de un trazo cuando cambia o hace falta y
    luego se borra. Con la rueda abierta (Tab) se pinta todo otra vez. Ayudantes y colores: `scripts/ui/hud_style.gd`;
    texturas: `assets/paint/strokes`, `signs`, `washes` y `edges`, hechas con `tools/pintura/pintar.py`.
  - **Letra:** IM Fell English para títulos, zonas, objetivo y voces; Inter para números y textos pequeños.
  - **Arriba a la izquierda:** vida (en combate, herido o recién golpeado; el trozo perdido queda pálido un momento) y
    objetivo con su pista (9 s al cambiar). **Arriba en el centro:** nombre de la zona, la primera vez que entras.
  - **Abajo a la derecha:** un trazo con su signo por metal encendido; la cola roja del Peltre es lo que costará curarte.
  - **Heridas (2026-12-23):** el rojo en los bordes es solo daño. Cada golpe deja además un trazo rojo alrededor de la mira,
    hacia quien pegó; por debajo del 35 % de vida, los bordes laten con el corazón. `scripts/ui/hurt_hud.gd`. Ser
    descubierto es un pulso pálido, nunca rojo.
  - **Pareja de metales (2026-12-23):** al girar la rueda del ratón se pinta el nombre de la pareja y se borra. Con Latón y
    Cinc, apuntando, salen las cuatro acciones con su tecla, su precio y qué hará ese guardia. `scripts/ui/pair_hud.gd`.
  - **Metal apuntado:** un aro. Entero = el metal aguanta y te mueves tú; roto = está suelto y vuela él; con aspa = no se
    puede. Al empujar salen aros del metal y al tirar se cierran sobre él. Punta en el borde = metal a tu espalda.
  - **Detección:** un arco alrededor de la mira, de cara al guardia, que se llena desde el centro: blanco sospecha, ámbar
    casi seguro, rojo te ataca desde fuera de la pantalla. Quien te ataca a la vista lleva solo su trazo de vida. Como mucho cuatro
    arcos, primero el más peligroso; los vecinos se funden en uno (2026-12-23).
  - **Adónde ir (2026-12-23):** los encargos (S-JU-01) marcan su meta con un rombo dorado y los metros, sobre el propio
    sitio; fuera de la vista es una punta en el borde. La marca del robo solo se ve
    mientras se lee su objetivo.
  - **Sobre quién caes (2026-12-23):** un signo sobre el guardia al que F te lanzaría: rombo dorado, no se levantará; rombo
    pálido, te ve y solo caerá un momento; aspa, sabe defenderse.
  - **El anillo (2027-01-01, S-CO-02):** se cierra sobre el pecho del que golpea. Dorado: R; rojo: Espacio; azul: Q. Si el que
    ataca está fuera de la cámara, una flecha a la altura de tu cintura y su anillo sobre ti. Un rombo: F lo remata. Cuatro
    esquinas a pincel: el que tienes marcado.
  - **Al lanzar:** la marca en la mira dice qué hizo la moneda (roja, muerto; tinta, herido; tenue, rebotó). Bajo la mira, «E»
    con una moneda por cada una que volvería a tu mano y un aro por el objeto que lanzaste.
  - **Con un objeto a tu lado:** aro sobre quien lo recibiría y qué le haría («Lo abre», «Lo tumba», «Se apartará»…).
  - **Minimapa:** la maqueta de la ciudad en relieve, con la rosa de los ocho metales. Manda S-LU-09 en `14_LUTHADEL.md`.
    Encima, guardias con su cono, ruidos oídos con Estaño y objetivos en dorado, clavados al borde con su distancia.
- **S-UI-12 — HUD «mínimo diegético» (director 2026-12-10, hecho).** Manda sobre lo anterior de este capítulo; donde
  difiera, manda S-UI-13.
  - **Línea visual:** casi nada fijo; sin cajas; texto con sombra fina; una fuente (Inter Medium, OFL, también fuente
    por defecto del proyecto); mayúsculas solo al inicio. Paleta con significado: blanco cálido = interfaz, azul =
    solo metal, ámbar = solo peligro, rojo = solo combate y daño, dorado = lo que cambia con Shift.
    `scripts/ui/hud_style.gd`.
  - **Quitado:** la tira de abajo a la izquierda (Acero/Hierro/Visión/Foco/Monedas), la velocidad en m/s, el rótulo
    FOCO, el aviso «F · …» en el centro (lo da el panel), las líneas de frascos y de metal elegido.
  - **Panel de teclas (S-UI-10):** solo las filas útiles ahora que difieren de lo básico (2–5), sin caja, alineadas a
    la derecha; brillan 4 s y se atenúan. Perfil: icono de pasos arriba a la derecha, dorado con ondas al correr.
  - **Metales:** abajo a la derecha, una barra fina con su glifo por metal finito encendido; se desvanece a los 3 s si
    no cambia (el Peltre se queda mientras curarse cueste). La cola roja = lo que costará curarte. Los frascos solo en
    la rueda. Monedas: número con glifo, solo al cambiar o al apuntar; ámbar con 3 o menos.
  - **Vida:** sin barra; bordes rojizos según el daño, pulso al límite.
  - **Caída:** anillo alrededor de la retícula que se cierra al acercarse el impacto (ámbar duele, rojo mucho, rojo
    pulsante mata); puntos interiores si el Peltre absorberá parte. Sin texto.
  - **Marcadores de metal:** solo forma y color (rombo; flecha bajo él: hacia abajo = te mueves tú, hacia arriba =
    vuela el metal; gris = lejos; tachado = tapado). Sin letras. Retícula: un punto siempre, azul con metal listo.
  - **Mensajes:** una línea discreta abajo al centro. Zona: mismo sitio y momento, fuente y paleta nuevas.
  - **Minimapa:** redondo, sin marco, se funde en el borde. Manda S-LU-09 en `14_LUTHADEL.md`.
  - **Rueda (director 2026-12-24, hecho):** la rosa del mapa de Luthadel. Cada metal lleva su símbolo de los libros, está en la dirección de su puerta (Estaño arriba, Acero arriba a la izquierda) y tiene el color de su pareja: azul, naranja, magenta o verde (`TINTS` en `hud_style.gd`). Sustituye a lo que sigue.
  - **Rueda anterior:** misma estructura con glifos, anillos finos y frascos como glifo + número (el nombre al marcarlos).
  - **Detección:** misma lógica TLOU2, arcos más finos y paleta nueva.
  - **Depuración:** coordenadas ocultas; el panel de rendimiento (F3) pasa arriba a la izquierda.
  - Desaturar con el daño: hecho (2026-12-11) sin leer la pantalla, con el ajuste de saturación del entorno, que va
    en el pase de tonemap que ya existe. Por debajo del 60 % de vida baja hasta el 35 % de saturación a 0 de vida.
  - Glifos definitivos de cada metal: hechos en S-UI-13.

Estado (2026-12-09, regresión 19/19): **hecho** de S-UI-07 — Ctrl nunca aviva; Ctrl en el suelo con Estaño escucha,
si no es el Foco (el modo se fija al pulsar); la rueda enciende y apaga el metal marcado y Acero/Hierro encendidos
son la Visión; V, R y F sin tecla por defecto. **Pendiente:** E-3 (apuntar con clic der., moneda con clic izq.),
contraataque en R, golpe, tecla del cuerpo (F), frascos en la rueda, S-UI-08 (reasignar, mantener/alternar) y
S-UI-09 (mando).
Estado (2026-12-10): E-3, contraataque, golpe, cuerpo y frascos hechos. **S-UI-08 hecho en teclado y ratón:** Opciones →
TECLAS reasigna 18 acciones (clic y pulsa; Esc cancela; «Teclas por defecto»), guardado en `user://controles.cfg`
como `k:<código>` / `m:<botón>`; alternar para correr, agacharse (activo por defecto), apuntar, Foco/escuchar y
rueda; ventana del doble Espacio 0,3–0,8 s; contraataque ×1–×2; sensibilidad al
apuntar ×0,25–×4; el panel de controles lee la tecla asignada. Pendiente: tecla alternativa (hoy una tecla guardada
sustituye a todas las de la acción), mando (S-UI-09) e invertir Y por dispositivo.
