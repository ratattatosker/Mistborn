Este historial acaba el 2026-12-23. Desde entonces, lo que cambia y por qué está en `docs/INVESTIGACION/00_DECISIONES.md` y en el historial de git.

## 2026-12-08 — Alomancia dinámica: golpes, arcos y rebotes, a petición del director (ejecutado en Godot 4.7.2)
- Detalle, referencias, medidas antes/después y cómo volver atrás: `docs/MOVIMIENTO_DINAMICO_2026-12-08.md`. Manda sobre la biblia en Acero, Hierro, moneda, vuelo y Estaño (petición 4 del director).
- Acero (Q): golpe al empezar (15 m/s × alcance, anula lo que llevabas en contra, tope 30 m/s), empuje del 70 % 0,25 s que se apaga a 0,8 s; luego se agota. Q mantenida en el aire engancha el siguiente metal al empezar a caer (`held_rearm_max_rise_speed`). En el aire, sobre metales que te rodean por debajo (trípode), el golpe va recto arriba y te equilibras arriba.
- Hierro (E): golpe de 12 m/s × alcance y llegada a 26 m/s frenando lo justo; la deriva lateral se apaga. A 31,6 m: 3,6 → 1,42 s, sin vaivén.
- Salto con moneda: golpe de 21 m/s × alcance; mantener = apoyo del 70 % de g que se apaga en 1 s; soltar subiendo = gravedad ×2 hasta la cima. Tope ~19 m (antes crecía sin límite con el tiempo). Espacio×2 en el aire = rebote de 15 m/s × alcance; en la ventana de aterrizaje, freno a 5 m/s.
- Vuelo con gravedad completa (`flight_gravity_scale` 1,0). «Empujar abajo» implícito apagado (`implicit_push_below`). Opción «Vuelo sin flotar» retirada del menú.
- Estaño: Ctrl ya no aviva; quemar = bruma ×0,07, siluetas 110 m, oído ×2,4.
- Vista previa del arco con el mismo modelo (`trajectory_model.gd`).
- Tutorial: tejado de la cadena 50 × 24 m, todo lo de detrás desplazado 25 m, textos nuevos de cadena, moneda y caídas. Bot: 14/14, prueba cronometrada 17,9 s (oro).
- Esquema clásico de teclas (solo pruebas): la moneda usa el mismo golpe y apoyo.
- Pruebas: `gravity_numbers_playtest` 11/11 reescrita (GN4, GN6, GN7, GN10); B3 activa `implicit_push_below`; sonda de sensaciones con Q por tiempo de pulsación y ritmo de rebotes. Ajustadas al modelo nuevo: F2 (`pass22`, distancia máxima activa desde 33 m), la moneda de `player_core` (apoyo frente a caída libre, sin exigir que la velocidad suba) y la bruma de `pass20_city`.

## 2026-12-08 — Menos flotación y moneda como disparo, a petición del director (ejecutado en Godot 4.7.2)
- Detalle, medidas antes/después y cómo volver atrás: `docs/MENOS_FLOTACION_MONEDA_DISPARO_2026-12-08.md`.
- Moneda (Espacio×2): disparo instantáneo. Un rayo de 35 m la deja en el suelo ese mismo fotograma; la fuerza actúa al momento (frenar empieza en 0,1 s). Sin suelo a 35 m no sale. Desaparece 0,6 s después de soltar.
- Salto con moneda tras un salto normal: lanza al instante a 12 m/s y lleva 7 m/s horizontales fijos en la dirección de WASD (andando o corriendo; sin WASD, recto).
- Vuelo: sin metal actuando, gravedad completa también al subir. La opción pasa a llamarse «Vuelo sin flotar».
- Salto normal: 2,06 → 1,80 m; cae ×2 (antes ×1,5).
- Aterrizaje: como mucho 5,5 m/s (o tu carrera si pulsas una dirección). A 25 m/s: patina 0,71 m (antes 18,1).
- Vista previa del arco con la misma gravedad tras el empuje. Textos del tutorial: «dispara una moneda».
- Pruebas: `gravity_numbers_playtest` 11/11; ajustadas P25_01, P25_15 y GN1.

## 2026-12-08 — Gravedad y números, tras investigar (ejecutado en Godot 4.7.2)
- Investigación y medidas antes/después: `docs/INVESTIGACION_GRAVEDAD_2026-12-08.md`.
- Salto normal: sube igual (2,06 m en 0,52 s) y baja ×1,5 hasta la altura de despegue (0,53 → 0,45 s). Las caídas largas no cambian.
- Vuelo: al caer sin metal, gravedad completa de serie (la opción «Caída rápida en vuelo» ya existía). Las gracias de cadena de Acero y de soltar Hierro siguen con la gravedad de vuelo. Opciones guardadas: versión 23.
- Espacio mantenido (salto con moneda, Empujar abajo): sube como mucho a 15 m/s; la altura crece unos 15 m por segundo pulsado (0,7 s: de 41,4 a 20,6 m). Hasta 0,3 s, igual que antes. Q no cambia.
- Estaño: quemar = bruma ×0,35 (≈ 130 m de visibilidad), avivar = ×0,07 (≈ 640 m).
- Sonda: `-- --legacy` mide los números de antes.
- Pruebas nuevas `tests/gravity_numbers_playtest.tscn` 6/6. Ajustadas al nuevo Estaño: P25_18, P25_19, TIN03 y la de la bruma de `pass20_city_playtest`.

## 2026-12-08 — Auditoría y lo que se pudo hacer ya (ejecutado en Godot 4.7.2)
- Auditoría completa: `docs/AUDITORIA_2026-12-08.md`, con las correcciones del director. Números medidos de Acero, Hierro, Peltre y Estaño: `docs/AUDITORIA_NUMEROS_2026-12-08.md`, con la sonda `tests/feel_metrics_probe.tscn`.
- Personaje: `character.glb` (rama `Character`, `character.zip`) instalado en `assets/characters/`. La regresión pasa con él.
- Acero y Hierro sobre la armadura de los guardias (S-AC-07):
  - el guardia pesa 70 kg y tú 75 kg, así que empujarle lo lanza y lo derriba, y tirar de él lo arrastra hasta ti;
  - si está contra una pared, sales despedido tú;
  - se apunta con la retícula; la intención de vuelo nunca lo elige.
- Guardias: ya no pisan un borde (el del muelle a veces caía al canal; era la prueba «inestable» `pass21_city_guards`). La patrulla del muelle va por z = 180, sin obstáculos.
- HUD:
  - aviso IMPACTO solo en los últimos 1,5 s (2,5 s si es mortal), y su frase larga solo las tres primeras veces;
  - textos inferiores más grandes y con más contraste;
  - ficha F1 en tres bloques, con las teclas de desarrollo aparte.
- Opción «Caída rápida en vuelo» (desactivada de serie; activada de serie desde la investigación de gravedad): al caer sin metal, gravedad completa. Salto con moneda de 0,7 s: 5,85 s en el aire en vez de 6,48.
- Título de la ventana «Mistborn», puesto al arrancar (`config/name` no cambia, para no perder `user://`).
- Integración continua: `.github/workflows/regression.yml` ejecuta `tools/run_regression.sh` en cada push.
- Pruebas nuevas `tests/guard_metal_playtest.tscn` 5/5.

## 2026-12-08 — Pass 25: opinión del beta tester sobre la build Pass 20 (ejecutado en Godot 4.7.2)
- Ya estaba hecho antes: el Reflejo de Peltre gasta Peltre de la reserva en vez de dejarte morir (Pass 22); WASD inclina el salto con moneda (Pass 23).
- Física más pesada y más fuerte:
  - gravedad de 9,81 a 15 m/s²; en vuelo alomántico, de 5,7 a 9,0 m/s²;
  - salto de 1,19 a 2,06 m; fuerza alomántica ×1,86.
- Caídas:
  - sin daño hasta ~12,5 m sin Peltre (antes 8,8 m);
  - 4 de daño por m/s de más (antes 9);
  - con la reserva de Peltre vacía, mata desde ~82 m (antes 42 m).
- Agarre a pared en el aire: resbalas despacio, Espacio salta (otra vez = salto con moneda), C suelta.
- Estaño: quemar despeja la bruma (×0,07) y marca a la gente hasta 75 m, también a la vista con un contorno azul. Avivar solo llega más lejos (110 m).
- Moneda: sale a 18 m/s contra el empuje (abajo, y atrás si inclinas). De 25 m al suelo en 0,38 s (antes 0,62 s).
- Tutorial: pista de ACERO «mantén {Q} un instante», porque medio segundo ahora sube ~27 m.
- Pruebas nuevas `tests/pass25_feedback_playtest.tscn` 20/20. Regresión: 15 suites, 299 casos, 0 fallos, sin errores de script.
- Detalle: `docs/PASS_25_FEEDBACK_BETA.md`.

## 2026-12-08 — Pass 25: controles, NPC y tejados (decisiones del director, ejecutado en Godot 4.7.2)
- Agacharse en C. La capa de bruma es solo visual: freno de capa retirado.
- La moneda solo sale con Espacio×2 (salto con moneda, frenado). Espacio mantenido en el aire solo empuja un metal anclado debajo.
- Aterrizaje con moneda: Espacio×2 justo antes de un aterrizaje que dolería = sin daño, sin coste, sin tropiezo (sustituye a la Z con Peltre).
- Salto cargado con C + Peltre.
- NPC: `character.glb` con un filtro de color por tipo (guardia, skaa, mensajero).
- Tejados a saltitos sin metales: vecinos con ≤ 1 planta de diferencia y mismo tejado; chimenea medianera si el escalón supera 2,3 m.
- Corregidas las colisiones de los tejados a dos aguas (estaban invertidas, el alero hacía de techo, sin pared en los hastiales, caballete afilado).
- 16 suites, 279 casos, 0 fallos. Detalle: `docs/PASS_25_CONTROLES_NPC_TEJADOS.md`.

## 2026-12-08 — Pass 24: biblia Peltre y Estaño (ejecutado en Godot 4.7.2)
- S-PE-03 aterrizaje a tiempo:
  - Z al tocar suelo (ventana de 0,30 s, bloqueo de 0,6 s contra machacar);
  - con Peltre: heroico, sin daño ni coste; sin Peltre: +8 m/s de margen y sin tropiezo;
  - círculo de tiempo sobre el anillo de aterrizaje, blanco dentro de la ventana.
- S-PE-01 salto cargado: Z mantenida en el suelo con Peltre ardiendo, hasta ×1,45 (2,6 → 5,4 m), cuesta 1,2 de fatiga; arco de carga en pantalla.
- S-PE-02:
  - barra de fatiga en la línea del Peltre, con marcas de arrastre y de daño;
  - durante el arrastre, un aterrizaje normal puede hacerte tropezar (umbral de 7 a 4,5 m/s);
  - visión borrosa y sin color, y viñeta que late.
- S-ES-03/04 aturdimiento del Estaño:
  - farol de frente avivando: cegado 1,6 s;
  - ruido fuerte cerca: oídos pitando 1–1,8 s (avivar es más vulnerable), con oído ×0,2, sin siluetas, imagen doble y `tin_ring.wav`;
  - inmunidad de 3 s; tus propios sonidos no cuentan.
- Pruebas nuevas `tests/bible_pewter_tin_playtest.tscn` 7/7. Regresión: 15 suites, 276 casos, 0 fallos, sin errores de script.
- Capturas: `docs/capturas/pass24_peltre_estano_capturas.jpg`.
- Pendiente: combate (S-PE-04, S-AC-07), cargar cuerpos y enemigos que aturden a propósito.
- Detalle: `docs/PASS_24_BIBLIA_PELTRE_ESTANO.md`.

## 2026-12-08 — Pass 23 parte 4: ejecutado en Godot 4.7.2
- Primera ejecución real de Pass 23. Resultado: 12 suites, 269 casos, 0 fallos y ningún error de script:
  - Biblia 12/12 · Tutorial 14/14 · Pass 22 32/32 · Player Core 46/46 · Traversal Feel 22/22;
  - Pass 17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 56/56 y 14/14 · Pass 21 22/22 y 6/6.
- Corregido:
  - error de script en `occluder_fader.gd` (`intersects_segment` no devuelve bool);
  - el bot de la prueba cronometrada usaba el doble Espacio;
  - el indicador de la capa quedaba encendido en el suelo;
  - el aviso IMPACTO y el anillo de aterrizaje ignoraban el freno de capa;
  - las motas de bruma no se veían (ahora nacen por delante de la cámara; puntos difusos; CPUParticles3D).
- Cámara al hombro con Foco: de 2,4 a 3,3 m; hombro de 0,75 a 0,9 m.
- HUD: la bolsa de monedas va al final de la fila de poderes; la tarjeta F1 cabe en pantalla.
- Pruebas nuevas:
  - B11: la capa cuenta en la predicción y se apaga al aterrizar;
  - B12: las motas nacen por delante.
- Sonda de capturas nueva: `tests/bible_screenshot_probe.tscn` → `docs/capturas/pass23_biblia_capturas.jpg`.
- Sin ver: poses, capa e inclinación del GLB (no está en el repo) y el sonido.

## 2026-12-08 — Pass 23 parte 3: resto de cámara y tacto (no ejecutado)
- Cámara al hombro con Foco (S-CAM-01).
- Viento según la velocidad y motas de bruma con parallax (S-CAM-04).
- Bruma sin densidad pegada a la cámara; las mallas pequeñas que tapan se vuelven transparentes (S-CAM-05).
- Zumbido sostenido de Acero/Hierro (`power_hum.wav`).
- Poses (P07):
  - piernas recogidas al empujar abajo;
  - inclinación en caída libre y al frenar;
  - aterrizaje agachado con polvo en caídas fuertes;
  - capa de bruma procedural sobre el GLB, que se tensa al anclar.
- Detalle y riesgos: `docs/PASS_23_BIBLIA_ACERO_HIERRO.md` (parte 3).
## 2026-12-08 — Pass 23 parte 2: cámara, tacto, previsualización, rueda, capa y poses (no ejecutado)
- Cámara S-CAM:
  - distancia de 4,5 a 7,5 m según la velocidad;
  - autoorientación hacia donde vas tras 1,5 s sin ratón;
  - vista hacia abajo al subir y en caídas largas;
  - colisión con esfera.
- Anillo de aterrizaje (blanco, ámbar o rojo) y arco de trayectoria con Foco (S-CAM-06, S-AC-03).
- Tacto S-AC-08:
  - micro-pausa de impacto con un lease `hit_stop`;
  - temblor de cámara;
  - clang de anclaje con el tono según la masa (2 WAV nuevos).
- Rueda del ratón entre los 3 mejores metales; marcas LEJOS/TAPADO (S-AC-02).
- Bolsa de monedas visible (S-AC-05).
- Freno de capa con Z en el aire (S-AC-06; no planea).
- Brazos con pose de apuntado UAL1 hacia el metal mientras actúa un poder (P07, `SkeletonModifier3D`).
- Prueba de la biblia ampliada a B1–B10. Sin ejecutar.
- Detalle y riesgos: `docs/PASS_23_BIBLIA_ACERO_HIERRO.md` (parte 2).
## 2026-12-08 — Pass 23: Biblia, Acero y Hierro (no ejecutado)
- **S-AC-01 (V01).** Para subir ya no hay que mirar al cielo. El intent de Acero usa el
  yaw de la cámara + WASD, con una elevación fija (25° moviéndote, 50° quieto). La
  inclinación de la cámara solo aporta un 30 %, con un tope de ±15°.
- **S-AC-04 Empujar abajo.** Espacio mantenido en el aire empuja el metal anclado de
  debajo. Si no hay, empuja **una** moneda. Saltar y mantener = salto con moneda.
  Eliminado el doble toque Espacio×2 (V05).
- **S-AC-02/03.** El marcador indica quién se moverá («TÚ» / «METAL») antes de pulsar.
  La línea activa es azul y fina (V13).
- Interruptor `Player.bible_controls` (false = esquema Pass 22). Las pruebas de Pass 22
  lo fijan a false.
- Prueba nueva `tests/bible_steel_iron_playtest.tscn` (B1–B6), sin ejecutar.
- Tutorial, ayuda F1, aviso de IMPACTO y overlay actualizados.
- Detalle y riesgos: `docs/PASS_23_BIBLIA_ACERO_HIERRO.md`.
## 2026-12-08 — Integración UAL1 Standard
- `external_character.gd`: mapeo exacto de los 43 clips UAL1 (sin `_Loop`), bucles por rol e inspección de clips, máquina Jump_Start → Jump → Jump_Land, histéresis de locomoción, root motion cancelado, un solo AnimationPlayer.
- Causa del "idle de salto" (por análisis del código, no ejecutado): se buscaban nombres UAL2 (`Idle_Loop`, `Walk_Loop`...) que no existen en UAL1, mientras `Jump_Start` y `Jump_Land` sí coincidían. IDLE/RUN caían a clips procedurales cuyos huesos no existen en el rig UAL (pistas vacías), así que tras `Jump_Land` el cuerpo se quedaba congelado en su último fotograma.
- Guardias y NPC usan el mismo GLB (`humanoid_rig.gd` delega en `MistbornExternalCharacter` en `npc_mode`).
- Documentación UAL2 sustituida por `docs/UAL1_STANDARD_ANIMATION_INTEGRATION.md`.
## 2026-12-07 — Tutorial «Los tejados de Kelsier»
- **Escena nueva** `scenes/tutorial.tscn`, a partir de las mejores referencias: Mario 1-1, Half-Life 2/Portal, Celeste, el Gauntlet de Titanfall 2, Mirror's Edge, la Gran Meseta de BOTW y NN/g. Detalle: `docs/TUTORIAL.md`.
  - 8 lecciones, cada una un lugar al que solo se llega con el poder: moverse, Acero, ligero/pesado, Hierro, cadena de farolas, salto con moneda, caídas y Visión.
  - Prueba final cronometrada con medallas (ORO ≤ 22 s, PLATA ≤ 32 s) y mejor tiempo guardado.
  - Reaparición inmediata al caer a la bruma.
  - Baliza ámbar sobre la meta.
  - Pista que solo aparece si te atascas (tiempo o 2 caídas).
  - Una frase de Kelsier por lección.
  - Se puede ir por delante: pisar una meta posterior salta a esa lección.
  - Placas REPETIR y A LUTHADEL.
- **Entrada:**
  - tarjeta con **T** en el primer arranque de Luthadel;
  - **Esc → Tutorial** siempre;
  - dentro, Esc → «Saltar lección» e «Ir a Luthadel»;
  - la ayuda F1 lo menciona.
- **Progreso** en `GameSettings`: `tutorial_done`, `tutorial_offered`, `tutorial_best_time`. «Restablecer» no los borra.
- **Soporte:**
  - `PlayerVitals.fall_damage_override` (el daño por caída solo está en la lección de caídas);
  - `SteelController.get_special_coin_count()`.
- **Prueba nueva** `tests/tutorial_playtest.tscn` (14): un bot completa el tutorial y la prueba final solo con entradas reales.

## 2026-12-07 — Pass 22: movimiento, caídas, apuntado y rendimiento
- **Calidad:**
  - Presets como fracción de la ventana con tope (Bajo 60 %/540p, Medio 80 %/720p, Alto 100 %/900p).
  - VSync desactivado por defecto (migración `settings_version` 22).
  - Resolución dinámica que solo baja si la GPU es el límite y deshace la bajada si no gana un 4 %.
  - Sin sombras del sol en la noche de bruma.
  - Bruma, personas y farolas escaladas por preset; personas lejanas a 5 Hz.
  - F3 muestra el trabajo de CPU y GPU y qué limita.
- **Q/E mantenidos:** rearme cada 0,1 s cuando el impulso termina, excluyendo el anterior 0,6 s. Alcance de mantenimiento de 42 m con la fuerza bajando suave desde 35 m.
- **Caídas:**
  - moneda de frenado (Espacio en el aire, a más de 2,6 m del suelo);
  - Reflejo de Peltre (opción; 2 de Peltre por m/s de exceso);
  - daño limitado a 70 salvo exceso ≥ 14 m/s;
  - aviso de impacto en el HUD;
  - saltar o usar Acero/Hierro cancela el tropiezo.
- **Cornisas:** se agarran con los poderes activos. Hierro termina en una subida de cornisa a ≤ 2,6 m del anclaje. Control aéreo de vuelo 17.
- **Apuntado único:**
  - Acero por intención, Hierro por retícula; se elimina F2.
  - «Q · ESTE»: retícula quieta sobre un metal pesado.
  - Clic izquierdo = Acero, clic derecho = Hierro; el clic que captura el ratón no dispara.
  - Modo opcional «Acero al soltar» (estilo Dishonored, desactivado por defecto): mantener Q apunta por retícula con el marcador «SUELTA Q»; soltar empuja ese metal 0,45 s.
- **CPU:**
  - La selección de objetivos lanza rayos solo a los mejores candidatos.
  - Una sola pasada compartida entre el resaltado y el HUD.
  - Sin copias por llamada.
- **Limpieza:**
  - física de Pass 14;
  - experimentos de Hierro (cuadrático, suavizado, llegada a farolas);
  - modos de apuntado y selección direccional muerta;
  - `allomantic_action_line.gd`, el snapshot del tether y la ruta antigua de escala 3D.
- **F9:**
  - sin VSync ni límite durante la prueba, con restauración al acabar;
  - CPU (proceso, física × ticks, render) y GPU por fotograma;
  - «Límite: CPU/GPU».
- **Pruebas:**
  - Nueva `tests/pass22_movement_playtest.tscn` (32).
  - Player Core pasa a 46: se retiran 5 pruebas de código eliminado y se reescriben 4.
  - Traversal Feel, Pass 19 y Pass 20 adaptadas.

## 2026-12-07 — Pass 21: guardias y sigilo
- `MistbornGuard` (`scripts/ai/guard.gd`): medidor de detección por vista (cono, luz, farolas, agachado, bruma) y oído (bus, solo estimaciones; el ruido no pasa de 0,85).
- Estados patrulla/sospecha/investigación/búsqueda/combate/aturdido; alarma audible que atrae a otros; golpe con preparación esquivable (22, atenuado por Peltre); vigilan sin atacar si estás en un tejado; reinicio al morir.
- Monedas: tintineo como sonido de distracción; una moneda rápida derriba a un guardia.
- Indicadores de detección tipo TLOU2 (`scripts/ai/detection_hud.gd`) y `?`/`!` sobre la cabeza; opciones para desactivar guardias e indicadores.
- 8 guardias en la ciudad (6 patrullas, 2 centinelas); nivel de detalle a 5 Hz más allá de 90 m; ~0,2 ms/frame medidos.
- Figura: poses de golpe/alerta/tambaleo y accesorios (`add_prop`). Sonidos procedurales nuevos.
- Pruebas nuevas: Pass 21 guardias 22/22, Pass 21 ciudad 6/6; regresión completa sin fallos.

## 2026-12-07 — Pass 20: rueda, Peltre completo, frascos, Estaño, escucha, noche de bruma
- Tiempo: leases con nombre en `MistbornWorldTimeController` (Foco y rueda); el jugador lee su escala de ahí.
- Rueda de metales (Tab) con 8 sectores por parejas; V/Ctrl contextuales; cancelación única (Esc, foco, muerte, F5, salida de escena); teclas nuevas bloqueadas con la rueda abierta.
- Reservas de los 8 metales (Zinc/Latón/Cobre/Bronce sin poder, lo indican).
- Peltre: fuerza (cajas, barriles, vagoneta), daño ×0,7/×0,5, curación pagada con Peltre, estado al límite, arrastre según esfuerzo, choque al quedarse seco, equilibrio y reflejos. Avivar = Ctrl con Peltre elegido.
- Frascos con cargas (G, 3–6), frascos sueltos +1 carga, 3 mejoras; 6 refugios; muerte → refugio.
- Estaño: bruma ×0,28/×0,07, visión nocturna, distancia de dibujado, brillos, siluetas #008CFF por fragmento oculto, oído, supresión del dolor, deslumbramiento.
- Escucha: bus acústico (alcance, materiales, enmascaramiento, error de estimación), modo F, escucha mejorada, 13 entidades de prueba que emiten y oyen, SFX procedurales.
- Noche de bruma: pase volumétrico aproximado con halos, jirones, remolino alomántico; F10 / Opciones.
- Documentos de estado (PROJECT_STATE, índice, handoff) reescritos: estaban en Pass 13–14.
- Pruebas nuevas: Pass 20 sistemas 56/56, Pass 20 ciudad 14/14. Pass 18/19 adaptadas a los contratos nuevos.

## 2026-12-07 — Pass 19: Peltre
- Reservas de metal genéricas (`scripts/metals/metal_reserves.gd`); Hierro y Acero aún infinitos.
- Peltre: R quema, Shift lo aviva. Velocidad, salto (1,26 → 2,61 → 3,76 m), aceleración, caídas y cornisas. Agotamiento tras avivar.
- Vida, daño por caída (desactivable en Opciones) y derrumbe con vuelta al último punto seguro.
- Agarre de cornisas (1,6 m a pie, 2,6 m con Peltre).
- HUD de metal y vida; frascos de metal en la ciudad.
- Prueba nueva `tests/pass19_pewter_playtest.tscn` (19/19).

## 2026-12-07 — Pass 18: ciudad nueva, ajustes y rendimiento
- Nueva escena principal `scenes/luthadel.tscn`: Luthadel generada desde cero (plaza, bulevar, 3 fortalezas, barrio noble, suburbio skaa, fundiciones, canal, ciudad vieja, muralla). `scripts/city/`.
- Material pictórico único con color por vértice, ceniza posada, luz en dos tonos; metal usable con brillo frío visible sin Visión.
- Una malla por celda y capa (masas/detalle/atrezo) con distancias por calidad; pool de luces de farola.
- `GameSettings` (autoload) + menú de opciones (Esc) + presets Bajo/Medio/Alto (F7) + resolución dinámica.
- Panel F3 ampliado (1 % bajo, triángulos, VRAM, resolución 3D) y benchmark F9.
- Renderer por defecto Compatibility. Filtro de Visión/Foco desactivado cuando no se usa.
- Targeting: burbuja espacial de 60 m (CPU de 25 ms a ~4 ms con 2.270 metales).
- Atmósfera retocada (sol más alto, niebla más suave) y conectada a la calidad.
- Nueva prueba `tests/pass18_city_playtest.tscn` (14/14). Ejecutado en Godot 4.7.2.

## 2026-12-07 — Pass 17: apuntado híbrido por poder
- Nuevo modo `HYBRID` (por defecto): Acero elige por intención (el metal que te lleva adonde miras; WASD inclina la dirección; puede estar detrás), Hierro por retícula.
- Apuntar con precisión a un metal ligero con Q sigue lanzándolo. El bloqueo (botón central) manda.
- Elección estable (cambia solo si otra es un 25 % mejor); solo 6 candidatos pagan rayos/masa.
- HUD: marcadores Q y E separados; flecha en el borde si el metal de Acero está detrás; línea tenue al metal fuera de pantalla en el aire.
- Acero en el aire: haz de hasta 3 líneas alineadas (≤ 25°) con la fuerza repartida.
- Foco prepara también metales detrás de ti (validados desde el pecho).
- F2 alterna HÍBRIDO → RETÍCULA → DIRECCIÓN. Nuevo `scripts/allomantic_aim_model.gd`.
- Detalle: `docs/PASS_17_APUNTADO_HIBRIDO.md`. No se ejecutó Godot.

## 2026-12-07 — Pass 16: flotación, varias líneas, imán de objetivo, Visión a través de paredes
- Imán de objetivo: lo que está justo bajo la retícula gana siempre; si no, el metal marcado se mantiene mientras siga en el área; si no, el mejor por cercanía al centro, distancia y masa. El marcado es siempre lo que Q/E van a usar.
- En el aire, si no hay metal útil en pantalla, Q usa el metal bajo los pies. F2 alterna apuntado RETÍCULA/DIRECCIÓN.
- Flotación (ley `g·(Z/h)²` + equilibrio): nivel 0 solo con trípode, nivel 1 con un metal o la moneda del Coin Jump (F4). Espacio/Z ajustan la altura. Nivel 0 por defecto: Coin Jump sin cambios.
- Trípode automático: manteniendo Q sobre metal de debajo, Acero añade hasta 2 metales que te rodean. Las líneas se reparten la fuerza.
- Q + E a la vez (cada tecla al 60 %), sin compartir metal. Las líneas extra se dibujan siempre.
- Visión: metal grande y cercano tras paredes como destello tenue (máx. 3, ≤ 18 m). La oclusión se cachea (menos rayos por fotograma).
- Nuevo `scripts/allomantic_hover_model.gd`; `Targetable.would_player_receive_response()`; `Targeting.set_power_lines()`.
- Detalle: `docs/PASS_16_FLOTACION_LINEAS_IMAN.md`. No se ejecutó Godot en esta pasada.

## 2026-12-07 — Pass 15: cámara cómoda, física coherente, Sight de los libros, Foco tiempo-bala, arte pictórico
- Cámara: el FOV de Godot es vertical; 70° eran ~102° horizontales (hasta ~120° a velocidad). Ahora 60° v (≈91° h), máximo 67° v; sin roll; pivote y look-ahead reducidos; cámara sobre el hombro.
- Física v2 (`physics_v2_enabled`): gravedad única de "vuelo alomántico" (0,58 g) hasta aterrizar, sin topes de caída; arrastre de aire cuadrático; control aéreo por fuerza lateral (no rotación del vector); derrape al aterrizar; poco rozamiento con Steel/Iron en suelo.
- Iron: sin bloqueo de inercia al soltar; la fuerza se desvanece en los últimos ~3 m (sin yo-yo).
- Apuntado `RETICLE`: Q/E usan el metal marcado en la retícula, no la dirección WASD.
- Sight: hilos finos desde el pecho, orientados a cámara, brillo por masa; objetivo de Q/E resaltado; sin auras/marcadores en cada metal; mundo apagado al activarlo.
- Foco: tiempo bala real (mundo 0,05×, jugador 0,14×), cámara/UI en tiempo real; desaturación, viñeta, onda y zoom; Sight automático.
- Arte: atmósfera de ceniza (cielo, niebla + bruma baja, glow, AgX, ceniza cayendo), paleta pictórica cálido/frío, silueta de Kredik Shaw como hito, figura con capa de bruma si no hay GLB.
- HUD nuevo: retícula con vista previa del objetivo, estado de metales, F1 controles; FPS/coordenadas/panel del distrito sólo con F3.
- Detalle: `docs/PASS_15_CAMARA_PODERES_ARTE.md`. No se ejecutó Godot en esta pasada.

## 2026-12-07 — Traversal Feel Pass 14: Iron/Steel feel polish
- Fall assist cap no longer clips downward speed produced by Steel/Iron; gravity just stops adding speed at 7.5 m/s (8.5 Focus). `legacy_hard_fall_clamp` restores Pass 13.
- Soft traversal speed ceiling: force aligned with velocity fades from 26 to 34 m/s (`SOFT_CAP_START_SPEED`); the hard 34 m/s clamp stays as a safety net.
- Air steering rewritten as a true rotation with speed-based inertia and a lean-back air brake (9 m/s²). Steering against travel brakes instead of being ignored.
- Space×2 coin is flicked downward (`steel_coin_initial_drop_speed = 8`) to reduce Coin Jump lag.
- Camera FOV kick (up to +3°) driven by actual metal acceleration; scaled by speed so stationary powers do not widen the lens.
- Iron release momentum lock cancels if a collision bleeds horizontal speed.
- Experimental (off): Iron arrival softening by time-to-arrival.
- Added 4 regression tests (expected Player Core 51). NOT yet executed: Godot was unavailable when written. See `docs/historico/IRON_STEEL_FEEL_POLISH_PASS_14.md`.

## 2026-12-06 — Traversal Feel Pass 13: Focus Maneuver Assist
- Replaced Pass 12 hard pause with selective 0.20× world time; player, camera, input and UI remain at 1×, and the player continues moving/falling.
- Focus now supports descent at 0.45× gravity, 8.5 m/s downward cap, 1.80× aerial steering, and a 0.55 s descending handoff window after release. No hover or synthetic upward impulse.
- Q/E can prepare a new anchor while Focus is held. Entering Focus suspends a live Steel/Iron action and releases its stale target lock without erasing player momentum; releasing Focus executes on the newly prepared valid target.
- Fixed an Iron input interaction that blocked ordinary movement when E was held to prepare a target during Focus. Added a dedicated W+E+Ctrl regression and a live-Iron retarget-on-handoff test.
- Registered coins now slow continuously instead of hard-freezing; their gameplay timers follow scaled world time.
- Fixed action-target ownership: idle Iron cleanup can no longer erase an active Steel anchor, and vice versa. Added Steel and Iron Focus hand-off/retarget regression tests.
- Prepared Focus anchors remain latched through small reticle drift while physically valid; new valid selections replace them, and out-of-range/occluded targets are rejected.
- Validation: Player Core 47/47; Traversal Feel 22/22; district static 15/15; Luthadel static 16/16; Luthadel runtime smoke PASS; editor scan PASS. Manual feel and target-hardware checks remain pending.

## 2026-12-06 — Traversal Feel Pass 10: 3D intent targeting + Focus air assist + Forward+
- Target acquisition now ranks actual Steel/Iron reaction vectors against the complete 3D input intent. W/S/A/D provide horizontal direction; Space adds upward intent; W+Space requests a natural forward/up diagonal. If no actual target produces a compatible reaction, the action does not acquire a misleading target. The acquired target remains fixed until the key is released.
- Added eleven physical metal support plates around spawn and an elevated scaffold rigging. Steel can push away from anchored plates below the player; Iron can pull toward elevated metal. These are actual static physical targets, not scripted launch pads.
- Focus remains Ctrl-hold and now also provides maneuver assistance: 0.20× registered world time, 1.65× air-steering response during traversal, and 0.55× downward gravity while held (no upward impulse). HUD shows `[CTRL HELD]`, world scale and cyan screen edges.
- Steel/Iron descent profile remains 0.24× gravity and 7.5 m/s fall cap during active power/chain grace.
- Sight line cap raised to 12.
- Renderer configured as Forward+. Forward+ uses FSR1 0.82, sharpness 0.0, MSAA off and expensive screen-space effects disabled. If driver fallback changes renderer to Compatibility, 3D renders at native resolution to avoid blur. F7 cycles 0.70/0.78/0.86/0.94 when Forward+ is active.
- Tests: Player Core 43/43; Traversal Feel 22/22; district static 15/15; Luthadel static 16/16; editor parse PASS. Live Forward+ not verified in Xvfb because the runner lacks `VK_KHR_surface`; compatibility fallback and native-resolution behavior were verified. Hardware FPS and human feel remain pending.

# Mistborn — Change Log

## 2026-12-05 — Traversal Feel Pass 06: W input fix + performance optimization
- Fixed W moving backwards at the traversal spawn: movement now derives forward/right from the camera's global basis, including the Player's inherited 180° yaw. Added `camera_relative_W_respects_inherited_yaw` regression.
- Removed the duplicated production-city generation from the traversal district instance (`external_world_provided=true`); normal `main.tscn` still builds its city.
- Performance preset now uses 140 m facade chunks, three vertex-colour material palettes per chunk, simplified all four river foundries, 285 m static-visual range, no static/directional shadows, no minimap in the traversal test and 0.40× 3D render scale (UI remains native resolution).
- Sight previews reuse the line-target cache, avoid duplicate per-frame full candidate/occlusion scans, and targetable visual setters early-return when state does not change.
- F3 performance panel now reports 3D render scale.
- Measured after warm-up using Mesa llvmpipe/Xvfb: 4,005 nodes, 119 draw calls, 821 render objects, 24.95 MB video-memory monitor and 28 FPS average; Sight active also measured 28 FPS. These FPS are software-renderer figures, not a prediction for the user's GPU.
- Validation: Player Core 36/36; Traversal Feel 16/16; district static 14/14; Luthadel static 16/16; Luthadel runtime smoke PASS; headless editor scan PASS. Human playtest and target-hardware benchmark remain pending.

## 2026-12-05 — Traversal Feel Pass 03: Canonical Iron radial pull
- Consolidated Iron to one active model: continuous radial attraction toward the fixed target's live metal point. The elastic tether A/B controller snapshot remains archived under `docs/experiments/` and is not connected to gameplay, input or Inspector switching.
- Corrected the player-side Iron force application: the shared resolver's radial reaction now adds acceleration to the existing velocity instead of projecting/replacing velocity along the pull axis. Tangential and vertical carried momentum are preserved, allowing curves and fly-bys to emerge from radial force, gravity and existing velocity.
- Disabled optional upper-cone propulsion boost and contextual lamp-arrival steering by default. Both remain explicitly optional Inspector experiments; the default path is force-only radial Iron.
- Kept one target fixed per E press, no automatic retargeting, no Steel/Iron cooldown, and immediate release with momentum carry.
- Added radial/tangential telemetry, canonical CSV v3, and a regression test for additive Iron force preserving tangential velocity.
- Runtime validation: 6/6 Traversal Feel checks; static checks: 30/30; district waypoints: 22/22. The broader Player Core suite remains partly red and is documented separately. Manual feel validation is still required.


## 2026-12-05 — Traversal Feel Pass 02
- Added an A/B Iron traversal experiment: the previous continuous attraction remains the default; the experimental tether captures a target and initial cable length per E press, applies elastic tension only after extension, and preserves tangential momentum. It is a soft spring tether, not a rigid rope constraint.
- Preserved per-press target locking; no automatic retargeting or added Steel/Iron cooldown.
- Camera FOV now responds to 3D movement speed rather than immediately widening when a power is activated; high-speed target is 86° at 34 m/s, with 70° base.
- Added F4 model switching, F5 repeatable North Skaa course reset, F6 manual CSV trials, and F3 debug output for Iron mode, tether tension, speed and FOV.
- Added short/medium/long route protocol and human playtest measures. The duration bands are experimental bins, not research-established optimal times.
- Runtime pass checks: 5/5; district route markers: 22/22; static Python checks: 30/30. Manual feel and hardware validation remain outstanding.

## 2026-12-04 — Luthadel City Expansion 002
- Nueva expansión procedural integrada a la ciudad existente: Channerel, dos puentes, barrio skaa occidental, distrito industrial oriental, mercado de ribera, recinto escalonado de Kredik Shaw y puerta/muralla sur.
- Añadidas 65 formas de colisión simplificadas y siete nuevos anclajes metálicos para Steel/Iron; el Channerel pasa bajo la muralla sur por un paso de agua.
- Arquitectura nueva agrupada por material/distrito en 50 lotes MultiMesh; se mantienen separados los colliders y objetivos de gameplay.
- Kredik Shaw recibe seis puntas cónicas, vanos verticales profundos y un portal escalonado; las viviendas y fundiciones incluyen cristales cálidos selectivos.
- Ajustada la luz ambiental y la paleta de fondo para conservar el carácter nocturno/ceniciento con mejor lectura de los materiales; cristales cálidos selectivos en viviendas y fundiciones.
- `scenes/main.tscn` pasa a ser la escena predeterminada. El laboratorio `scenes/playground.tscn` permanece intacto.
- Añadido HUD de FPS/frame ms/CPU/física/draw calls/objetos, con F3 para ocultarlo o mostrarlo.
- Validación: editor y smoke test en Godot 4.7.2; 11 pruebas estáticas correctas. Navegabilidad y rendimiento en Intel HD 620 todavía pendientes.

---

# Mistborn — Change Log

## 2026-10-09 — Steel chain momentum carry 001
- Fixed the speed bleed between manually chained Q pushes: during ordinary airborne movement, holding W after releasing Q previously switched back to regular air-control, which pulled high traversal velocity toward the 7.4 m/s sprint target.
- A deliberate release of an active Q push now opens a short 0.55 s chain window. Air steering changes heading without reducing the carried horizontal-speed magnitude; with no direction input, horizontal momentum coasts instead of braking.
- The same brief window retains the existing reduced falling gravity, giving time for a fresh target press. It creates no force, lift, target change, or velocity assignment, and ends immediately on landing or automatically after the timer expires.
- Target loss/out-of-range and resolver failure do not grant the grace. Q still requires release + new press for each fixed target. Force, mass, shared range, max speed, Coin Jump and Iron tuning remain unchanged.
- Static checks and ZIP integrity are checked; Godot runtime playtest remains required.

---


## 2026-10-09 — Steel range release 001
- Q now measures range from the player's allomantic origin to the target's actual Steel action point, matching the shared force resolver instead of using the player root and visual point.
- If the fixed target crosses the shared 35 m physical range or the resolver rejects the sustained force, the Q action ends immediately and clears its action-target lock.
- This prevents the Steel-active fall-gravity assistance from staying enabled after force has stopped, which could make the player appear tethered/hovering near the target.
- Force magnitude, mass/support rules, 34 m/s traversal cap, vertical assist values, camera behavior and Coin Jump are unchanged.
- Static source checks and ZIP integrity are checked in this package; Godot runtime playtest remains required.

---

# Mistborn — Change Log

## 2026-10-09 — Coin Jump held-force lifecycle and faster fall 001
- Coin Steel remains active only while the second Space press is held; releasing Space removes the force action on the next physics tick.
- The coin is not deleted, frozen, or velocity-reset on release. It continues falling as a physical coin with its accrued velocity, matching Q Steel's press/release contract.
- Activating Iron or disabling Allomancy ends the active coin Steel interaction, matching normal Steel's competing-action gates.
- The special drop uses gravity scale 3.0 until physical ground contact/cancellation, then resets to 1.0. Ordinary world coins and the shared 1450 N × 1.40 force model are unchanged.
- Static checks added for input-held cancellation and gravity reset. Godot 4.7.2 runtime validation is still required.

---


## 2026-10-09 — Steel Force-Based Fall Recovery 001
- Eliminada la fase pre-Steel que llevaba la velocidad vertical a cero durante 0.15 s antes de permitir la fuerza.
- Q aplica el Steelpush sostenido desde el primer tick físico válido y preserva el momentum descendente existente; la reacción resulta de fuerza real + gravedad, no de un stop-then-launch artificial.
- Quitada la rama del jugador que omitía la gravedad durante el frenado y retirados los parámetros/debug state exclusivos del freno.
- Se preservan la fuerza de 1450 N, `HERO_STRENGTH = 1.40`, el alcance de 35 m, el techo de 34 m/s, la asistencia de caída mientras Steel sigue activo, el Coin Jump y Iron.
- Añadida una prueba de regresión de inicio Steel durante caída; requiere ejecución en Godot 4.7.2. La verificación de este paquete es estática.

---

# Mistborn_001_a_DynamicTraversalAcceleration_001

## 2026-10-09 — Shared traversal acceleration tuning 001
- Increased the shared `HERO_STRENGTH` from 1.20 to 1.40 (+16.7%) to make the initial and sustained response to allomantic force more immediate.
- The same single value is used by Q Steel, Space×2 Coin Steel and E Iron; Coin Jump receives no separate multiplier or alternate force route.
- Preserved base force (1450 N), shared range (35 m), gravity, target acquisition, mass/support logic, camera behavior and traversal speed ceiling (34 m/s).
- This is a controlled physics tuning pass. Visual/gameplay validation still needs Godot 4.7.2 runtime testing.

---


## Corrección de análisis de GDScript
- Declarada `desired_roll` como variable local tipada dentro de `_process()` antes de leerla y actualizarla.
- La inclinación vuelve suavemente a cero cuando no hay desplazamiento alomántico activo.
- Sin cambios en la física, potencia, gravedad, alcance ni control de Steel/Iron.
- Verificación realizada: inspección estática de la variable y del bloque afectado, y comprobación de integridad del ZIP. No se dispone de ejecutable Godot en este entorno para ejecutar un parseo real del motor.

---

## 2026-10-09 — Dynamic traversal camera 001
- Camera speed cues now use full 3D player velocity, not horizontal speed alone, so vertical Coin Jumps communicate their actual speed through FOV and camera distance.
- Added a smoothed vertical focus-pivot offset: the player sits lower in frame during ascent and the camera reveals more of the landing area during descent.
- Subtle camera banking now remains active during Steel/Iron traversal to communicate lateral redirects.
- Allomantic camera yaw remains manually controlled; target acquisition, physics, gravity, force, mass, power and speed cap are unchanged in this pass.
- This is a camera-only feel pass. Godot 4.7.2 runtime evaluation is still required.

## 2026-10-09 — Coin Jump uses the same Steelpush 001 (current)
- Q Steel and Space×2 Coin Steel call the same sustained force helper and shared target resolver each physics tick.
- Space×2 differs only in acquisition/startup: it creates a fixed coin target and locks the force on that coin straight downward.
- Coin and Q pass through the same target validity and sustained force helper; the shared support resolver only considers floor support after the target confirms physical contact.
- Removed the special 0.78 s post-contact cutoff. Force continues while the fixed target remains valid and within the shared 35 m radius.
- A fresh Space×2 ends the previous active coin interaction before starting the new one, so force does not stack across hidden targets.
- Removed the Coin-specific support-mass override from the force call; target contact state is handled centrally by the same support resolver used by Steel.
- Static verification updated. Godot 4.7.2 runtime feel/physics validation is still required.

## 2026-10-08 — Steel Coin sustained Steelpush 001
- Replaced both Coin Jump impulse calls with the shared per-physics-step `apply_allomantic_interaction()` path.
- The coin receives ongoing downward Steel force while airborne, with support mass excluded until genuine floor contact.
- Once the coin is blocked by the floor, the same interaction sustains the upward player force for 0.78 seconds; no direct player velocity boost is created.
- Supports repeat Space×2 by tracking each special coin independently; preserves shared force/mass/range parameters.
- Updated QA to check repeated force application in both descent and grounded-response phases. Runtime verification still requires Godot 4.7.2.

## 2026-10-08 — Iron Ashes-inspired lamp arrival 001
- Rebuilt the final approach to mountable lamp targets as a two-stage arrival: clear the pole/head from the side, then settle inward onto the physical top.
- Removed the positional teleport and the incorrect assumption that the player root sits at capsule center. The scene places the collision capsule above a feet-level CharacterBody origin.
- Added bounded arrival guidance, a local capture envelope, and completion checks for actual support contact and low residual speed.
- Iron still locks a single target per E press. Releasing E during the approach cancels the assist and preserves the normal momentum-release behavior.
- Expanded capture so the approach can begin from ground level beneath a lamp, guiding around and above the pole/head before settling inward/down onto its physical top. Broad stable metal anchors can also be landed on; narrow rails, coins, and characters remain non-mountable.
- Added deterministic playtest checks for capture eligibility, clearance waypoint, arrival guidance math, and generic perch suitability. Engine-level landing still needs a Godot 4.7.2 run.

## 2026-10-08 — Iron Ashes-inspired traversal feel pass 001
- Replaced fixed-vector Iron propulsion with continuous Allomantic force toward the currently selected anchor.
- Gravity remains active during Iron, so force + momentum + gravity create a curved airborne trajectory.
- Existing velocity is preserved instead of being projected onto the target vector.
- WASD can steer the airborne arc using the existing traversal steering rules.
- E still locks one target for the hold; releasing E cuts the force and preserves momentum.
- Binary mass/blocking behavior, Steel, coin interaction, and lamp arrival behavior remain unchanged.
- Upper-cone quadratic assist remains a scalar strength bonus and does not affect targeting.

# MISTBORN — CHANGELOG ACTUAL
### 2026-10-09 — Coin Jump unificado con Steelpush 001
- Coin Jump y Q ahora llaman al mismo helper de Steelpush sostenido y al mismo resolver alomántico cada frame de física.
- Space×2 sólo cambia la adquisición: crea/fija una moneda y bloquea la reacción del jugador hacia arriba para empujar la moneda estrictamente hacia abajo.
- El soporte del suelo se omite hasta el contacto físico real; después se aplican sin cambios las reglas ordinarias de masa y soporte.
- Eliminado el límite especial de 0,78 s. La fuerza continúa mientras el objetivo siga siendo válido y permanezca dentro de los 35 m compartidos.
- Una nueva secuencia Space×2 termina la interacción especial anterior y comienza la nueva, sin acumular acciones invisibles sobre monedas antiguas.
- Se reforzó la prueba automática para exigir que la segunda interacción mantenga la fuerza más allá de la antigua ventana de 0,78 s. La prueba real requiere Godot 4.7.2.

### 2026-10-06 — Steel forward push: dirección y anclaje de prueba
- La adquisición Steel con WASD ahora usa la reacción real del jugador para el cono; el metal puede quedar detrás de la cámara cuando ese metal es el anclaje que produce movimiento hacia delante.
- Se permite ese objetivo trasero también en la validación de acción, sin quitar el descarte absoluto de reacciones hacia atrás respecto al input.
- Se añadió `RoofAnchor_Back` detrás del spawn para que el caso Steel + W sea comprobable inmediatamente.

### 2026-10-06 — Dirección Steel/Iron unificada
- Steel e Iron ya no mantienen cálculos de reacción separados: Iron define la reacción hacia el metal y Steel usa exactamente su vector opuesto.
- El targeting consulta la misma función que la física, evitando discrepancias entre "objetivo válido" y dirección realmente aplicada.
- No se cambia el contrato de objetivo fijo mientras Q/E está mantenida ni la trayectoria aprobada `/\/\/\/\/`.


Este archivo conserva sólo el estado que sigue siendo relevante para el proyecto. Los historiales de implementaciones descartadas fueron eliminados del paquete.

## Estado vigente en octubre de 2026 (histórico; el estado actual está en `PROJECT_STATE.md`)
- Retícula central discreta añadida como referencia visual; no duplica targeting ni líneas alománticas.

- Retícula central discreta: brackets pequeños + punto central, siempre visible; no interactúa con el input ni crea targeting propio.
- Player Core funcional, pendiente de feel-validation.
- Allomancy con autoridad única de fuerza y radio de 35 m.
- Steel/Iron con objetivo fijado mientras Q/E se mantiene; cada nueva pulsación realiza una adquisición nueva y evita el objetivo recién usado cuando existe otra alternativa válida, incluso con WASD mantenido.
- Steel/Iron con cono de adquisición de 45° de medio ángulo.
- Traversal aéreo con exclusión absoluta de objetivos que provoquen retroceso respecto al input.
- Targeting de traversal actualizado: tras el descarte absoluto de reacciones hacia atrás, el ranking primario usa una sola intención 3D = dirección de input + componente ascendente ajustable (`0.75` actual).
- Reparto de reacción según masa y soporte reconstruido desde cero dentro de la autoridad estable de AllomanticForceModel + Targetable.
- Farolas de ~7.9 m con sólo la punta superior targetable.
- Interacción Steel+Coin con `Space + Space` derivada de Steel.
- Líneas alománticas unificadas: Steel e Iron reutilizan exactamente el renderer; la interacción especial Steel+Coin usa la misma familia visual de Allomantic Sight; el objetivo activo se muestra como un único enlace visual prioritario dentro de la misma familia.
- HUD de coordenadas X/Y/Z disponible para desarrollo.
- QA automático y bridge para agentes externos disponibles.

- Playground experimental nuevo: `scenes/playground.tscn`, 220 × 220 m, con laboratorio de rango, dirección, altura, masa/soporte, farolas altas y zona Steel+Coin. La ciudad `scenes/main.tscn` se conserva intacta.

- Líneas alománticas estabilizadas visualmente: prioridad activa por contraste/emisión, líneas secundarias más discretas, origen centrado y seguimiento temporal fluido sin parpadeo.


## 2026-10-08 — Steel+Coin special interaction 01
- Eliminada la mecánica independiente de Coin Jump.
- `Space + Space` ahora pertenece a Steel: crea una moneda cerca del pecho y ejecuta inmediatamente un único Steelpush con la moneda estrictamente hacia abajo y el jugador hacia arriba.
- Se eliminó la dependencia de mantener `Space`, el gate de suelo y el governor de altura del antiguo sistema.
- La fuerza usa la misma autoridad compartida de Steel/Iron y la selección normal no participa en esta interacción.

## Parse Fix 11 — typed Sight line candidate copy
Fixed the typed-array compile regression in `scripts/targeting_controller.gd`; no gameplay behavior changed.

## Target acquisition regression rebuild — 12
Se reconstruyó la adquisición de Steel/Iron para que una nueva pulsación no quede atrapada en el objetivo de la pulsación anterior cuando el movimiento WASD sigue mantenido. No se cambia la interacción sostenida ni el criterio de dirección: se modifica únicamente la elección inicial de un nuevo objetivo.


## Full Static QA Audit 12
Barrido completo del proyecto: tipado GDScript, warnings de variables/parámetros privados sin uso, referencias de recursos y escenas, rutas `res://`, balance sintáctico estático, scripts auxiliares Python y diagnósticos de runtime.

Se corrigieron dos fuentes de incompatibilidad de `Array[MistbornTargetable]` en `targeting_controller.gd` y se eliminaron warnings detectables sin alterar mecánicas. La ausencia del modelo externo dejó de producir `push_warning()` porque es un estado previsto.

No consume prompt de producción.
## 2026-10-06 — QA post-error / parse root fix
- Corregido `scripts/traversal_controller.gd`: bloque `if` sin cuerpo que impedía registrar `MistbornTraversalController`.
- Declaraciones explícitas añadidas en `player_controller.gd` y `main.gd` para evitar errores secundarios de inferencia cuando una clase global no carga.
- Limpiados uniforms de shaders no utilizados y sus escrituras de parámetros para evitar warnings `unused_uniform`.
- Sin cambios de diseño en Steel/Iron ni en la trayectoria `/\/\/\/\`.


## 2026-10-06 — Fix 13.1 — targeting_controller `action_name`

- Fixed parse error caused by `_is_target_valid()` referencing `action_name` without declaring it.
- Added an explicit `requested_action_name: StringName` parameter with a safe fallback to the current allomantic input action.
- Updated `_collect_candidates()` to pass its already-resolved acquisition action.
- No gameplay change intended: Steel remains the exact inverse reaction of Iron and keeps the approved impulse/fall (`/\/\/\/\`) feel with a fixed target while held.

## Steel Vertical Priority Mechanical 01
- Vertical priority removed from target selection.
- Added post-selection airborne Steel vertical gameplay assist inside a configurable reaction-direction cone.
- Assist preserves the selected target and horizontally keeps its reaction heading while biasing the actual force upward.

## 2026-10-08 — Remove automatic allomantic stabilization
- Eliminada la asistencia invisible que cancelaba automáticamente la componente de velocidad opuesta al nuevo Steel/Iron.
- Steel e Iron ahora conservan la inercia existente y añaden su fuerza directamente a la velocidad actual.
- La fase explícita de Steel Trampoline permanece intacta: sólo ella puede neutralizar deliberadamente la caída antes del siguiente Steelpush.

## Binary mass response pass
- Replaced proportional Steel/Iron mass sharing with binary response.
- Added support-mass summation for blocked targets, including static world/floor bodies.
- Equal mass currently resolves to player-side response.
- Removed unused `allomantic_interaction_solver.gd`, whose proportional model was no longer authoritative.

## Binary mass response cleanup
- Updated playtest assertions to the binary model.
- Renamed debug support state from `blocked_by_heavier_support` to `blocked_by_support`.
- Support mass defaults to zero when no blocker exists.
## 2026-10-08 — Steel targeting: directional off-screen acquisition
- En traversal aéreo con WASD, un objetivo metálico válido puede estar fuera de cámara o detrás del personaje si su reacción horizontal coincide con la dirección deseada.
- La pantalla deja de ser una barrera dura en esta adquisición; sólo participa como desempate después de la alineación horizontal.
- El cono de adquisición direccional pasa a ser horizontal y centrado en la reacción horizontal del jugador, con 80° de medio ángulo inicial.
- Steel/Iron comparten la misma prioridad de adquisición puramente horizontal; altura, componente vertical de reacción y `velocity.y` no participan en el ranking.
- La asistencia vertical de Steel sigue siendo posterior a la selección y no altera el target elegido.

- Fixed Space×2 Steel coin response: the special Steel impulse now resolves after the spawned coin is directionally blocked by the floor, so the floor mass produces the upward player reaction. Repeated coin interactions remain independent.
- Fixed lamp mounting height: arrival now places the player capsule correctly above the lamp perch instead of intersecting the lamp head.


## 2026-10-08 — Iron upper-cone quadratic assist 002
- Kept Iron fixed-vector and straight-line behavior.
- Limited the stronger quadratic propulsion to a 45° upward world-space cone around the already-selected target.
- Outside that cone, Iron uses the exact shared base power multiplier of Steel (`1.0x`).
- The cone is a post-selection gameplay assist; it never changes targeting and never reads vertical velocity.


### 2026-10-08 — Steel Coin repeat / support timing fix 001
- Fixed the initial Coin Jump mass-resolution phase: the nearby floor is no longer treated as actual support before the falling coin physically touches it.
- The coin receives the downward impulse first; the upward player response is resolved at confirmed ground contact.
- Shared 35 m range and shared force authority are unchanged; repeated Space×2 interactions remain allowed.
- Runtime feel still requires a Godot 4.7.2 gameplay test.


## Mistborn_001_a_CoinJumpVisibleCoin_001

- Fixed Coin Jump readability: the special coin now spawns just outside the player's capsule, offset forward from the chest rather than inside the character mesh.
- During the special fall, the coin's face is oriented toward the gameplay camera and its visual is scaled modestly larger. On real ground contact, the visual returns to the normal flat coin presentation.
- Releasing Space still ends the Steelpush immediately, but no longer removes the coin's glow while it is physically falling. The coin remains visible until it lands.
- No changes to Steel force, mass, shared range, gravity multiplier, or input lifecycle.
- Static source checks and ZIP integrity verified; runtime rendering still requires confirmation in Godot 4.7.2.


## Mistborn Coin Jump input-gate fix
- Root cause: the Space×2 path called `try_special_coin_interaction()`, but that method rejected the action unless Q or E was held. The sustained coin loop also stopped when neither Q nor E was held.
- Fix: Space×2 now starts and sustains the same shared Steel interaction without Q/E; releasing the second Space still ends force application. Normal Q/E behavior is untouched.


## 2026-12-05 — Luthadel Architecture Consistency 003
- Se sustituyeron las fachadas simplificadas añadidas en la expansión por el generador modular de la primera calle para 12 viviendas skaa, 8 edificios industriales y el palacio/torres de Kredik Shaw.
- Las nuevas fachadas comparten mampostería por hiladas, zócalos, vanos modulares, marcos, cornisas, pilastras, quoins, balcones y familias de tejado.
- Las fundiciones conservan su variante industrial común (ventanas rectangulares, ladrillo, bandas de hierro); sus chimeneas ahora tienen cursos de ladrillo, esquinas pétreas y collarines metálicos.
- Kredik Shaw pasa a una paleta de piedra oscura y menor densidad de ventanas iluminadas, manteniendo el vocabulario cívico modular. Su torre central se desplaza detrás del cuerpo principal para que la silueta monumental sea legible.
- El generador admite `masonry_tint` y `lit_window_chance` opcionales por edificio.
- Validación: Godot 4.7.2 editor exit 0; smoke test con 26 edificios generados; pruebas estáticas 16/16. Se mantienen advertencias RID/renderer durante el cierre del harness, y sigue pendiente benchmark en Intel HD 620 y recorrido de juego.

## 2026-12-05 — Mistborn 004 Traversal Test District 001

- Se añade un campo de traversal de aproximadamente 1.26 × 0.88 km.
- Circuito cerrado calculado de 4.850,16 m con 22 puntos validados por raycast.
- 318 edificios distribuidos en avenidas y manzanas, con fachadas agrupadas por material.
- Seis redes de andamios, 24 pasarelas, rampas y anclajes.
- Cuatro grúas industriales, una muralla oriental transitable y cuatro patios de obstáculos.
- Canal sur con dos puentes y accesos desde la ribera.
- La escena de inicio pasa a `scenes/traversal_test.tscn`; `scenes/main.tscn` se conserva e instancia como jugador/ciudad original.
- No se modifica la lógica de movimiento del jugador.
- Validación: Godot 4.7.2, 22/22 waypoints con colisión, 30/30 pruebas estáticas.
- Pendiente: playtest humano y medición de rendimiento en Intel HD 620.


## Traversal Feel Pass 03 — Canonical Iron Radial Pull

- Consolidated Iron to one active model: continuous radial attraction. Removed the in-game A/B cable toggle and F4 binding.
- Archived the previous tether A/B controller snapshot under `docs/experiments/`; it is no longer active gameplay.
- Made Iron's player reaction direction explicitly radial to the live target point on every physics tick. Target remains fixed per press; no retargeting or velocity rewrite.
- Disabled the non-canonical upper-cone propulsion bonus by default while retaining an Inspector tuning control.
- Added radial/tangential velocity and pull-distance diagnostics; versioned trial CSV to `traversal_trials_v3.csv` and added camera-FOV telemetry.
- Updated the canonical spec, debug UI, controls, district HUD and runtime tests.


## 2026-12-05 — Traversal Feel Pass 04: Camera, Sight, Steel and Coin

- La cámara calcula FOV con velocidad 3D y mantiene el encuadre dinámico durante el planeo aéreo rápido tras liberar Steel/Iron.
- Añadido look-ahead de cámara de hasta 1.15 m según velocidad horizontal, sin modificar yaw/pitch ni la velocidad del personaje.
- `reset_for_playtest()` limpia también el estado de encuadre dinámico.
- Allomantic Sight muestra la distancia del objetivo seleccionado a un decimal, con refresco de 20 Hz y limpieza al perder relevancia; los previews no seleccionados no muestran distancia.
- Steel `vertical_assist_strength` pasa a 0.0 por defecto; la asistencia opcional se mantiene accesible en Inspector para experimentos.
- Coin calcula el soporte geométrico de su cuerpo cilíndrico al corregir impactos en superficies y escoge un eje `up` seguro para `look_at()` cuando golpea el suelo.
- F3 muestra estado de cámara/look-ahead y usa el término «Fijación» para no confundir el target lock con la futura habilidad Allomantic Focus.
- Validación: Traversal Feel Pass 04 15/15; estáticas del distrito 14/14; Godot editor scan exit 0 sin errores de parseo; `compileall` correcto; waypoints 22/22.
- Player Core conserva 21 PASS / 13 FAIL, mismo baseline documentado del Pass 03. Renderer dummy sigue dejando avisos de recursos/RID al cerrar headless.
- Se añade `docs/historico/PLAYTEST_VERIFICATION_PASS_04.md`. La cámara, Sight, Steel y Coin Jump aún requieren verificación humana en Godot gráfico. Focus no se implementa en este pass.


## 2026-12-05 — Traversal Feel Pass 05: Allomantic Focus + Player Core Repair

- Implementado Allomantic Focus como input hold-to-focus `F`: el mundo dinámico registrado baja a `0.20×` por defecto con transición `0.08 s`; jugador, cámara, input y UI permanecen a `1×`. `Engine.time_scale` global permanece intacto.
- Añadidos `MistbornWorldTimeController` y `MistbornAllomanticFocusController`, API de registro de objetos y estado de depuración F3.
- Integradas las monedas: velocidad/velocidad angular se escalan con el ratio temporal; gravedad y fuerzas con `s²`, damping con `s`, impulsos con `s`, timers/ciclo de proyectil con delta escalado. Al salir de Focus se restaura la velocidad sin discontinuidad intencional.
- `MistbornTargetable` respeta los multiplicadores temporales al aplicar fuerzas/impulsos a cuerpos dinámicos registrados; la reacción del jugador permanece normal. Focus no toca targeting ni modifica el target seleccionado.
- Parámetros Focus editables desde el Inspector del nodo raíz de `scenes/main.tscn`.
- Reparada la batería Player Core: fixtures deterministas de suelo y anclajes para el distrito Luthadel, resets limpios de buffers/coyote/chain grace, dirección correcta del cono usando convención de ejes Godot, targets centrados en tests, jump buffer dentro de ventana válida y pruebas Coin Jump alineadas con el resolver Steel compartido (miden respuesta en el tick correcto y no confunden `_active` Q con Coin special). Resultado 35/35 PASS.
- Se amplió el test Focus: escala de coin/gravedad, Player/cámara/Engine normal, fuerzas/impulsos escalados, selección actual preservada y restauración después de soltar.
- Límite: el distrito sólo tiene monedas como dinámica de juego registrada; enemigos/NPC no existen aún. Futuros actores deben integrar su movimiento/IA/animación/timers con el reloj del mundo.
- Validación: editor Godot 4.7.2 exit0; Player Core 35/35; Traversal Feel 16/16; distrito estático14/14; ciudad estática16/16; waypoints22/22; Python compileall correcto. Renderer dummy sigue informando recursos/RID pendientes al cierre headless. No se declara validación subjetiva ni rendimiento de hardware.


## Traversal Feel Pass 07 — input facing, UAL2 bridge, Sight and render scale

- Corrected visual yaw to face the world-space velocity without double-applying the Player spawn rotation.
- Set character forward offset to 0 degrees by default, matching the documented Godot `-Z` mesh convention; remains editable in Inspector.
- Disabled camera velocity-follow and traversal look assist by default; manual mouse camera control remains.
- Replaced fuzzy animation search with exact clip allowlists to avoid themed UAL2 idles/zombie locomotion being used as player locomotion.
- Added UAL2/UE mannequin bone aliases and procedural fallback for base locomotion missing from UAL2 Standard.
- Sight now displays up to eight lines and Performance profile makes a larger share of roof anchors selectable.
- Raised 3D render scale from 0.40 to 0.55 and added F7 presets (0.50/0.55/0.60).
- HUD explicitly states that Focus is activated by holding F.
- Added UAL2 integration guide and manual verification plan. Actual user character asset is not included in the shared project ZIP, so its mesh axis and animation tracks still require validation with the user's files.


## Traversal Feel Pass 07 — Ground strafe, UAL2 bridge and visual clarity

- Grounded A/D now strafe relative to camera while the avatar retains camera heading; W/S use camera-forward/back. Airborne facing still follows actual velocity.
- Added Player Core regression for grounded strafe heading.
- Added an external `AnimationLibrary` hook to `Visual`, namespaced as `UAL2_Standard` by default, with `AnimationPlayer.root_node` normalized to the character instance.
- Kept exact clip-name matching and non-root-motion filtering. Actual UAL2/character GLB integration remains pending because those files are not present in the shared Pass 06 ZIP.
- Made model forward offset an Inspector/runtime-editable property.
- Changed 3D scale default to 0.45, with F7 presets 0.45 / 0.50 / 0.55 for quality/performance testing. UI remains native resolution.
- Increased Sight to six lines, thicker ribbons and stronger visibility; improved the HUD help for Focus and Sight.
- Focus remains hold-F; Sight remains Ctrl toggle.


## 2026-12-06 — Traversal Feel Pass 08: WASD, Model Forward and Render Clarity

- Grounded W/S moves along camera forward/back; A/D strafes. Ordinary movement no longer drives Player root yaw; the visual follows the camera heading while grounded. In-air velocity-facing is limited to active Steel/Iron actions.
- Added `ModelFacingCorrection` as an independent parent of the imported GLB. `Model Forward Offset Degrees` defaults to 180 degrees provisionally to address the user's backwards-facing imported model, and remains Inspector-adjustable.
- Raised 3D internal resolution default to 0.50; F7 cycles 0.55, 0.60, 0.45 and 0.50. UI remains native resolution. GL Compatibility remains in use; FSR is unavailable in this renderer.
- Raised Allomantic Sight cap to eight lines and increased targetable simplified roof-anchor density to 72 percent.
- HUD clarifies F hold for Focus and Ctrl toggle for Sight.
- Player Core 40/40; Traversal Feel 16/16; district static 14/14; Luthadel static 16/16; Godot editor parse and Luthadel runtime smoke test pass.
- Actual character GLB and UAL2 Standard assets are not present in the shared archive. The AnimationLibrary bridge has synthetic coverage only; actual retarget, clip playback and mesh axis still require user assets.


## 2026-12-06 — Pass 09: Focus on Ctrl + UAL2 model/animation setup

- Allomantic Focus moves from F to Ctrl and remains hold-to-use; release Ctrl to restore world time.
- Allomantic Sight moves from Ctrl toggle to V toggle to avoid input conflict.
- Updated runtime HUD, debug overlay, README, handoff and current input documentation.
- Added runtime QA assertion for Ctrl Focus / V Sight binding and absence of the old conflicting bindings.
- Added a complete Godot 4.7.2 UAL2 Standard workflow covering use-as-character-scene and separate AnimationLibrary import, humanoid retargeting and no-root-motion guidance.

## 2026-12-06 — Pass 09: Focus on Ctrl and UAL2 Standard import guide

- Moved Allomantic Focus from F to Ctrl (hold-to-use).
- Moved Allomantic Sight from Ctrl toggle to V toggle to eliminate the input conflict.
- Replaced action events at runtime, updated HUD/docs/handoff, and added an explicit input binding regression test.
- Added a step-by-step UAL2 Standard guide covering the combined rig/model/animation GLB as a Scene and the optional separate AnimationLibrary retarget workflow.

## Pass 11 — F8 Renderer Switch
- Added F8 to switch between Forward+ and Compatibility by launching a second Godot instance with the alternate `--rendering-method`, then exiting the previous game instance.
- Added editor-aware launch args (`--path`) and exported-build-safe arguments.
- Persisted the last requested renderer in `user://renderer_preference.cfg`.
- Performance panel reports actual renderer and driver, allowing detection of automatic fallback.
- Added renderer argument/input tests and documented that switching restarts the scene.


## Traversal Feel Pass 12 — Focus Hard Pause
- Redefined Focus as a real tactical time-stop: world actors and player translation/fall freeze at 0x; input, mouse look, camera, targeting, Sight and HUD remain responsive.
- Removed Focus gravity reduction and air-steering multiplier. Focus does not improve the player physics or create an impulse.
- Player stores position/velocity and pauses visual animation while held; on Ctrl release the exact position/velocity are restored before normal physics resumes.
- Registered coins use `RigidBody3D.freeze` and restore saved linear/angular velocity.
- Q/E may preview/prepare an action during Focus; force application is suspended until Ctrl is released. If the power key remains held, its force begins on the first resumed physics tick.
- Updated Focus HUD, F3 debug readout and Player Core regression tests.
- Validation: Player Core 44/44 PASS; Traversal Feel 22/22 PASS; district static 15/15 PASS; Luthadel static 16/16 PASS; editor scan PASS.


## Pass 12 — Focus Hard Pause, Aim Latch and coin world-tick freeze
- Focus is now a true tactical pause: registered dynamic world actors and player translation/fall freeze at 0x while camera, mouse-look, HUD, Sight and targeting remain responsive.
- Player position/velocity and actor rigid-body velocities are saved/restored when Ctrl is released. Focus does not alter gravity/air steering or create impulses.
- Q/E can be held to preview a target during Focus. The prepared target is latched and consumed on the first resumed physics tick if it remains valid.
- Coin gameplay logic (projectile lifetime, collision queries, pickup timer) now returns early while frozen, not just its RigidBody.
- Focus HUD explicitly explains that world + player are frozen while camera/aim remain active.
- Validation: Player Core 44/44; Traversal Feel 22/22; district static 15/15; Luthadel static 16/16; Godot editor scan PASS.

## Entradas sin fecha de Iron (antes en docs/CHANGELOG.md, archivo ya eliminado; históricas)

### Iron quadratic propulsor — historical
- Iron mantiene un vector de propulsión fijo durante cada acción sostenida.
- La magnitud de la fuerza usó una rampa cuadrática de acercamiento (`boost=1.15`) en la iteración 001; esa aplicación global fue reemplazada.
- Soltar E conserva el momentum generado.

### Iron upper-cone quadratic assist — active
- Fuera del cono superior, Iron usa exactamente la potencia base compartida con Steel.
- Dentro de un cono de 45° centrado en `UP`, la asistencia cuadrática puede aumentar progresivamente la potencia hasta `2.15x` cerca del objetivo.
- La condición del cono se fija al adquirir el objetivo; no se recalcula durante el viaje.

### Sin título
- Binary mass chain: directional blockers now propagate recursively through multiple bodies; contact alone never adds mass, and static world geometry terminates the chain as the heavy end.

- Iron inertial release pass: hold E accelerates toward a fixed target; releasing before arrival preserves the current momentum/heading for 0.14 s against immediate air steering. Holding E through arrival still relies on physical collision.

### Iron Fixed-Vector Propulsor 001
- Iron now captures a single player-to-target propulsion vector at acquisition.
- Held Iron owns the player's trajectory; normal steering and gravity cannot bend the active line.
- Release preserves the velocity reached on that line and returns control to normal movement.

### Iron Fixed-Vector Propulsor 001
- Iron now captures one player-origin to target vector at acquisition.
- While held, Iron owns the full player trajectory along that fixed vector; WASD and gravity cannot curve it.
- Existing velocity is projected onto the vector, then propulsion accelerates along that same line.
- Release still preserves the achieved momentum and re-enables normal steering after the existing short protection window.
