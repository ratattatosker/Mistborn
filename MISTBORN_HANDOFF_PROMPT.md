# Handoff — Mistborn 004 · Pass 22

Proyecto Godot 4.7.2 (GDScript), renderer Compatibility, escena `scenes/luthadel.tscn`. Equipo objetivo: i3-7100U + Intel HD 620 (60 FPS con el 3D a ~720p).

**Qué existe:** Acero/Hierro/Coin Jump/Visión/Foco (Pass 13–17); ciudad generada, opciones, calidad y benchmark (Pass 18); reservas de los 8 metales, rueda (Tab) con V/Ctrl contextuales, leases de tiempo, Peltre completo con vida y estado al límite, frascos con cargas y refugios, Estaño con siluetas #008CFF, escucha con bus acústico y entidades de prueba, noche de bruma volumétrica aproximada (Pass 19–20); guardias con detección por vista y oído, alarma, persecución, golpe y búsqueda, con indicadores tipo TLOU2 (Pass 21); feedback del beta tester: física más pesada y fuerte (salto 2 m, gravedad 15, fuerza ×2,6), Peltre instintivo al aterrizar, agarre a paredes (`Player/WallGrab`), Estaño sin avivado con contornos visibles, Coin Jump inclinado con WASD (Pass 22).

**Arquitectura clave:**
- Tiempo: solo `MistbornWorldTimeController` (leases). Nunca escribir `Engine.time_scale`.
- Reservas: solo `MistbornMetalReserves` (`consume()` para costes discretos o extra).
- Entradas contextuales: `MistbornAllomancyRouter` (nodo `Player/Allomancy`).
- Percepción separada: Estaño (`Player/Tin`, cuerpos), Visión (`Targeting`, metales), escucha (`Player/Listening` + `SoundBus`), Bronce (futuro).
- Sonido: los emisores llaman a `SoundBus.emit_sound()`; los oyentes implementan `get_ear_position/get_hearing_multiplier/get_hearing_precision/on_sound_perceived`.
- IA: `MistbornGuard` hereda de `MistbornTestPerson`; percibe por `SoundBus` y rayos de vista; estados en `docs/PASS_21_GUARDIAS_SIGILO.md`.
- Bruma: `scripts/atmosphere/mist_volume.gd(.gdshader)`, controlada por `LuthadelAtmosphere`.

**Validación:** ver `PROJECT_STATE.md`. Ejecutar suites con `godot --headless --path . res://tests/<suite>.tscn` (Player Core: `res://scenes/player_core_playtest.tscn`).

**Siguiente:** medir en la HD 620 (F9); probar a mano el equilibrio del sigilo; decisiones pendientes en `PROJECT_STATE.md` (Acero/Hierro sobre los guardias, Zinc/Latón).
