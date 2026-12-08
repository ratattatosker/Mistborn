# Gravedad y números de los poderes: investigación y cambios (2026-12-08)

> **Actualización 2 (mismo día, director):** `docs/MOVIMIENTO_DINAMICO_2026-12-08.md` borra el tope de 15 m/s de Espacio, quita avivar el Estaño (quemar = bruma ×0,07) y deja la gravedad del vuelo completa siempre.
>
> **Actualización (mismo día, director):** `docs/MENOS_FLOTACION_MONEDA_DISPARO_2026-12-08.md` cambia el salto
> (1,80 m, caída ×2), la gravedad del vuelo (completa también al subir sin metal) y la moneda (disparo instantáneo).
> Las cifras de salto y salto con moneda de abajo son las de antes de ese cambio.

Responde a dos preguntas del director: ¿hay suficiente gravedad? ¿Los números de todos los poderes serán
divertidos? Sigue a `docs/AUDITORIA_NUMEROS_2026-12-08.md`, que tiene las medidas de partida.

## Respuesta corta

- **Gravedad en el suelo: la cantidad es suficiente; fallaba la forma.**
  - Son 15 m/s² (1,53 g), el mismo valor que la plantilla de tercera persona de Unity.
  - El salto caía igual de despacio que subía, y la literatura de *game feel* dice que eso flota.
  - Ahora baja ×1,5 desde la cima hasta la altura de despegue. La altura del salto (2,06 m) no cambia.
- **Gravedad en vuelo: la subida estaba bien; la bajada flotaba.**
  - Al subir sin metal, 9 m/s² (×0,60): casi la gravedad terrestre, buena para leer el arco.
  - Al caer sin metal, ahora gravedad completa (15 m/s²). Las «gracias» cortas de cadena de Acero (0,55 s) y de
    soltar Hierro (0,5 s) siguen con la gravedad de vuelo, así las cadenas conservan su arco.
- **Números de los poderes:**
  - **Acero y Hierro:** bien. La excepción era el salto con moneda: imposible de dosificar. Ahora crece de forma lineal.
  - **Peltre:** bien, sin cambios.
  - **Estaño:** anulaba la bruma canónica. Ahora quemarlo la aclara y avivarlo la despeja.
- **«Divertido» no se puede medir sin personas.** Estos cambios acercan los números a lo que la literatura asocia
  con un buen control. La prueba de verdad es jugarlo.

## Qué dice la investigación

| Hallazgo | Fuente | Qué se ha hecho |
|---|---|---|
| Caer más rápido de lo que se sube: Psychonauts 2 multiplica la gravedad ×1,5 al caer (lanzamiento rápido, cima algo flotante, caída seca) | [Double Fine](https://www.doublefine.com/news/devin-article-raz-jump) | Salto normal: caída ×1,5 |
| Mario triplica la gravedad en la cima | Swink, *Game Feel*, citado en [este resumen](https://traversingvirtual.blogspot.com/2024/07/designing-platformer-player-controls.html) | Apoya la asimetría |
| Celeste: media gravedad en la cima mientras se mantiene el salto, «sutil» | [Maddy Thorson](https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html), [GameSpot](https://www.gamespot.com/articles/celeste-dev-explains-how-they-made-their-game-feel/1100-6474775/) | No hecho: Espacio mantenido ya es «Empujar abajo» |
| Caída de 1,5× a 2× la subida (una sola fuente, un blog) | [Game Developer](https://gamedeveloper.com/design/platformer-controls-how-to-avoid-limpness-and-rigidity-feelings) | 1,5 en el salto; 1,67 en vuelo (15 / 9) |
| Subir la gravedad sin más baja la altura y estropea el arco | [Double Fine](https://www.doublefine.com/news/devin-article-raz-jump) | No se toca la subida ni la altura |
| Gravedad 15 m/s² en la plantilla de tercera persona de Unity | copia del script en [GitHub Gist](https://gist.github.com/bzgeb/715653b15b143a243a7992c5f4d6c5b1) | La gravedad base se queda en 15 |
| La precisión humana al cronometrar es proporcional al intervalo: coeficiente de variación de 0,10 a 0,14 | [Wearden 1991](https://www.keele.ac.uk/media/keeleuniversity/facnatsci/schpsych/weardenpublications/wearden1991.pdf), [PMC3019300](https://pmc.ncbi.nlm.nih.gov/articles/PMC3019300), [PMC2685820](https://pmc.ncbi.nlm.nih.gov/articles/PMC2685820) | Salto con moneda lineal (ver abajo) |
| Salto variable: la altura crece con el tiempo pulsado y tiene una duración máxima | [Unity Character Controller](https://docs.unity3d.com/Packages/com.unity.charactercontroller@1.2/manual/jumping.html) | Tope de velocidad de subida al pulsar |
| Insomniac (Spider-Man): «no queríamos frenar el impulso del jugador» | [GDC Vault 2019](https://gdcvault.com/play/1026422/Concrete-Jungle-Gym-Building-Traversal), [GDC Vault 2024](https://gdcvault.com/play/1034327/Higher-Faster-Farther-Evolving-Traversal) | Q sobre un ancla sigue sin tope: es el cañón |
| Un sentido sin coste y siempre mejor se deja siempre encendido (el problema del modo detective) | Biblia, R17 | Estaño: quemar aclara, avivar despeja |

### Por qué el salto con moneda tenía que ser lineal

- **El problema:** si la altura crece con el cuadrado del tiempo pulsado, el error relativo de altura es el
  doble que el de tiempo: entre el 20 y el 28 %. Si crece de forma lineal, es el mismo que el de tiempo: del 10 al 14 %.
- **Antes:** entre 0,5 y 0,7 s de pulsación la altura subía 79 m por cada segundo de más. Una décima de segundo
  eran 8 m, casi tres pisos, y el error humano típico a esa duración es de unos 0,08 s.
- **Ahora:** son 15 m por segundo de más; una décima son 1,5 m.

## Cambios

| Qué | Antes | Ahora | Cómo volver atrás |
|---|---|---|---|
| Salto normal, bajada | 15 m/s² | 22,5 m/s² (×1,5) desde la cima hasta la altura de despegue | `jump_fall_gravity_scale` = 1.0 (`player_controller.gd`) |
| Caer en vuelo sin metal | 9 m/s² | 15 m/s². Las gracias de cadena (Acero) y de soltar Hierro siguen con 9 | Opciones → «Caída rápida en vuelo» |
| Espacio mantenido (salto con moneda, Empujar abajo) | sin tope propio (solo el tope general de 26–34 m/s) | sube como mucho a 15 m/s; desde ahí el empuje solo mantiene la velocidad. Frenar al caer no cambia | `space_push_max_rise_speed` = 34 (`steel_controller.gd`) |
| Estaño quemando, bruma | ×0,07 (visibilidad ≈ 640 m) | ×0,35 (≈ 130 m; sin Estaño ≈ 45 m) | `mist_density_burning` = 0.07 (`tin_controller.gd`) |
| Estaño avivando, bruma | ×0,07 | ×0,07, sin cambios | — |

**Sin cambios:**
- la gravedad base (15);
- la gravedad de vuelo al subir (×0,60);
- Q sobre un ancla;
- Hierro;
- Peltre;
- el daño por caída.

**Opciones guardadas:** su versión pasa a 23. Quien tuviera guardada la «Caída rápida en vuelo» desactivada (era una
prueba opcional) la recibe activada una vez.

## Medidas antes y después

Medido con la sonda (`godot --headless --path . res://tests/feel_metrics_probe.tscn`; el «antes» con `-- --legacy`).

### Salto

| Salto | Antes | Ahora |
|---|---|---|
| Normal | 2,06 m · sube 0,52 s · baja 0,53 s · 1,05 s en el aire · aterriza a 7,5 m/s | 2,06 m · sube 0,52 s · baja 0,45 s · 0,97 s · aterriza a 9,4 m/s |
| Con Peltre | 4,25 m · baja 0,77 s · 1,52 s · 11,0 m/s | 4,25 m · baja 0,63 s · 1,38 s · 13,5 m/s |

Los dos aterrizajes siguen por debajo del tropiezo (13 m/s) y del daño (19 m/s sin Peltre, 40 con él).

### Salto con moneda

| Espacio pulsado | Antes: altura · tiempo en el aire | Ahora: altura · tiempo en el aire |
|---|---|---|
| toque | 2,7 m · 1,5 s | 2,75 m · 1,4 s |
| 0,2 s | 6,2 m · 2,4 s | 6,2 m · 2,2 s |
| 0,3 s | 11,6 m · 3,4 s | 11,6 m · 3,1 s |
| 0,5 s | 25,6 m · 5,1 s | 17,6 m · 3,8 s |
| 0,7 s | 41,4 m · 6,5 s | 20,6 m · 4,1 s |
| 1,0 s | 62,7 m · 8,0 s | 25,1 m · 4,6 s |
| 1,5 s | 78,5 m · 9,0 s | 32,8 m · 5,4 s |
| 2,0 s | 81,4 m · 9,2 s | 40,2 m · 6,1 s |

- **Hasta 0,3 s no cambia nada:** ahí está el uso más común, subir a un tejado.
- **Desde 0,5 s, cada segundo más da unos 15 m.**
- **Para subir muy alto y rápido**, Q sobre un ancla en los pies sigue dando 56 m en 2,5 s (10 m en 0,77 s).

### Estaño

| Estado | Bruma | Visibilidad aproximada |
|---|---|---|
| Sin Estaño | ×1 | 45 m |
| Quemando | ×0,35 | 130 m; contornos de personas a 75 m |
| Avivando | ×0,07 | 640 m; contornos a 110 m |

La visibilidad es la estimación de `mist_volume.gd` (contraste del 5 %).

### Prueba cronometrada del tutorial (bot)

- Antes: 26,8 s (plata). Ahora: 24,3 s (plata), porque se cae antes. El oro sigue en 22 s (decisión n.º 10).

## Pruebas

- **Nueva:** `tests/gravity_numbers_playtest.tscn`, 6 casos, en la regresión.
  - GN1: el salto mide unos 2 m y baja más rápido de lo que sube.
  - GN2: una caída sin salto usa la gravedad normal; el daño por caída no cambia.
  - GN3: la caída extra del salto solo actúa por encima de la altura de despegue.
  - GN4: la altura del salto con moneda crece de forma lineal con la pulsación.
  - GN5: en vuelo, caer sin metal usa la gravedad completa; con la opción desactivada, ×0,60.
  - GN6: quemar Estaño aclara la bruma; avivarlo la despeja.
- **Ajustadas a los nuevos valores del Estaño:**
  - `pass25_feedback_playtest`: P25_18 y P25_19.
  - `pass20_systems_playtest`: TIN03;
  - `pass20_city_playtest`: `tin_burning_clears_mist` pasa a `tin_burning_thins_mist_flaring_clears_it`.
- **Corregido al pasar la regresión:** la caída rápida en vuelo quitaba la gracia de 0,5 s tras soltar Hierro
  (`ALLOMANCY_IRON_FALL_ASSIST` en Player Core). Las gracias de Acero y Hierro cuentan ahora como metal actuando.

**Regresión:** 19 suites, 0 fallos (Godot 4.7.2, headless).

## Lo que no se ha comprobado

- **Nadie lo ha jugado.** Las cifras siguen a la literatura, pero «divertido» se decide jugando.
- **Media gravedad en la cima (Celeste):** no hecha, porque chocaría con «Empujar abajo» (Espacio mantenido).
- **Estaño:** revierte lo que pidió el beta tester en Pass 25 (quemar = bruma despejada). Se ha hecho por la
  dirección de bruma canónica; la línea para volver atrás está en la tabla de cambios.
