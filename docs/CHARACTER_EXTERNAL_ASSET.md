# Character externo real

## Qué se está usando

El protagonista ya no es una malla creada mediante GDScript. El runtime espera un GLB humano real y riggeado en:

`res://assets/characters/character.glb`

La base seleccionada es **Superhero Male** de **Quaternius Universal Base Characters**. La documentación oficial de Quaternius indica que el pack incluye personajes humanos game-ready, topología optimizada para animación, rig humanoide y licencia CC0; el modelo publicado en el repositorio de preparación conserva geometría, normales, pesos de skin y esqueleto en un GLB autónomo de alrededor de 724–741 KB.

## Instalación

No hace falta descargar el pack completo de 122 MB. Ejecuta:

`tools/install_character.bat`

El script descarga directamente el GLB autónomo y lo coloca en `assets/characters/character.glb`.

## Licencia

La malla original de Quaternius está documentada bajo **CC0 1.0 Universal**. El repositorio que aloja el GLB distingue la licencia del código de la del personaje y conserva la referencia a Quaternius.

Fuentes:
- https://quaternius.com/packs/universalbasecharacters.html
- https://quaternius.itch.io/universal-base-characters
- https://github.com/programasweights/avatar/blob/main/ASSETS.md


## Current integration repair

The external character bridge now applies a configurable 180-degree forward-axis correction and automatically re-seats the imported mesh to the visual floor, so a hips-origin or root-offset GLB no longer appears to float or face backwards.

The supplied Quaternius base GLB is rigged but deliberately contains no animation clips. It therefore cannot leave the T-pose by itself. Locomotion must be supplied separately, preferably from the compatible Universal Animation Library, then bound to this skeleton.
