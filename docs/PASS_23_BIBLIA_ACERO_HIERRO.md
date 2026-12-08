> **Vigencia (2026-12-08):** describe la build Pass 23. Donde choque con Pass 25 (`docs/PASS_25_CONTROLES_NPC_TEJADOS.md` y `docs/PASS_25_FEEDBACK_BETA.md`), manda Pass 25. Pass 25 revierte «el doble Espacio ya no existe»: la moneda vuelve a ser Espacio×2. Índice: `CURRENT_DOCUMENTATION_INDEX.md`.

# Pass 23 — Biblia: Acero y Hierro (primera implementación)

Fuente: `docs/BIBLIA/04_ACERO_HIERRO.md` (S-AC / S-HI) y el análisis del vídeo del
2026-12-07 (`docs/BIBLIA/01_ANALISIS_VIDEO_2026-12-07.md`).

> **Estado: ejecutado en Godot 4.7.2 (2026-12-08), sin probar con una persona.** Las
> partes 1–3 se escribieron sin Godot. La parte 4 (al final) recoge la ejecución
> real: 12 suites, 269 casos, 0 fallos, y capturas renderizadas. Lo que no se ha
> podido ver: poses, capa e inclinación del GLB (no hay GLB del personaje en el repo).

## Qué cambia

| Código | Problema (vídeo) | Cambio |
|---|---|---|
| S-AC-01 / P01 / Q-A02 | V01: para subir con Q había que mirar al cielo | El intent de Acero ya no copia la inclinación de la cámara. La dirección horizontal sale de la cámara (yaw) + WASD. La elevación es fija: 25° con WASD y 50° sin WASD. A eso se suma solo un 30 % de la inclinación de la cámara, con un tope de ±15°. Agachado = trayectoria plana. `allomantic_aim_model.build_bible_intent_direction()`. |
| S-AC-04 | V02/V05: mucho tiempo en el aire sin nada que hacer; monedas al pulsar dos veces | **Empujar abajo** = Espacio mantenido en el aire. Primero busca el metal anclado más útil por debajo (cono de 35°) y te empuja de él. Si no hay ninguno, suelta **una** moneda y la empuja. Al soltar Espacio se acaba. |
| S-AC-04 | V05 | El doble toque Espacio×2 ya no existe. Un toque en el suelo = salto (con buffer y coyote). Si saltas y mantienes Espacio 0,20 s en el aire, eso es **Empujar abajo**: el salto con moneda canónico. Si pulsas en el aire a más de 2,6 m del suelo, empieza al instante (el freno). |
| S-AC-04 | — | Con una dirección WASD, el empuje de la moneda se inclina hasta 25° hacia donde vas. Contra un metal anclado se usa la línea canónica, sin inclinación. |
| S-AC-02/03 | V03: no se sabía qué iba a pasar | Debajo del marcador del objetivo aparece **TÚ** (azul, flecha hacia ti: te mueves tú) o **METAL** (ámbar, flecha hacia el metal: sale volando él), antes de pulsar. Sale del mismo resolvedor de masa/apoyo que la física (`would_player_receive_response`). |
| S-AC-03 | V13: haz blanco y grueso | La línea activa es azul saturado y más fina: brillo 3,2 → 1,5 y grosor ×2,1 → ×1,4. |
| S-AC-04 | — | Si Q está mantenido, su rearme espera mientras dura Empujar abajo. |

## Interruptor y compatibilidad
- `MistbornPlayerController.bible_controls` (true por defecto). Con `false` vuelve
  exactamente el esquema de Pass 22: Espacio×2, intent guiado por la inclinación de la
  cámara y moneda de frenado.
- Las pruebas que verifican contratos de Pass 22 fijan `bible_controls = false` al
  arrancar: `player_core`, `pass17`, `pass19`, `pass20` y `pass22`. Así su contrato no cambia.
- `tutorial_playtest`: el bot del salto con moneda ahora salta y mantiene Espacio
  (antes pulsaba dos veces).
- Contadores nuevos:
  - `player.push_below_count`;
  - `steel.get_push_below_counts()` → [metal, moneda];
  - `steel.is_pushing_below()` y `get_push_below_target()`.
- `coin_brake_count` sigue subiendo con cada Empujar abajo, para que la lección de
  caídas del tutorial lo cuente.

## Textos
- Tutorial: «ACERO» ya no dice «mira arriba». «Cadena» usa Q + W y recuerda que Espacio
  empuja lo de abajo. «Salto con moneda» = salta y mantén Espacio. «Caídas» = empujas
  lo de debajo o una moneda.
- Ayuda F1, aviso de IMPACTO y overlay F3 actualizados.

## Riesgos conocidos (para la próxima sesión con Godot)
1. **Lección «Cadena» del tutorial.** El bot mira a +8°. Con el intent nuevo la elevación
   pasa de unos 8° a unos 27°, así que puede elegir otras farolas. Hay que comprobar
   `tutorial_playtest` y, si falla, ajustar `steel_intent_elevation_degrees`
   (export en el Player). **Comprobado (parte 4): la lección pasa sin cambios.**
2. **Saltar y mantener Espacio sin querer.** Gasta una moneda y te lanza hacia arriba.
   Es lo que pide la biblia, pero hay que probarlo con manos humanas. Si molesta, se
   sube `push_below_hold_delay`.
3. **Aterrizar con Espacio mantenido.** Empujar abajo se acaba al tocar el suelo
   (`is_on_floor`).
4. **Equilibrio con el metal.** Si hay un metal anclado debajo, ahora tiene prioridad
   sobre la moneda (S-AC-04). Antes, Espacio en el aire siempre soltaba una moneda.

## Parte 2 — todo lo que se puede hacer sin probar (2026-12-08)

| Código | Cambio | Archivo |
|---|---|---|
| S-CAM-02 | **Distancia de cámara:** 4,5 m parado y hasta 7,5 m a toda velocidad. Al subir rápido se aleja hasta 1,2 m más. | `camera_rig.gd` |
| S-CAM-03 | **Orientación automática:** en el aire, tras 1,5 s sin mover el ratón, la cámara gira suavemente hacia donde vas. Al subir en vertical baja la vista a −22°. Mover el ratón devuelve el control al momento. No actúa con Foco ni sobre los bots de prueba (`set_playtest_look`). | `camera_rig.gd` |
| S-CAM-05 | **Colisión:** la cámara es una esfera (`cast_motion`, radio 0,28 m) en vez de un rayo. No puede asomarse por la arista de un muro y enseñar el interior negro. | `camera_rig.gd` |
| S-CAM-06 | **Marcador de aterrizaje:** en el aire hay un anillo en el suelo donde caerás si no haces nada. Blanco = sin daño; ámbar = duele; rojo = extremo. Usa la misma integración que la física de vuelo: gravedad × escala + arrastre cuadrático. | `traversal_preview.gd`, `trajectory_model.gd` |
| S-CAM-07 | **Caídas largas:** a partir de 2 s cayendo, la vista se inclina −38° hacia el destino. Requiere ratón quieto 1,5 s. | `camera_rig.gd` |
| S-AC-03 | **Arco de trayectoria:** con Foco (o apuntando en «Acero al soltar») se dibuja un arco punteado. Muestra adónde te llevaría el metal previsto: 0,6 s de empuje y luego vuelo libre, acabando en el anillo. | `traversal_preview.gd` |
| S-AC-08 | **Tacto:** al anclar un metal que te mueve hay una micro-pausa de impacto. Es un lease `hit_stop` de 0,06 s sobre la autoridad temporal, con 0,4 s de espera mínima entre pausas para que las cadenas sigan fluidas. También tiembla la cámara (trauma², respeta «efectos de velocidad») y suena un clang. El tono del clang depende de la masa: moneda aguda, farola media, muro grave. Al aterrizar fuerte también tiembla. Sonidos nuevos: `steel_anchor.wav` e `iron_anchor.wav`, sintetizados con `tools/gen_sfx_pass23.py`. | `allomantic_feel.gd`, `camera_rig.gd` |
| S-AC-02 | **Rueda del ratón:** con Acero por intención, cambia entre los **3 mejores** metales para adonde vas. Antes recorría todos los de la pantalla. | `targeting_controller.gd` |
| S-AC-02 | **Estados R10:** un metal bajo la retícula que no se puede usar se dibuja gris con «LEJOS» o tachado con «TAPADO». | `targeting_controller.gd`, `allomancy_hud.gd` |
| S-AC-05 | **Bolsa de monedas** siempre visible abajo a la derecha (∞ mientras las monedas de prueba sean infinitas). Se pone ámbar con ≤ 3. | `allomancy_hud.gd` |
| S-AC-06 | **Freno de capa:** Z mantenido en el aire, sin Acero/Hierro activos, baja la velocidad máxima de caída a 11 m/s. Solo frena en vertical: **no planea** (P12). El HUD muestra «CAPA». | `player_controller.gd` |
| P07 | **Poses de brazos:** mientras actúa Acero o Hierro, los brazos y las manos toman la pose de un clip UAL1, encima de lo que haga el cuerpo. Según dónde esté el metal: abajo → `Pistol_Aim_Down`, a la altura → `Pistol_Aim_Neutral`, arriba → `Pistol_Aim_Up`; si faltan, `Spell_Simple_Idle`. Va en un `SkeletonModifier3D` que solo toca los huesos de brazos y manos. | `power_pose_modifier.gd`, `external_character.gd` |

**Ya cubiertos por sistemas existentes (sin código nuevo):**
- **Empujón lateral (S-AC-06):** Q + A/D ya elige por intención el metal que te empuja de lado.
- **Picado de Hierro:** es lo que hace E sobre un metal bajo y delante; la física es canónica.
- **S-HI-01:**
  - la llegada con subida a la cornisa (Pass 22) es el aterrizaje suave;
  - el péndulo sale solo de tirar mientras caes;
  - tirar de una moneda la trae hasta la recogida automática.

**Decisiones abiertas:**
- **Monedas infinitas.** Siguen así (`infinite_test_coins`). Hacerlas finitas sin probar podría dejarte atascado en el tutorial. El contador ya está listo para cuando se decida (P08: avisar antes de cobrar).
- **Bruma junto a la cámara y desvanecer la geometría que tapa (resto de S-CAM-05).** Pendiente: requiere tocar materiales y shaders, y conviene verlo en pantalla.

**Riesgos añadidos para la primera prueba con Godot:**
1. `SkeletonModifier3D._process_modification_with_delta`: es la API de Godot 4.4+. Si los ejes del rig no casan, los brazos se verán mal. Para desactivarlo: `max_influence = 0` en el nodo `PowerPose`.
2. Pausa de impacto: el jugador se acerca a la escala del lease de forma suave (`focus_time_transition`), así que la pausa se nota como un «enganche» blando. Puede quedarse corta o sobrar.
3. La orientación automática de la cámara cambia el yaw. Con Acero por intención eso cambia qué metal se elige en el siguiente rearme. Así lo pide la biblia (mirar hacia la trayectoria), pero hay que comprobarlo jugando.
4. `.import` de los dos WAV nuevos: Godot los genera al abrir el editor. Hasta entonces el sonido no suena (y no da error).
5. Prueba ampliada a B1–B10 (B7–B10 nuevas). Sin ejecutar.

## Parte 3 — resto de cámara y de tacto (2026-12-08)

| Código | Cambio | Archivo |
|---|---|---|
| S-CAM-01 | **Cámara al hombro con Foco:** mientras se mantiene el Foco, la cámara se acerca a 3,3 m (antes 2,4; ver parte 4), se desplaza 0,9 m al hombro y sube 0,12 m. Vuelve suavemente al soltar. | `camera_rig.gd` |
| S-CAM-04 | **Viento:** el bucle `mist_wind.wav`, que existía y no se usaba, sube de −38 a −6 dB y de tono 0,85 a 1,35 entre 6 y 32 m/s. | `speed_feel.gd` |
| S-CAM-04 | **Motas de bruma:** partículas que se quedan quietas en el mundo, así que pasan rápido cuando vas rápido. Nacen por delante de la cámara, en la dirección del movimiento. Aparecen a partir de 9 m/s y se ven más cuanto más rápido vas. (Corregido en la parte 4.) | `speed_feel.gd` |
| S-AC-08 | **Zumbido de poder:** bucle sin cortes `power_hum.wav` mientras Acero o Hierro actúan. Hierro suena más grave y el tono sube con la velocidad. Lo sintetiza `tools/gen_sfx_pass23.py`. | `speed_feel.gd` |
| P07 | **Piernas:** al empujar un metal o una moneda que tienes debajo, rodillas y pies toman la pose de `Crouch_Idle`, encima de la animación del cuerpo (es el mismo modificador de los brazos, aplicado a las piernas). | `power_pose_modifier.gd`, `external_character.gd` |
| P07 | **Inclinación del cuerpo:** en caída libre sin poderes, el cuerpo se inclina hacia delante hasta 24° (en picado). Al frenar (Empujar abajo cayendo o capa) se inclina 12° hacia atrás. Gira alrededor de la cadera. | `external_character.gd`, `player_controller.gd` |
| P07 | **Aterrizaje con Peltre:** caer a más de 12 m/s hace que el aterrizaje sea agachado (`Crouch_Idle`) durante 0,45 s en lugar del `Jump_Land` ligero, y levanta un anillo de polvo y ceniza. | `external_character.gd`, `allomantic_feel.gd` |
| P07 | **Capa de bruma:** una capa de 11 tiras, la misma idea que la figura de respaldo, colgada del pecho del GLB. Sigue la orientación del personaje y su inclinación, no los ejes del hueso. Las tiras ondean en contra de la velocidad, se levantan en las caídas y se tensan un instante al anclarte (S-AC-08). Se desactiva con `show_mistcloak_cape`. | `mistcloak_cape.gd` |
| S-CAM-05 | **Bruma junto a la cámara:** la densidad es 0 hasta 0,6 m de la cámara y llega al valor completo 2,5 m después. Un jirón denso ya no llena la pantalla. Afecta a todos los modos porque es el shader. | `atmosphere/mist_volume.gdshader` |
| S-CAM-05 | **Geometría que tapa:** cada 0,1 s se lanzan rayos de la cámara al pecho. Las mallas pequeñas que se interponen (≤ 30 m de caja) pasan a transparencia 0,7 y se restauran al dejar de tapar. Nunca se desvanece un bloque entero de ciudad. | `occluder_fader.gd` |

**Riesgos de esta parte:**
1. **La capa:** el desplazamiento desde el hueso del pecho está estimado para un maniquí de 1,8 m. Puede atravesar la espalda o quedar separada. Se ajusta con `shoulder_offset` y `length_scale` del nodo `Mistcloak`.
2. **Las piernas encogidas:** solo se copia la rotación de las piernas de `Crouch_Idle`, no la altura de la cadera. En el aire se leen como «recoger las piernas». Si se ven mal, se apaga con `max_influence = 0` en el nodo `LegPose`.
3. **La transparencia:** la de `GeometryInstance3D` pasa la malla a la cola de transparentes. En Compatibility puede ordenarse mal con la bruma, porque la bruma es un pase a pantalla completa.
4. **Las motas:** ~~usan `GPUParticles3D` y `amount_ratio`~~. Resuelto en la parte 4: no se veían.
5. **Clips de aterrizaje:** si el aterrizaje agachado sustituye al `Jump_Land` en saltos normales, revisar `heavy_landing_speed`. Un salto normal aterriza a unos 5 m/s, muy por debajo del umbral de 12.

## Parte 4 — ejecutado en Godot 4.7.2 (2026-12-08)

Binario oficial `Godot_v4.7.2-stable_linux.x86_64` (SHA-512 comprobado con el
`SHA512-SUMS.txt` oficial). Importación sin errores. Pruebas en `--headless`. Capturas
con render por software (Xvfb + Mesa llvmpipe, OpenGL 3.3 Compatibility, ~15 fps).

### Resultados (después de los arreglos de abajo)
| Suite | Resultado |
|---|---|
| `bible_steel_iron_playtest` (B1–B12) | 12/12 |
| `tutorial_playtest` | 14/14 (antes del arreglo: 13/14) |
| `pass22_movement_playtest` | 32/32 |
| `player_core_playtest` (`scenes/`) | 46/46 |
| `traversal_feel_pass_playtest` | 22/22 |
| `pass17_systems_playtest` | 12/12 |
| `pass18_city_playtest` | 14/14 |
| `pass19_pewter_playtest` | 19/19 |
| `pass20_systems_playtest` / `pass20_city_playtest` | 56/56 · 14/14 |
| `pass21_guards_playtest` / `pass21_city_guards` | 22/22 · 6/6 |

Ningún `SCRIPT ERROR` en ninguna suite. Player Core ejecuta 46 casos y no 51: los 5 de
Hierro que faltan los quitó Pass 22 (commit `afbf869`), no Pass 23. Se comprobó
ejecutando la suite también en `318aa55`.

### Fallos encontrados y corregidos
1. **`occluder_fader.gd` — error de script en cada escaneo.** `AABB.intersects_segment`
   devuelve `Vector3` o `null`, no `bool`. Ahora compara con `null`.
2. **Tutorial R1 (prueba cronometrada).** El bot aún usaba el doble toque de Espacio
   para el salto con moneda, que la biblia elimina (V05, B6). Ahora mantiene Espacio,
   igual que la lección. No era un fallo del juego.
3. **«CAPA · frenando la caída» se quedaba encendido** tras aterrizar: el indicador solo
   se recalculaba en el aire. Se apaga en el suelo (`_apply_vertical_gravity`). Prueba B11.
4. **Aviso IMPACTO falso con la capa.** Con la capa frenando a 12 m/s, el HUD avisaba
   «IMPACTO −40» porque la predicción ignoraba la capa. Ahora el aviso
   (`player_vitals.gd`) y el anillo de aterrizaje (`trajectory_model.gd`,
   `cloak_terminal`) usan la misma resistencia extra que el jugador. Prueba B11.
5. **Las motas de bruma no se veían.** Estaban centradas en la cámara y tardaban 0,6 s
   en aparecer. A 28 m/s, cuando se volvían visibles ya estaban unos 17 m por detrás.
   Ahora el emisor va unos 0,45 s por delante de la cámara en la dirección del
   movimiento. Además aparecen en el 10 % de su vida, viven 1,4 s y son puntos difusos
   y no cuadrados. Usan `CPUParticles3D`, con la intensidad en el alfa
   (`get_motes_level()`). Prueba B12.
6. **La cámara al hombro estaba demasiado cerca.** A 2,4 m la figura tapaba un cuarto
   de la pantalla. Ahora va a 3,3 m, con 0,9 m de hombro.
7. **HUD:**
   - La bolsa «MONEDAS ∞» pisaba la línea de atajos de abajo a la derecha; ahora va al
     final de la fila de poderes.
   - La tarjeta F1 se salía por abajo: ahora crece desde el centro, con fuente 14.
   - Su última línea decía «rueda del ratón: cambiar metal», que ya no es cierto.

### Capturas
`docs/capturas/pass23_biblia_capturas.jpg`, generadas por
`tests/bible_screenshot_probe.tscn`. Necesita pantalla:
`xvfb-run -a godot --path . --rendering-driver opengl3 res://tests/bible_screenshot_probe.tscn`.
Muestran:
- la línea fina y el marcador TÚ;
- la bolsa de monedas;
- el arco y el anillo con Foco;
- Empujar abajo subiendo;
- la cámara a 7,2 m y las motas a 28 m/s;
- el freno de capa sin aviso falso.

### Lo que sigue sin verse
- **Poses de brazos y piernas, inclinación del cuerpo, aterrizaje agachado y capa
  procedural.** Dependen del GLB del personaje, que no está en el repo (lo instalas en
  local). Aquí se usa la figura de respaldo, así que esas cuatro cosas no se activan.
- **Sonido.** Viento, zumbido y clang no se han oído: las pruebas son sin audio.
- **Anillo en caída recta.** Queda justo debajo de la figura, tapado por ella, hasta que
  la cámara se inclina sola (−38° tras 2 s de caída con el ratón quieto). Es para
  revisarlo jugando.
- **Empujar abajo cerca de un metal.** A 6 m sobre un ancla, mantener Espacio te lanza a
  unos 24 m/s hacia arriba. Es la física de Acero (fuerza alta de cerca), no un error,
  pero hay que sentirlo con las manos.

## Pendiente de la biblia (siguientes pasadas)
- S-AC-05: monedas finitas (decisión de diseño pendiente de prueba).
- S-AC-07: combate con Acero/Hierro (desarmar, derribar), junto con los guardias.
- Peltre/Estaño, Zinc/Latón, HUD/tutorial (S-UI).
