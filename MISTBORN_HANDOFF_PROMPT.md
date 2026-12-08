# Handoff — Mistborn 004 · Pass 25

Proyecto Godot 4.7.2 (GDScript), renderer Compatibility, escena `scenes/luthadel.tscn`. Equipo objetivo: i3-7100U + Intel HD 620 (60 FPS con el 3D a ~720p).

**Qué existe:** Acero/Hierro/Coin Jump/Visión/Foco (Pass 13–17); ciudad generada, opciones, calidad y benchmark (Pass 18); reservas de los 8 metales, rueda (Tab) con V/Ctrl contextuales, leases de tiempo, Peltre completo con vida y estado al límite, frascos con cargas y refugios, Estaño con siluetas #008CFF, escucha con bus acústico y entidades de prueba, noche de bruma volumétrica aproximada (Pass 19–20); guardias con detección por vista y oído, alarma, persecución, golpe y búsqueda, con indicadores tipo TLOU2 (Pass 21). Pass 22:
- apuntado único (Acero por intención con «Q · ESTE», Hierro por retícula, clic izquierdo y derecho);
- rearme de Q/E mantenidos y alcance de 35 a 42 m;
- caídas salvables;
- cornisas con los poderes activos;
- presets de calidad reales, VSync desactivado, resolución dinámica con prueba y F9 con CPU/GPU;
- limpieza de la física de Pass 14 y de los experimentos de Hierro.

Pass 23–25:
- biblia de Acero/Hierro (S-AC) y de Peltre/Estaño (S-PE, S-ES): `docs/PASS_23_…md`, `docs/PASS_24_…md`;
- controles del director: C agacharse, moneda solo con Espacio×2, aterrizaje con moneda, tejados a saltitos (`docs/PASS_25_CONTROLES_NPC_TEJADOS.md`);
- feedback del beta tester: física más pesada y fuerte, agarre a pared, Estaño quemado que despeja la bruma, moneda rápida (`docs/PASS_25_FEEDBACK_BETA.md`).

**Arquitectura clave:**
- Tiempo: solo `MistbornWorldTimeController` (leases). Nunca escribir `Engine.time_scale`.
- Reservas: solo `MistbornMetalReserves` (`consume()` para costes discretos o extra).
- Entradas contextuales: `MistbornAllomancyRouter` (nodo `Player/Allomancy`).
- Percepción separada: Estaño (`Player/Tin`, cuerpos), Visión (`Targeting`, metales), escucha (`Player/Listening` + `SoundBus`), Bronce (futuro).
- Sonido: los emisores llaman a `SoundBus.emit_sound()`; los oyentes implementan `get_ear_position/get_hearing_multiplier/get_hearing_precision/on_sound_perceived`.
- IA: `MistbornGuard` hereda de `MistbornTestPerson`; percibe por `SoundBus` y rayos de vista; estados en `docs/PASS_21_GUARDIAS_SIGILO.md`.
- Bruma: `scripts/atmosphere/mist_volume.gd(.gdshader)`, controlada por `LuthadelAtmosphere`.
- Selección de objetivos: `MistbornTargetingController`.
  - `get_predicted_action_target()` es la única regla, tanto para el marcador del HUD como para la pulsación.
  - El imán de la retícula (`_pick_by_reticle`) lanza rayos de visión solo a los mejores candidatos; no reintroducir un rayo por candidato.
  - `_get_targetables()` devuelve la caché compartida: iterar sí, mutar no.
- Física del jugador: solo la de vuelo de Pass 15 (la rama de Pass 14 ya no existe). Desde Pass 25: gravedad 15 y vuelo ×0,60.
  - Las cadenas y lecciones del tutorial están ajustadas al metro. Si cambias gravedad, salto o fuerza, vuelve a medir (`docs/TUTORIAL.md`).
- Agarre a pared: `MistbornWallGrab` (`scripts/metals/wall_grab.gd`, nodo `Player/WallGrab`). Corre en el `_physics_process` del jugador, después de la subida a cornisas.

**Validación:** ver `PROJECT_STATE.md`. Ejecutar suites con `godot --headless --path . res://tests/<suite>.tscn` (Player Core: `res://scenes/player_core_playtest.tscn`).

**Siguiente:** probar a mano el feedback beta y resolver sus decisiones (`docs/PASS_25_FEEDBACK_BETA.md`); medir en la HD 620 (F9, que ahora dice si limita la CPU o la GPU); probar a mano el movimiento de Pass 22 (`docs/PASS_22_…md` §9) y el equilibrio del sigilo; decisiones pendientes en `PROJECT_STATE.md` (Acero/Hierro sobre los guardias, Zinc/Latón).
