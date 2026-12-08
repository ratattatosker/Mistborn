# Universal Animation Library 1 Standard (UAL1) — integración en Mistborn

Documento único y vigente para modelos y animaciones (sustituye a las antiguas guías UAL2).
Código: `scripts/player/external_character.gd` (`MistbornExternalCharacter`). Godot 4.7.

## 1. Modelo y clips

El modelo del proyecto es el GLB de UAL1 Standard con las 43 animaciones **integradas** en su `AnimationPlayer`.
Colócalo como `res://assets/characters/character.glb` (importar como **Scene**, animaciones activadas).
No hace falta `External Animation Library`.

Los 43 nombres exactos (mayúsculas/minúsculas y guiones bajos incluidos):

- General/locomoción (23): `A_TPose, Crouch_Fwd, Crouch_Idle, Dance, Death01, Driving, Fixing_Kneeling, Hit_Chest, Hit_Head, Idle, Idle_Talking, Idle_Torch, Interact, Jog_Fwd, Jump, Jump_Land, Jump_Start, PickUp_Table, Sprint, Swim_Fwd, Swim_Idle, Walk, Walk_Formal`
- Combate (6): `Punch_Cross, Punch_Jab, Push, Roll, Sword_Attack, Sword_Idle`
- Pistolas (6): `Pistol_Aim_Down, Pistol_Aim_Neutral, Pistol_Aim_Up, PistolIdle, Pistol_Reload, Pistol_Shoot`
- Hechizos (4): `Spell_Simple_Enter, Spell_Simple_Exit, Spell_Simple_Idle, Spell_Simple_Shoot`
- Sentado (4): `Sitting, Sitting_Exit, Sitting_Idle, Sitting_Talking`

UAL1 **no** usa sufijo `_Loop`. Los nombres `Idle_Loop`, `Walk_Loop`, `Jog_Fwd_Loop`, `Sprint_Loop`, `Jump_Loop`, `Crouch_Idle_Loop` pertenecen a UAL2.

## 2. Mapeo de estados (`ANIMATION_MAP`)

| Estado | Clip | Estado | Clip |
|---|---|---|---|
| IDLE | Idle | LIGHT_ATTACK | Punch_Jab |
| WALK | Walk | HEAVY_ATTACK | Punch_Cross |
| JOG | Jog_Fwd | HIT_CHEST / HIT_HEAD | Hit_Chest / Hit_Head |
| SPRINT | Sprint | DEATH | Death01 |
| CROUCH_IDLE | Crouch_Idle | INTERACT / PICK_UP | Interact / PickUp_Table |
| CROUCH_MOVING | Crouch_Fwd | SPELL_ENTER/IDLE/EXIT/SHOOT | Spell_Simple_Enter/Idle/Exit/Shoot |
| JUMP_START | Jump_Start | SWIM_IDLE / SWIM_MOVING | Swim_Idle / Swim_Fwd |
| AIRBORNE | Jump | LAND | Jump_Land |

Cada estado admite además alias de bibliotecas UAL2 (p. ej. `Idle_Loop`), probados después del nombre UAL1.
La búsqueda es por **nombre exacto** (segunda pasada solo ignora mayúsculas); nunca por subcadena. Las variantes `_RM` (root motion) se ignoran.

Conectados hoy a los controles: locomoción, agachado, salto/aterrizaje. En NPC: Walk, Jog_Fwd, Crouch, Interact, Punch_Cross (golpe del guardia), Hit_Chest (aturdido), Idle.
Natación, Hit_Head, Death01, PickUp_Table y Alomancia (Spell_*) están mapeados pero **no** conectados a ninguna mecánica (`play_action(key)` permite usarlos en el futuro).
Disponibles sin mapear: Idle_Talking, Idle_Torch, Walk_Formal, Dance, Driving, Fixing_Kneeling, Push, Roll (no usar para esquiva: mecánica eliminada), Sitting*, Pistol_*, Sword_*, A_TPose.

## 3. Locomoción y salto

La locomoción lee la velocidad real del `CharacterBody3D` (nunca la modifica): umbral Walk→Jog = `walk_speed × jog_speed_ratio (1.15)` (andar normal = Walk; Jog_Fwd aparece con velocidades intermedias, p. ej. Peltre/Alomancia; Sprint con la tecla de sprint), histéresis `speed_hysteresis`, retención mínima `locomotion_min_hold`. Una clip solo se reinicia si cambia el estado (no por frame). La velocidad de reproducción se ajusta ±10 % según la velocidad real.

Salto (`GROUND → JUMP_START → AIRBORNE → LANDING → GROUND`), con `is_on_floor()` del controlador:
1. Despegue con velocidad vertical > `jump_start_min_up_speed` → `Jump_Start` (una vez).
2. Al terminar el clip o empezar a caer → `Jump` (aire).
3. Al tocar suelo tras ≥ `land_min_air_time` en el aire → `Jump_Land` una sola vez.
4. Termina al acabar el clip (máx. `land_max_duration`) o antes si el jugador se mueve (`land_min_lock`) → locomoción normal.
Caminar fuera de un borde o bajar un escalón corto no dispara Jump_Land. El estado IDLE nunca usa clips de salto.

## 4. Bucles

glTF no guarda el modo bucle; Godot importa como bucle solo los clips terminados en `_loop`/`-loop`. El script fija el bucle por rol: locomoción/idles → `LOOP_LINEAR`; Jump_Start/Jump_Land/ataques/etc. → una vez; `Jump` se inspecciona (¿primera y última pose iguales?) y solo entonces se hace bucle, si no se mantiene el último fotograma. La consola imprime `ANIMATION_MAP | …` con longitud, bucle importado/usado y ciclicidad de cada clip, y `ANIMATION_DETECTED` con cuántos de los 43 nombres existen.

## 5. Detección y fallbacks

- Se usa el `AnimationPlayer` con más clips; los demás se desactivan; el `AnimationTree` importado se desactiva; el autoplay se anula y se inicia `Idle`.
- Si falta un clip: se usa un alias de la tabla `KEY_FALLBACKS` (p. ej. Jog→Walk, Crouch_Fwd→Crouch_Idle, Jump_Start→Jump); si el modelo no trae `Idle` (rig sin animaciones) se usan los clips procedurales `MistbornFallback`. Un estado sin clip simplemente no cambia de animación: no bloquea el movimiento.
- Root motion: si un hueso raíz trae desplazamiento horizontal, se enruta por `root_motion_track` para que el `CharacterBody3D` siga siendo la única fuente de movimiento. Escala, transformación y orientación del modelo no se tocan (salvo `model_forward_offset_degrees` y el asentamiento en el suelo ya existentes).

## 6. NPC

Guardias y personas de prueba usan el **mismo** GLB: `MistbornHumanoidRig` instancia un `MistbornExternalCharacter` con `npc_mode = true` (AnimationPlayer avanzado manualmente por el rig, sin sockets ni figura de reserva). Si no hay GLB se mantiene el cuerpo procedural anterior. Casco, porra y linterna se acoplan a huesos con `get_bone_attachment()`.

## 7. Importar otro modelo u otra biblioteca

1. Modelo con esqueleto humanoide y clips con los nombres de la tabla (o alias) en `res://assets/characters/character.glb`.
2. Biblioteca aparte (p. ej. UAL2): importar como AnimationLibrary, retargetear con `SkeletonProfileHumanoid` y asignarla a `Visual > External Animation Library` (nombre por defecto `UAL2_Standard`). Sus clips con `_Loop` se resuelven mediante los alias.
3. Para otro conjunto de nombres, añade candidatos en `ANIMATION_MAP`.

## 8. Limitaciones conocidas

- Esta sesión no tenía Godot ni el GLB: **nada se ha ejecutado**. Ver la sección de validación del informe de entrega.
- Los accesorios de los guardias se colocaron con offsets pensados para el cuerpo procedural; sobre el GLB pueden necesitar ajuste visual.
- El golpe del guardia sincroniza `Punch_Cross` por `seek` con `strike_impact_fraction`; ajustar tras verlo.
- Mismo modelo para todos: sin variación de color/tinte por NPC salvo materiales del GLB.
