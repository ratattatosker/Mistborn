# Mapa de sistemas

Dónde vive cada cosa. Léelo antes de escribir algo nuevo: casi todo tiene ya un sitio (el 2026-12-16 se escribió dos veces un predictor de trayectorias que ya existía). Rutas bajo `scripts/` salvo que se diga otra cosa.

## Jugador y cámara
- Movimiento, salto, gravedad de vuelo, salto con moneda (arco: `_coin_jump_arc`), patadas (`apply_allomantic_kick`): `player/player_controller.gd`.
- Vuelo «caer y rebotar» (director 2026-12-23): fórmula y números en `allomancy/allomantic_force_model.gd` (`bounce`, `closeness`, `underness`, `FLIGHT_ARC`); cuándo (`moment_left`, `is_the_moment`, `_held_waits`, señal `bounced`) en `metals/steel_controller.gd`; qué metal (`_pick_bounce`) en `allomancy/targeting_controller.gd`; aro que se cierra (`_draw_bounce_cue`) en `ui/allomancy_hud.gd`; destello, nota y pausa (`_on_bounced`) en `allomancy/allomantic_feel.gd`; sonidos `tools/gen_sfx_vuelo.py`.
- Pasar por encima, subirse y saltar huecos corriendo: `metals/ledge_mantle.gd` (`try_run_over`) y `_run_over_obstacles` en `player/player_controller.gd`; bordillos `_step_up`; rodar `rolls_on_landing`.
- Poses de vuelo e inclinación del cuerpo: `player/flight_body.gd` (tabla `POSES`, `step`, `flip`).
- Cámara y creación del arco de predicción: `player/camera_rig.gd`. Sacudida (`add_shake`): `allomancy/allomantic_feel.gd`.
- Viento, motas, zumbido de Acero/Hierro, estela del jugador (`Trail3D`, más corta que la distancia a la cámara): `player/speed_feel.gd`.
- Tecla 5 «esto no me gusta» (últimos 5 s en texto, foto y portapapeles; carpeta `user://no_me_gusta`): `ui/feel_report.gd`; por qué no respondió ningún metal: `why_none` en `allomancy/targeting_controller.gd`.
- Golpe y contraataque del jugador (`pick_target`, `try_punch`, `_feel` = pausa de impacto, `block_hit` = guardia con R, `_try_finisher`, `try_counter`): `player/melee_controller.gd`. Daño del puño en el guardia: `receive_punch`, `punch_daze`, `DEFENSE`, turnos de ataque `_hold_attack_token` en `ai/guard.gd`. Modos puños/dagas (`set_mode`, teclas `combat_mode_fists`/`combat_mode_daggers`), golpe alomántico `try_allomantic_blow`: `player/melee_controller.gd`; en el guardia `receive_stab`, `receive_allomantic_blow`, moral `_morale_step`/`_morale_break`/`_bring_help`/`_waiting_for_help`. Puntos de control de misión: `checkpoint`, `_resume` en `mission/heist_mission.gd`. Animaciones UAL2: `assets/characters/ual2_combat.res` (claves en `ANIMATION_MAP` de `player/external_character.gd`).
- Combate «Ragnarök» (reglas: `docs/BIBLIA/12_COMBATE.md`). En `player/melee_controller.gd`: golpe fuerte (`try_heavy`), esquiva (`try_dodge`), un par de brazos (`_arms_left`, `is_committed`), traer las monedas y lo último lanzado (`pull_in_fight`, `call_coins`). En `ai/guard.gd`: color del golpe (`Blow`), abierto (`is_open`), golpe fuerte recibido (`receive_heavy`), se plantan ante Q (`_brace`, `_mates_brace`), hombre contra hombre (`_bowl_over`), el compañero cubre (`_mate_covers`), a cubierto (`_cover_step`), respuesta a que les apuntes (`_watch_your_aim`, `is_shielding`, `_pushes_coins`, `_weaves`). El brazo del escudo en alto: `player/power_pose_modifier.gd` (`SHIELD_UP`). Aros y flechas: `ui/allomancy_hud.gd`.
- Objetos sueltos que se lanzan (cubo, tapa, barril, casco, porra; `lay`, `drop`, `come`, `launch`): `metals/loose_metal.gd`; en la mano del jugador (`take`, `throw_object`, `object_aim`): `player/melee_controller.gd`; qué le hacen a un guardia (`object_outcome`, `receive_object`): `ai/guard.gd`; dónde están: `_loose`, `_loose_by_lamp`, `LOOSE_AT_POSTS` en `city/luthadel_district.gd`; los modelos, en `tools/personajes/trajes.py` (`ACCESORIOS`).
- Acecho y pelea en movimiento: caer sobre un guardia con F (`sky_target`, `step_sky`): `player/body_controller.gd`; golpe del cielo, empujar al que tienes pegado y saltar al siguiente (`sky_blow`, `push_off`, `_step_leap`): `player/melee_controller.gd`; qué le pasa al guardia (`fall_upon`, `receive_slam`, `_throw_back`, `_crash_step`, `witness_fall`): `ai/guard.gd`; cuándo un guardia vale de farol (`is_crush_target`): `allomancy/targetable.gd`.
- Modelo del personaje y andar de los PNJ (`drive_npc_gait`): `player/external_character.gd`; animaciones (`play_action`): `player/body_controller.gd`.
- Capa de bruma del jugador: `player/mist_cloak.gd` (simulación y tiras) y `mist_cloak.gdshader`; la pone `player/external_character.gd`, y `dress()` viste también el cuerpo con el aspecto `nacido_de_la_bruma`.
- Vida, daño, caídas, aterrizaje con moneda, golpe recibido (`take_blow`, señal `struck`) y muerte con caída (`FALL_SECONDS`, `cause`): `metals/player_vitals.gd`. Trazo rojo, latido y pantalla de caída: `ui/hurt_hud.gd`.

## Alomancia
- Acero: empuje con Q, patada, fuerza sostenida, haz/trípode/**COMPUESTO** (`_select_composite`), salto con moneda (`begin_coin_push`): `metals/steel_controller.gd`.
- Latón y Cinc (cuatro empujones, `ACTIONS`, `push`, `get_pushed`): `metals/emotion_controller.gd`; qué hace cada guardia con ellos (`outlook`, `take_emotion`, `nerve`, `COMPOSURE`): `ai/guard.gd`; cambio de pareja con la rueda del ratón (`pair_swap`): `metals/allomancy_router.gd`; lista en pantalla: `ui/pair_hud.gd`. Puñado de monedas (V apuntando, `throw_coin_fan`): `allomancy/allomantic_focus_controller.gd`.
- Hierro: `metals/iron_controller.gd`. Peltre: `metals/pewter_controller.gd`. Estaño: `metals/tin_controller.gd`. Reservas: `metals/metal_reserves.gd`.
- Qué metal se elige (intención, destino `_pick_by_destination`, retícula, candidatos del compuesto): `allomancy/targeting_controller.gd`.
- Física de la fuerza (alcance blando `START_RANGE`/`HOLD_RANGE`/`grip`, `range_factor`, `player_acceleration`, salto con moneda `coin_jump`): `allomancy/allomantic_force_model.gd`. Metal que llega más lejos (`carries`, `felt_distance`), metal alto (`tall`, `_hold_tall_metals`) y **metales por cuadrícula** (`around`: pide los cercanos sin recorrer la ciudad): `allomancy/targetable.gd`.
- Tirar, pasar y empujar: el tirón va por encima (`OVER_*`, `_sail_over`) en `metals/iron_controller.gd`; el metal recién pasado (`remember_pass`, `get_passed`) en `allomancy/targeting_controller.gd`.
- Metal de los tejados (`roof_metal`), gárgolas (`_gargoyle`) y agujas (`_spire`): `city/luthadel_district.gd`.
- Dirección deseada (`build_bible_intent_direction`) y puntuación por intención: `allomancy/allomantic_aim_model.gd`.
- **Predicción de trayectorias** (único simulador): `allomancy/trajectory_model.gd`. Arco punteado y anillo de aterrizaje en pantalla: `allomancy/traversal_preview.gd`.
- Flotar sobre varios metales: `allomancy/allomantic_hover_model.gd`.
- Monedas: lanzamiento apuntado y gasto (`throw_aimed_coin`), `allomancy/traversal_controller.gd`; la moneda, `allomancy/coin.gd`; su trazo es un dibujo de `fx/brush_fx.gd`.
- Apuntado de combate (clic derecho), ayuda de apuntado (`_assist_dir`), qué hay bajo la mira (`_seen_along`; zona exacta del guardia: `on_ray` en `ai/guard.gd`): `allomancy/allomantic_focus_controller.gd`.
- Metal con el que se puede interactuar (masa, punto de acción): `allomancy/targetable.gd`.

## Guardias y sigilo
- Guardia: percepción, estados, combate, aguante (`_wear_poise`), zonas de impacto de moneda (`OUTCOMES`), tipos (`KINDS`): `ai/guard.gd`. Andar: `_steer` (mira el camino 12 veces por segundo) y `_step_up` (bordillos).
- Miedo contagioso (`scare`, `soothe`, pasos `UNEASY`/`HUDDLED`/`BROKEN`): `ai/dread.gd`, uno por guardia (`dread`).
- Uniforme de guardia (`put_on`, `doubt`, `seen_through`, `is_natural`): `player/disguise.gd`; el guardia lo consulta en `_sense` (`_cover`).
- Lanzamonedas que te persigue por los tejados (`step`, `_perch`, `_fly`, bolsa `COINS`): `ai/coinshot_hunt.gd`; se activa con `hunt_down` en `ai/guard.gd`.
- Cuerpo humano procedural y reacción a un golpe (`flinch`): `perception/humanoid_rig.gd`; base de las personas: `perception/test_person.gd`.
- Aspecto pintado de las personas (`wear`, `prop`): `characters/character_looks.gd` con `character_painted.gdshader`. Quién lleva qué: `_choose_clothes` en `ai/guard.gd` (uniforme según `house`, detalles `CARRIES`, `_refresh_uniform` al perder el casco) y en `perception/test_person.gd`. Sombra suave en el suelo: `characters/ground_shadows.gd`.
- Ritmo de guardias y vecinos según la distancia (cada fotograma, uno de cada dos o cinco veces por segundo, con turnos): `_step_time` en `perception/test_person.gd`.
- Ruido (`emit_sound`): `perception/sound_bus.gd`. Escuchar (quieto con Estaño) y su desaturación: `perception/listening_controller.gd`, `listen_focus.gdshader`. Ecos de lo oído tras las paredes (`_update_ears`): `metals/tin_controller.gd` + `perception/tin_silhouette.gdshader`. Luz sobre el jugador: `perception/light_exposure.gd`.
- Arcos de detección estilo Far Cry, tecla del contraataque sobre el guardia (`_draw_counter`), pulso y tambores al ser descubierto (`_discovered`, `assets/audio/discovered.wav`, `combat_drums.wav`) y barras de vida de los guardias: `ai/detection_hud.gd`.
- Zonas restringidas (`MistbornRestrictedZone`: `rects`, niveles tranquila/inquieta/en alerta, `report`, campana `_ring`): `ai/restricted_zone.gd`; muralla, poterna y zona de la Fortaleza Venture: `_build_venture_walls` en `city/luthadel_district.gd`. En el guardia: `_may_challenge`, `note_trouble`, `_looks_up`, frases `say`/`last_line`, interrogatorio en `wake_up`, despertar solo `_unconscious_left`, cono `get_view_cone`. Zona roja y conos en el minimapa: `_draw_zones`, `_cone` en `ui/minimap.gd`. Memoria de la noche (`seen_spots`, `remember_spot`, `altered`/`note_altered`, `forget_night`, `strip_metal`), búsqueda larga y repartida (`_begin_hunt`, `_spread_point`): `ai/guard.gd`; alomántico conocido y Matabrumas llamado (`learn_mancer`, `muster`, `_summon`, `forget`): `ai/restricted_zone.gd`. Moneda para distraer (T, `coin_toss`): `toss_coin` en `allomancy/allomantic_focus_controller.gd` y `allomancy/traversal_controller.gd`, vuelo `begin_toss` en `allomancy/coin.gd`. Tipos de enemigo (2026-12-18): metal limitado en combate (`has_power`, `_burn_metal`, `_spend_coin`, `_run_dry`), salto del Bruto y del Lanzamonedas (`_start_leap`), caja lanzada (`_bruto_throw_step`, `ai/thrown_crate.gd`), empujón del Lanzamonedas (`_push_player`), Matabrumas en grupo (`_hazekiller_alone`), Ojo de estaño aturdido y deslumbrado (`_tin_noise`, `flash_at`): `ai/guard.gd`; urgencia calmada por el aplacador: `is_soothed` en `ai/detection_hud.gd`.

## Interfaz
- **Pincel de la interfaz** (colores, letras, `stroke`, `arc`, `sign_at`, `wash`, `edges`, `panel`, `Paint` para aparecer y borrarse): `ui/hud_style.gd`. Todo lo que se dibuje en pantalla usa esto.
- Marcadores de Acero/Hierro, retícula, anillos de ruido, etiqueta de apuntado, ficha F1: `ui/allomancy_hud.gd`.
- Vida del jugador, metales, monedas, heridas, mensajes, objetivo (`show_objective`) y nombre de zona (`show_place`): `metals/metal_hud.gd` (grupo `mistborn_metal_hud`). Rueda: `metals/metal_wheel_ui.gd`.
- Minimapa, plano a tinta pintado una vez: `ui/minimap.gd` + `ui/minimap.gdshader`; los edificios vienen de `building_footprints` y `landmark_footprints` (`_landmark`) en `city/luthadel_district.gd`.
- Panel de teclas: `ui/controls_panel.gd`. Opciones: `ui/options_menu.gd` (valores por defecto en `game_settings.gd`). Estilo y colores: `ui/hud_style.gd`.
- Teclas: `input_setup.gd`.

## Mundo
- Ciudad, inicio (`START`), refugio (`SPAWN`): `city/luthadel_district.gd`. Bruma: `atmosphere/mist_volume.gd` y `mist_volume.gdshader`.
- Montaje de la escena y ajustes aplicados en vivo: `main.gd`.

## Estilo visual (Arcane)
- Arquitectura pintada: sillares, ladrillo bajo el revoque y tejas en `scripts/city/city_painted.gdshader`; alféizares, dinteles, balcones, letreros y bajantes en `_facade` de `scripts/city/luthadel_district.gd` (generador propio `_deco`).
- **Un solo material para toda la ciudad**, sin luces reales: `city/city_painted.gdshader` (pinceladas, filo de luz, adoquín mojado, ventanas, vidrieras, metal). El tipo de superficie va en el alfa del color (`KIND_*`) y la posición en la cara, en metros, en UV: `city/city_mesh_builder.gd`. Úsalo con `CityMeshBuilder.painted_material()`.
- **Anochecer** (inicio de la partida): un solo reloj en `atmosphere/luthadel_atmosphere.gd` (`start_nightfall`, `finish_nightfall`, `_show(t)`: 0 tarde, 1 noche). La lanza `luthadel_district.gd`, no el tutorial ni headless. Para guardias, Estaño y luces es de noche desde `NIGHT_STARTS`. Plano inicial: `_play_intro` en `main.gd`.
- Globales del anochecer: `paint_sunline` (altura desde la que llega el sol), `paint_wave` (faroles ya encendidos), `paint_room_from`/`paint_room_to` (recinto techado donde está la cámara: sin bruma, ceniza ni sol; lista `ROOMS` en `luthadel_district.gd`).
- Copos de ceniza y volutas de bruma: `atmosphere/painted_air.gd` con `ash_fall.gdshader` y `mist_tongues.gdshader`. Una llamada de dibujo cada uno; se mueven enteros en el shader de vértices.
- **Sombreador `unshaded` nuevo con luz propia:** incluye `atmosphere/paint_space.gdshaderinc` y pasa los `source_color` por `color_in()` y el `ALBEDO` por `color_out()`. Sin eso, en Compatibility sale casi negro.
- Texturas de pincel, nubes, copos, volutas, efectos, trazos, signos y aguadas (`assets/paint/`): las pinta `tools/pintura/pintar.py`.
- **Efectos dibujados a mano** (`MistbornBrushFx.play`, `land`): `fx/brush_fx.gd` + `.gdshader`; un solo MultiMesh. **Hilos azules** de Acero y Hierro: `allomancy/metal_threads.gd` + `allomantic_sight_lines.gdshader`.
- Personas (`assets/characters/personajes.glb` y `.png`): las esculpe y pinta `tools/personajes/` (`LEEME.md`). La luz de la ciudad sobre personas y capa es una sola función, `light_person` en `characters/people_light.gdshaderinc`.
- Luz de los faroles: un mapa de 512² (`_bake_lamp_map` en `city/luthadel_district.gd`) que leen la ciudad y la bruma. Los `OmniLight3D` de `_light_pool` solo alumbran objetos sueltos (monedas, cajas).
- Sol, ambiente, color de farol y humedad llegan a los shaders como **globales** (`[shader_globals]` de `project.godot`): las escribe `_push_paint()` de `atmosphere/luthadel_atmosphere.gd` a partir de `PALETTES` (0 tarde, 1 noche). Color final: tabla 3D de `_build_grade`.
- Cielo pintado y estrellas con Estaño: `atmosphere/painted_sky.gdshader`. Kredik Shaw: `city/luthadel_skyline.gd`.
- Luz de contorno del jugador: `player/camera_rig.gd` (`RimLight`).

## Rendimiento
- Calidad por niveles (`PRESETS`) y ajustes guardados (`SETTINGS_VERSION`): `game_settings.gd`. Resolución siempre completa.
- Recorte automático por debajo de `target_fps` (`CUTS`, `_decide`): `quality_manager.gd`. Reparte el nivel a los nodos del grupo `quality_aware` (`apply_quality`).
- F9, coste de cada efecto (`EFFECTS`, `set_effect`): `benchmark_flythrough.gd`. Panel F3 y teclas 1–4: `ui/fps_meter.gd`.

## Herramientas (fuera de `scripts/`)
- Una suite con salida mínima: `tools/t.sh <suite>`. Regresión: `tools/run_regression.sh`.
- Partida a ciegas con capturas: `tools/arnes/` (ver su `LEEME.md`).
- Encargos cortos en cadena (tabla `JOBS`, `_set_up`, `_step`, sitios con `_street` y `_roof`, racha `run`): `mission/night_jobs.gd`; los piden `metals/contact_shop.gd` (8) y el final del robo; mientras tanto el robo espera (`hold` en `mission/heist_mission.gd`). Marca en pantalla: `_draw_marks` en `metals/metal_hud.gd`, para todo nodo del grupo `mistborn_objective` (con meta `job`, siempre; con meta `clock`, segundos).
- Misión del libro de cuentas: contaduría con cuatro entradas en `city/luthadel_district.gd` (`_build_counting_house`); rumores, objetivos, rastrillos, cazador, entrada y retos en `mission/heist_mission.gd` (`_work_portcullises`, `_post_hunter`); rastrillos (`drop`, `lift`, `bars` = se ve a través, `between` = los golpes no pasan): `mission/portcullis.gd`; puerta atrancada (solo Peltre) y reja oxidada (Hierro) en `metals/breakable_prop.gd` (`kind = "door"` y `"grate"`); `raise_alarm` en `ai/guard.gd`.
- Bronce (pulsos, progresión `bronze_skill`, nube de Cobre que oculta): `metals/bronze_controller.gd`; metal que quema cada guardia (`get_burning_metal`), Buscador canon (`_bronze_sense`) y noble aplacador (`_soothe_step`): `ai/guard.gd`; recibir el aplacamiento (`receive_soothe`): `metals/emotion_controller.gd`.
