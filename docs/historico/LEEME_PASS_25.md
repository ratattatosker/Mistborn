# PRIMERO — Alomancia dinámica: golpes, arcos y rebotes (2026-12-08)

- **Acero (Q):** cada empujón empieza con un golpe de velocidad y se agota en 0,8 s. Con Q mantenida en el aire, el siguiente metal se engancha cuando empiezas a caer: subes, caes y te relanzas.
- **Hierro (E):** te lleva al ancla en ~1,2–1,4 s, sin el vaivén de antes.
- **Salto con moneda:** un golpe hacia arriba. Mantener sube más (tope ~19 m) pero ya no es un jetpack; soltar pronto te deja más bajo.
- **Espacio×2 en el aire = rebote.** Justo antes de un golpe que duele, frena la caída (aterrizaje con moneda).
- **Estaño:** Ctrl ya no lo aviva. Quemarlo da lo que daba avivarlo: bruma despejada, siluetas a 110 m, oído ×2,4.
- **Vuelo:** gravedad completa siempre. Mantener Espacio tras un salto ya no empuja el metal de debajo.
- **Tutorial:** cadena con un tejado de aterrizaje más grande; lo de detrás, 25 m más lejos.
- Detalle, medidas y cómo volver atrás: `docs/MOVIMIENTO_DINAMICO_2026-12-08.md`.

---

# PRIMERO — Menos flotación y moneda como disparo (2026-12-08)

- **Moneda (Espacio×2) = disparo:** llega al suelo al instante y te empuja (o te frena) en el momento. Desaparece al soltar. Sin suelo a 35 m, no sale.
- **Salto con moneda:** sale disparado al instante. Andando o corriendo lleva siempre la misma velocidad horizontal (7 m/s) hacia donde pulses.
- **Salto normal:** 1,80 m (algo menos que el cuerpo) y cae más rápido.
- **Aterrizar no patina:** te paras en un paso o dos.
- **Vuelo:** sin metal actuando, gravedad completa también al subir (Opciones → «Vuelo sin flotar»).
- Detalle y cómo volver atrás: `docs/MENOS_FLOTACION_MONEDA_DISPARO_2026-12-08.md`.

---

# PRIMERO — Gravedad y números (2026-12-08)

- **El salto cae más rápido de lo que sube.**
- **En vuelo, si caes sin metal, caes con la gravedad completa.**
- **Salto con moneda más fácil de dosificar:** hasta 0,3 s de Espacio, igual que antes; después, unos 15 m más por cada segundo pulsado.
- **Estaño:** quemarlo aclara la bruma (de ~45 a ~130 m); avivarlo la despeja.
- Por qué, fuentes y medidas: `docs/INVESTIGACION_GRAVEDAD_2026-12-08.md`.

---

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
- **Pass 23 (biblia, ejecutado en Godot 4.7.2, 12 suites sin fallos):** para subir ya no hay que mirar arriba. Espacio mantenido en el aire empuja el metal de debajo (o una moneda). Saltar y mantener = salto con moneda. Ya no se usa el doble Espacio (Pass 25 lo revierte: la moneda vuelve a ser Espacio×2). Ver `docs/PASS_23_BIBLIA_ACERO_HIERRO.md`.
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

Builds anteriores (Pass 04 a Pass 21): `docs/historico/LEEME_PASADAS_04_A_21.md`.
