> **Vigencia (2026-12-08):** describe la build Pass 24. Donde choque con Pass 25 (`docs/PASS_25_CONTROLES_NPC_TEJADOS.md` y `docs/PASS_25_FEEDBACK_BETA.md`), manda Pass 25. Pass 25 cambió agacharse de Z a C y sustituyó el aterrizaje con Z por el aterrizaje con moneda. Índice: `CURRENT_DOCUMENTATION_INDEX.md`.

# Pass 24 — Biblia: Peltre y Estaño (S-PE / S-ES)

Fecha: 2026-12-08. Ejecutado en Godot 4.7.2 (headless y con capturas bajo xvfb).
Fuente de diseño: `docs/BIBLIA/06_PELTRE_ESTANO.md`.
Capturas: `docs/capturas/pass24_peltre_estano_capturas.jpg`.
Sin probar con una persona.

Todo lo nuevo está activo solo con `Player.bible_controls` (activado por defecto desde Pass 23).

## Qué cambia

### S-PE-03 — Aterrizar es una habilidad (R23)
- **Z al tocar el suelo.** Si pulsas Z en el aire y tocas suelo en los 0,30 s siguientes, el aterrizaje cuenta como «a tiempo».
- **Sin machacar.** Cada pulsación bloquea la siguiente 0,6 s. Si aporreas Z, la pulsación que cuenta cae casi siempre fuera de la ventana (prueba T3).
- **Con Peltre ardiendo:** aterrizaje heroico. Sin daño, sin gasto de Peltre, sin tropiezo, con la pose agachada y polvo por encima de 6 m/s. No es una voltereta: no se usa Roll.
- **Sin Peltre:** amortiguado. La velocidad segura sube 8 m/s y no hay tropiezo. Desde mucha altura sigue doliendo.
- **Cómo se ve:**
  - El anillo de aterrizaje tiene ahora un círculo que se cierra sobre él según el tiempo que falta.
  - El círculo se pone blanco dentro de la ventana de Z. Solo aparece cuando el aterrizaje dolería.
  - El aviso IMPACTO añade «Z al tocar: aterriza sin daño» (con Peltre) o «amortigua» (sin Peltre).
  - Al lograrlo sale «ATERRIZAJE DE PELTRE» o «ATERRIZAJE · amortiguado» (este último solo por encima de 7 m/s).
- La Z mantenida en el aire sigue siendo el freno de capa (Pass 23). Un toque corto antes de tocar suelo es el aterrizaje.

### S-PE-01 — Salto cargado (R11)
- Con Peltre ardiendo, en el suelo y con Z mantenida, la carga se llena en 0,7 s. Al pulsar Espacio, el salto se multiplica hasta ×1,45.
- Cuesta 1,2 de fatiga con la carga llena, proporcional si está a medias.
- Un arco bajo el centro de la pantalla muestra la carga, con el texto «SALTO · Espacio».
- Ya existían (Pass 19/20): carrera más rápida (×1,30), aguante y equilibrio sin tropiezos mientras arde.
- Pendiente: cargar cuerpos o cajas.

### S-PE-02 — El arrastre se ve venir y se nota
- **Barra de fatiga.** En la línea «PELTRE ARDIENDO» del HUD aparece «fatiga» con una barra pequeña.
  - Dos marcas: dónde empieza el arrastre (4) y dónde agotarlo hace daño (25).
  - Pasado el umbral del arrastre, el texto dice cuántos segundos de arrastre te esperan, en ámbar; en rojo pasado el segundo umbral.
- **Durante el arrastre:**
  - el umbral de tropiezo al aterrizar baja de 7 a 4,5 m/s según la severidad, así que un salto normal puede hacerte tropezar (R20 al revés);
  - la pantalla pierde color y se emborrona por los bordes;
  - una viñeta pulsa como un latido.

### S-ES-03 / S-ES-04 — El Estaño se vuelve en tu contra
- **Luz.** Avivando Estaño, mirar de frente a un farol cercano (deslumbramiento ≥ 0,75) te ciega 1,6 s.
  - La pantalla se pone blanca y sale «ESTAÑO · CEGADO POR LA LUZ».
  - Quemándolo sin avivar no pasa nada.
- **Ruido.** Un sonido fuerte cerca te deja pitando los oídos:
  - avivando: ruidos de volumen ≥ 20 a menos de volumen × 0,5 m (con oclusión), 1,8 s;
  - quemando: solo ruidos muy fuertes (≥ 35) a menos de volumen × 0,25 m, 1,0 s. Avivar te hace más vulnerable (S-ES-04);
  - mientras dura: oído ×0,2, sin siluetas, imagen doble que ondula, pitido `tin_ring.wav` y «ESTAÑO · OÍDOS PITANDO»;
  - la alarma de un guardia (42) ya puede aturdirte.
- Tras un aturdimiento hay 3 s de inmunidad. Tus propios sonidos (pasos, aterrizajes) nunca te aturden.
- El bus de sonido incluye ahora el volumen en lo que oye cada oyente. `ListeningController` se lo pasa al Estaño.

## Archivos
- `scripts/player/player_controller.gd`: ventana de Z al aterrizar y salto cargado.
- `scripts/metals/player_vitals.gd`: aterrizaje a tiempo (heroico o amortiguado) y tropiezo por arrastre (`get_stumble_threshold`).
- `scripts/metals/tin_controller.gd`: aturdimiento por luz y ruido, inmunidad y efectos sobre oído y siluetas.
- `scripts/perception/sound_bus.gd`, `scripts/perception/listening_controller.gd`: el volumen llega al Estaño.
- `scripts/allomancy/allomantic_screen_fx.gdshader`, `scripts/ui/allomancy_hud.gd`: emborronado y viñeta del arrastre, blanco y doble imagen del Estaño.
- `scripts/metals/metal_hud.gd`: barra de fatiga, arco de carga, avisos.
- `scripts/allomancy/traversal_preview.gd`: círculo de tiempo hasta el impacto.
- `tools/gen_sfx_pass24.py` → `assets/audio/tin_ring.wav`.
- Pruebas: `tests/bible_pewter_tin_playtest.tscn` (T1–T7). Capturas: `tests/pewter_tin_screenshot_probe.tscn`.

## Resultados (Godot 4.7.2, ejecutado)
`bible_pewter_tin` 7/7:

| Prueba | Medido |
|---|---|
| T1 Z a tiempo sin Peltre | impacto 17,3 m/s: daño 38,3 sin Z → 0 con Z, sin tropiezo |
| T2 Z a tiempo con Peltre | impacto 28,6 m/s: daño 9,8 con Peltre sin Z → 0 con Z; gasto extra de Peltre 0 |
| T3 machacar Z | no cuenta como a tiempo; daño 16,5 |
| T4 salto cargado | 2,61 m normal → 5,41 m cargado (×2,07 en altura, ×1,45 en velocidad); 1,26 m sin Peltre; +1,2 de fatiga |
| T5 arrastre | umbral de tropiezo 5,46 m/s; un aterrizaje a 7,0 m/s hace tropezar cansado y no fresco |
| T6 luz | avivando: cegado y siluetas a 0; quemando: nada |
| T7 ruido | cerca avivando y quemando: aturde; lejos solo avivando; una caja que cae, quemando: no; oído ×0,2; inmune después; tu propio aterrizaje no |

Regresión completa sin fallos y sin ningún SCRIPT ERROR: 15 suites, 276 casos.
- Biblia Peltre/Estaño 7/7 · Biblia Acero/Hierro 12/12 · Tutorial 14/14 · Pass 22 32/32 · Player Core 46/46 · Traversal Feel 22/22.
- Pass 17 12/12 · Pass 18 14/14 · Pass 19 19/19 · Pass 20 56/56 y 14/14 · Pass 21 22/22 y 6/6.

Capturas (xvfb, OpenGL 3): círculo de tiempo blanco a 0,2 s del impacto, arco de carga lleno, barra de fatiga con 22 s de arrastre esperando, arrastre emborronado, pantalla blanca por luz, doble imagen por ruido. En la primera versión la etiqueta de fatiga pisaba la barra de VIDA; se movió a la línea del Peltre.

## Riesgos y qué probar a mano
- **Ventana de 0,30 s.** ¿Se siente justa con el círculo o hace falta 0,35? Ajuste: `timed_landing_window` en el Player.
- **Toque frente a mantener Z en el aire.** Mantener abre el freno de capa; un toque es el aterrizaje. Comprobar que no se pisan al jugar.
- **Amortiguado +8 m/s.** ¿Demasiado generoso sin Peltre? Ajuste: `timed_landing_bonus_speed` en `PlayerVitals`.
- **Salto cargado ×1,45.** Llega a unos 5,4 m. Comprobar que no rompe la geometría del tutorial ni los tejados. Ajuste: `charged_jump_max_multiplier`.
- **Z mantenida en el suelo** también agacha (sigilo). Con Peltre ardiendo, agacharse carga el salto, pero no salta sin Espacio.
- **Umbrales del Estaño.** La alarma de un guardia aturde a quien aviva cerca: es lo que pide la biblia, pero puede resultar castigador en persecuciones. Ajustes: `noise_stun_*`, `light_stun_glare`.
- **El deslumbramiento** solo usa los faroles de la ciudad (`mistborn_lamp_provider`). En el distrito de pruebas antiguo no hay faroles que lo provoquen.
- **Sin ver ni oír:** la pose agachada del GLB (no está en el repo) y `tin_ring.wav` en altavoces.

## Pendiente de la biblia
- S-PE-04 (combate: golpes, agarres, romper puertas, contraataques) y cargar cuerpos o cajas, junto con S-AC-07 (Acero/Hierro sobre el metal de los guardias), en una pasada de combate.
- S-ES-03: cazadores de alománticos que usan luz y ruido contra ti (necesita la pasada de combate o de IA).
- S-ES-01/02: ya cubiertos en Pass 20 (bruma más clara, siluetas, escucha). Sin cambios.
