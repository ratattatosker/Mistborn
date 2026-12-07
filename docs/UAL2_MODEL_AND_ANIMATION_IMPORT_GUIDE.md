# UAL2 Standard — importar modelo y animaciones en Godot 4.7.2

UAL2 Standard incluye un GLB de rig humanoide con el modelo/rig fuente y sus clips. El paquete de Quaternius se describe como una biblioteca humanoide de 130+ animaciones en las versiones completas y ofrece versiones con y sin root motion; la Standard distribuida en itch es la selección reducida. El GLB UAL2 debe tratarse como fuente de modelo y animación, no como una animación retargeteada mágicamente al esqueleto del proyecto.

Página del creador: https://quaternius.itch.io/universal-animation-library-2
Documentación Godot 4.7 de retargeting: https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/retargeting_3d_skeletons.html

## A. Extraer archivos

1. Cierra el juego, pero deja Godot abierto o vuelve a abrir el proyecto.
2. Descomprime `Universal Animation Library 2[Standard].zip` fuera de la carpeta del proyecto.
3. Dentro, localiza el GLB de Godot, normalmente en `Unreal-Godot/`. Para la versión sin root motion utiliza el archivo cuyo nombre contiene `UAL2_Standard` y **no** termina en `_RM`. El archivo `_RM` hornea el desplazamiento raíz en la animación.
4. Si el ZIP incluye un GLB de mannequin separado, consérvalo también. No borres el GLB UAL2 de animaciones: uno es el modelo visible y el otro es la fuente de clips.

## B. Opción más sencilla: utilizar el mannequin UAL2 y sus clips juntos

Esta ruta es la indicada si quieres que el propio modelo incluido en UAL2 sea el protagonista.

1. En el proyecto crea `res://assets/characters/`.
2. Copia el GLB de mannequin/character incluido en UAL2 a esa carpeta y renómbralo `character.glb`. Si tu paquete solo trae el mannequin dentro de `UAL2_Standard.glb`, usa ese GLB como `character.glb`.
3. Si copias `UAL2_Standard.glb` como `character.glb`, deja también una copia original de la librería en `res://assets/animations/UAL2_Standard.glb`.
4. Deja que Godot importe el archivo. Selecciónalo en FileSystem y revisa el panel Import: debe importarse como **Scene** para que existan MeshInstance3D, Skeleton3D y AnimationPlayer. Mantén activada la importación de animaciones. Pulsa Reimport si cambias opciones.
5. Abre la escena importada con doble clic. Comprueba que existe un `Skeleton3D` y un `AnimationPlayer`; abre Animation y reproduce varios clips para comprobar que el rig se mueve.
6. Copia/renombra el modelo final esperado por el proyecto como `res://assets/characters/character.glb`. El script `MistbornExternalCharacter` lo busca en esa ruta.
7. Ejecuta el proyecto y revisa la consola: debe aparecer `CHARACTER_IMPORT_OK` con un número razonable de huesos y animaciones.

En esta opción no tienes que asignar una `External Animation Library`: los clips ya están dentro del AnimationPlayer importado con el modelo.

## C. Opción flexible: modelo UAL2 + biblioteca de clips separada

Úsala si deseas mantener el modelo UAL2 pero que el proyecto cargue los clips como un recurso `AnimationLibrary`, o si vas a retargetearlos a otro personaje.

1. Mantén una copia del modelo como `res://assets/characters/character.glb` e impórtala como **Scene**.
2. Duplica el GLB de animaciones sin `_RM` con otro nombre, por ejemplo `res://assets/animations/UAL2_Standard_Library.glb`. Es necesario duplicarlo porque un mismo archivo fuente no puede tener simultáneamente dos modos de importación distintos en Godot.
3. Selecciona `UAL2_Standard_Library.glb` en FileSystem. En Import, cambia **Import As** a **AnimationLibrary** y pulsa Reimport.
4. Pulsa Advanced Import Settings. Selecciona el Skeleton3D fuente de UAL2 en el árbol de escena. En Retarget > Bone Map crea un `BoneMap` nuevo y asigna `SkeletonProfileHumanoid` como Profile. Revisa los huesos mapeados: pelvis/hips, spine, head, upper arms, lower arms, hands, thighs, calves y feet. Corrige manualmente los que queden sin mapear o estén mal asignados.
5. Para clips compartidos entre rigs, utiliza el perfil humanoide tanto en el esqueleto fuente como en el destino. Godot necesita coincidencia de Bone Rest y nombres/mapeo, no basta con que ambos rigs tengan aspecto humanoide.
6. En la importación AnimationLibrary, activa las opciones de retirar tracks que no sean Bone Transform, posiciones irrelevantes y huesos no mapeados cuando el objetivo sea compartir clips. No apliques esas opciones a escenas de personaje con accesorios animados que necesiten sus propios tracks.
7. Reimporta y verifica en el Animation panel que los clips tienen tracks que apuntan al esqueleto destino.
8. Selecciona el nodo `Visual` del jugador en `scenes/main.tscn`. En el Inspector, arrastra el recurso importado al campo **External Animation Library**. Deja **External Animation Library Name** como `UAL2_Standard`.
9. Ejecuta y comprueba `ANIMATION_LIBRARY_ATTACHED | name=UAL2_Standard | clips=...`. Si no aparece, revisa el modo de importación y los errores de rutas de tracks.

## D. No usar root motion en el primer montaje

El jugador se desplaza mediante `CharacterBody3D`. Por tanto, empieza por la variante sin `_RM`. La variante `_RM` también desplaza el root mediante animación y puede duplicar el movimiento del controlador. Solo introdúcela cuando exista una integración explícita de root motion.

## E. Qué animaciones asignar al principio

El puente actual resuelve nombres exactos y evita coincidencias parciales. Los estados básicos buscan `Idle_Loop`, `Walk_Loop`, `Jog_Fwd_Loop`, `Sprint_Loop`, `Jump_Start`, `Jump_Loop`, `Fall_Loop` y `Jump_Land`; UAL2 aporta clips complementarios de parkour/acción, pero no presupongas que su selección Standard contiene todos los clips básicos de UAL1. Si falta locomoción, conserva el fallback procedural o añade UAL1 para idle/walk/run. No conectes `Zombie_Walk`, `Idle_Shield` o un clip de combate como locomoción genérica.

## F. Orientación, escala y pruebas

1. Primero prueba el mannequin UAL2 en pose T/idle sin cambiar fuerzas o cámara.
2. Si el modelo mira al revés, ajusta únicamente `Visual > Model Forward Offset Degrees` entre 0° y 180°. No gires Player ni CameraRig para corregir la malla.
3. Comprueba altura de suelo, escala aproximada, pies, rodillas y orientación del root.
4. Reproduce idle, walk, jog, sprint, jump, fall y land. Inspecciona frontal, perfil y espalda.
5. Comprueba que los pies no se desplacen de manera extrema. Si ocurre, la causa puede ser velocidad de locomoción distinta de la velocidad de la animación, retarget/bone rest incorrecto o root motion mezclado.
6. Si el mannequin incluido tiene proporciones diferentes del personaje actual, vuelve a revisar la altura de cámara, sockets de monedas/targets y cápsula de colisión.

## Referencias

- Quaternius UAL2 (contenido, Standard/Source, licencia y versiones root motion): https://quaternius.itch.io/universal-animation-library-2
- Godot 4.7 Retargeting 3D Skeletons: https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/retargeting_3d_skeletons.html
- Ejemplo comunitario de estructura UAL2 en Godot: https://github.com/kirbycope/godot-quaternius/blob/main/assets/universal_animation_library_2/_README.md
