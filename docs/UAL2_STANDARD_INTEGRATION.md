# Universal Animation Library 2 [Standard] — integración en Mistborn

## Importante: UAL2 complementa el personaje; no sustituye automáticamente la malla del protagonista

Quaternius describe UAL2 como un paquete de animaciones humanoides compatible con Godot, Unity y Unreal, destinado a complementar la primera Universal Animation Library. Publica variantes con y sin root motion.

Página oficial: https://quaternius.itch.io/universal-animation-library-2
Devlog oficial de root motion: https://quaternius.itch.io/universal-animation-library-2/devlog/1555892/added-root-motion-and-other-fixes

El inventario comunitario consultado para el archivo Standard enumera 43 clips UAL2 complementarios y un esqueleto de 65 huesos con nombres estilo UE Mannequin (`pelvis`, `spine_01`, `upperarm_l`, `thigh_l`, etc.). También señala que el Standard de UAL2 no contiene el conjunto básico Idle/Walk/Run de locomoción; esos clips pertenecen a UAL1.
Referencia del inventario: https://github.com/maikramer/AiGameKit/blob/main/docs/quaternius_inventory.md

## Qué hace ahora el puente de personaje

- Busca `assets/characters/character.glb` o un FBX de personaje.
- El offset de orientación visual ahora usa un nodo independiente `ModelFacingCorrection`. Su valor inicial es 180° como corrección provisional del síntoma observado (el modelo se desplazaba de espaldas). Ajustarlo a 0° si el GLB real ya utiliza el forward de Godot `-Z`. El cambio se aplica desde `Model Forward Offset Degrees` en el Inspector, sin alterar la orientación del controlador ni la cámara.
- La orientación del personaje se calcula en espacio global, por lo que la rotación inicial de 180° del jugador no se aplica dos veces al visual.
- Los clips se seleccionan por nombre exacto, no por coincidencia parcial. Así se evita que `Idle_Shield_Loop`, `Idle_Rail_Loop` o `Zombie_Walk_Fwd_Loop` se utilicen como locomoción general.
- UAL1 se utiliza para `Idle_Loop`, `Walk_Loop`, `Walk_Formal_Loop`, `Jog_Fwd_Loop`, `Sprint_Loop`, `Jump_Start`, `Jump_Loop` y `Jump_Land` cuando están presentes.
- De UAL2 se utilizan como candidatos de salto `NinjaJump_Start`, `NinjaJump_Idle_Loop` y `NinjaJump_Land`.
- Cuando no hay un clip adecuado, el puente usa las animaciones procedurales de respaldo y no selecciona un clip arbitrario.
- Se priorizan huesos UAL/UE Mannequin: `pelvis`, `spine_01`, `spine_02`, `upperarm_l`, `lowerarm_l`, `thigh_l`, `calf_l`, `foot_l`.

## Root motion

Este proyecto mueve al jugador mediante `CharacterBody3D`. Para evitar que la animación mueva el esqueleto y el controlador mueva al personaje una segunda vez, se debe utilizar el archivo de animaciones **sin** sufijo `_RM`. Quaternius confirma que los archivos `_RM` contienen root motion horneado y que los archivos sin ese sufijo lo tienen desactivado.

## Limitación que requiere el archivo real

El ZIP de desarrollo no incluye una malla GLB/FBX de personaje ni el GLB de UAL2. El puente actual selecciona clips del `AnimationPlayer` encontrado dentro del modelo de personaje; no realiza todavía el retargeting automático de un segundo GLB de animaciones independiente. Para validar nombres reales de tracks, root paths, escala y eje frontal, deben estar disponibles el proyecto del usuario y los GLB que utiliza.

Estructura sugerida para el siguiente paso de integración:

- `assets/characters/character.glb`: malla skinned del protagonista y su Skeleton3D.
- `assets/animations/UAL2_Standard.glb`: fuente de clips UAL2 sin root motion, si se mantiene como archivo independiente.
- Añadir/retargetear los clips a la AnimationLibrary del personaje en Godot antes de ejecutar el puente, salvo que el GLB final ya los incluya.

No poner `UAL2_Standard_RM.glb` en el slot de locomoción de este proyecto sin diseñar antes un sistema de root motion.


## Pass 07/08 — conexión de una AnimationLibrary separada y corrección del eje frontal

`Visual` ahora expone en el Inspector:

- `External Animation Library`: asignar aquí el recurso GLB importado como `AnimationLibrary`.
- `External Animation Library Name`: por defecto `UAL2_Standard`.
- `Model Forward Offset Degrees`: ajustar el eje frontal a través de un nodo padre independiente. Pass 08 lo deja en 180° provisionalmente porque el usuario informa que el modelo avanza de espaldas; usar 0° si el GLB ya mira hacia Godot -Z.

Procedimiento de importación en Godot:

1. Importar el personaje skinned como escena (`Import As: Scene`). Debe contener un `Skeleton3D`.
2. Importar el GLB de animaciones UAL2 como `AnimationLibrary`, no como una segunda escena de personaje.
3. En `Advanced Import Settings`, seleccionar el `Skeleton3D` fuente y asignar `Retarget > BoneMap > SkeletonProfileHumanoid`; reimportar. Asegurarse de que el esqueleto destino del personaje utiliza el mismo perfil humanoide.
4. Arrastrar el recurso `AnimationLibrary` importado al campo `External Animation Library` del nodo `Visual`.
5. Empezar por el paquete sin root motion. El movimiento del jugador sigue controlado por `CharacterBody3D`.
6. Ejecutar y revisar la salida `ANIMATION_LIBRARY_ATTACHED` y `CHARACTER_IMPORT_OK`; deben mostrar la biblioteca y los clips importados.

El puente adjunta la librería al `AnimationPlayer` del modelo y fija el `root_node` al nodo raíz del personaje para que las rutas de huesos retargeteadas se resuelvan desde el mismo rig. Los nombres de clips se resuelven por coincidencia exacta del nombre final, nunca por subcadena parcial.

### Qué aporta UAL2 y qué no

La página oficial de Quaternius describe UAL2 como una colección de animaciones humanoides que complementa UAL1, con parkour, acciones armadas, combos y más; también indica que publica variantes con y sin root motion. UAL2 no debe tratarse automáticamente como el mesh del protagonista ni asumirse que incluye todo el conjunto de locomoción base. Para locomoción básica se puede conservar el fallback del proyecto o añadir clips UAL1 por separado.

Referencias:
- Quaternius UAL2: https://quaternius.itch.io/universal-animation-library-2
- Guía oficial de retargeting de Godot: https://godotengine.org/article/animation-retargeting-in-godot-4-0/
- Root motion UAL2: https://quaternius.itch.io/universal-animation-library-2/devlog/1555892/added-root-motion-and-other-fixes

**Límite de validación:** el ZIP Pass 06 usado como base no contiene el GLB del personaje ni el archivo UAL2 Standard. La conexión genérica de `AnimationLibrary` sí se prueba con un recurso sintético, pero los tracks, huesos, ejes y clips del asset real aún necesitan el proyecto actualizado y los archivos del usuario.
