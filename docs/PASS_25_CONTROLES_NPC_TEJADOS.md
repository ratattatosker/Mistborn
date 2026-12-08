# Pass 25 — Controles, NPC y tejados (decisiones del director, 2026-12-08)

Ejecutado en Godot 4.7.2. Sin probar con una persona. Captura de las chimeneas: `docs/capturas/pass25_tejados_chimeneas.jpg`.

> Ampliado por `docs/PASS_25_FEEDBACK_BETA.md` (física, caídas, agarre a pared, Estaño y moneda). Los controles de aquí siguen igual. Las medidas de abajo son de antes de ese ajuste de física.

## Qué cambia
1. **Agacharse va en C** (antes Z). La Z queda libre.
2. **La capa de bruma es solo visual.** Se retiró el freno de capa (Z mantenida en el aire), su indicador en el HUD y su efecto en el anillo de aterrizaje y en el aviso IMPACTO.
3. **Una moneda solo sale con Espacio×2.** Una pulsación o Espacio mantenido en el aire nunca sueltan moneda.
   - Espacio mantenido en el aire = Empujar abajo, **solo** si hay un metal anclado debajo.
   - Salto y segunda pulsación (en 0,42 s) = salto con moneda; mantener la segunda empuja la moneda.
   - Espacio×2 cayendo = moneda que frena mientras mantienes. Ojo: la moneda frena cuando toca algo; muy alto sobre el suelo tarda en hacerlo.
4. **Aterrizaje con moneda** (sustituye a la Z con Peltre de Pass 24).
   - Espacio×2 cuya segunda pulsación cae en los últimos 0,35 s antes de un aterrizaje que dolería.
   - La caída se corta a 5 m/s; ese aterrizaje no hace daño, no gasta Peltre y no hace tropezar, con o sin Peltre.
   - Golpe metálico agudo, temblor y micro-pausa; aviso «ATERRIZAJE CON MONEDA».
   - El círculo que se cierra sobre el anillo se pone blanco dentro de la ventana.
   - Sin Peltre ni moneda a tiempo, la caída hace el daño de siempre; con Peltre, el Peltre amortigua como antes.
5. **Salto cargado**: C mantenida en el suelo con Peltre ardiendo, luego Espacio.
6. **NPC**: todos usan `character.glb` (ya lo hacían si está instalado). Ahora el tipo de NPC es un filtro de color multiplicado sobre los materiales del modelo:
   - guardia (0,88 · 0,42 · 0,36), skaa (0,80 · 0,72 · 0,62), mensajero (0,62 · 0,68 · 0,84);
   - una copia teñida por material y tipo, compartida por todos los NPC de ese tipo;
   - sin el GLB se sigue usando el cuerpo de repuesto con sus colores de antes;
   - no se añadieron piezas; los guardias conservan casco, porra y farol de Pass 21.
7. **Tejados a saltitos sin metales** (los metales se agotan):
   - vecinos de una hilera: como mucho una planta de diferencia y el mismo tipo de tejado;
   - escalón > 2,3 m: chimenea medianera en el tejado bajo (cada salto ≤ 2,1 m medido).
8. **Corregidos tres fallos de colisión de los tejados a dos aguas** (venían de Pass 18):
   - las losas estaban inclinadas al revés (una V): te hundías en el tejado hasta el desván. Igual en el tejado del Cantón;
   - el alero de 0,4 m tenía colisión y hacía de techo sobre el tejado vecino: ya no (sigue dibujado);
   - los triángulos de los hastiales no tenían colisión (no había pared a la que agarrarse) y el caballete era un filo que el agarre leía como 59°: ahora hay pared triangular y una cumbrera plana de 0,5 m por la que se puede andar.

## Resultados (Godot 4.7.2)
16 suites, 279 casos, 0 fallos, ningún error de script:
- Ciudad a saltitos (nueva) 3/3 · Biblia Acero/Hierro 12/12 · Biblia Peltre/Estaño 7/7 · Tutorial 14/14 · Pass 22 32/32 · Player Core 46/46 · Traversal Feel 22/22;
- Pass 17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 56/56 y 14/14 · Pass 21 22/22 y 6/6.

Medidas:
- Aterrizaje con moneda: impacto de 17,3 m/s, daño 38,3 sin moneda → 0 (llega a 8,9 m/s); con Peltre, 28,6 m/s: 9,8 → 0 sin gasto. Una sola pulsación: no hay moneda y hace 38,2 de daño. Espacio×2 muy pronto: solo frena (1 moneda, sin parry).
- Salto con moneda desde el suelo: 11,4 m frente a 1,26 m del salto normal sin Peltre.
- C mantenida en el aire: misma velocidad de caída que sin ella (−28,0 m/s tras 1 s).
- Ciudad: 1 583 uniones entre tejados, 1 138 con chimenea, escalón máximo entre vecinos 4,2 m, mayor salto necesario 2,1 m. Bot sin metales: 8/8 uniones subidas y bajadas sin daño.

Pruebas cambiadas: B4–B6, B9, B11 (`bible_steel_iron`), T1–T4 (`bible_pewter_tin`), bot del tutorial (salto con moneda y frenado con Espacio×2). Nuevas: `tests/city_small_jumps_playtest.tscn`, captura `tests/roof_steps_screenshot_probe.tscn`.

## Riesgos y qué probar a mano
- Ventana de 0,35 s del aterrizaje con moneda y ventana de 0,42 s del doble toque: ¿cómodas con teclado?
- 1 138 chimeneas nuevas (malla de detalle + caja de colisión cada una): FPS en la HD 620 sin medir (F9).
- Tejados más uniformes por hilera: menos variedad de alturas. Las torres y fortalezas no cambian.
- Sin ver: el filtro de color sobre el GLB real (no está en el repositorio; la prueba usa una malla de prueba).
- Frenar con Espacio×2 desde muy alto: la moneda tarda en tocar el suelo y al principio apenas frena.
