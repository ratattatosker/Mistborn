# Animaciones externas

Coloca aquí los GLB de bibliotecas de animación, no en `assets/characters/`.

Para UAL2 Standard:
1. Importa el GLB en Godot como `AnimationLibrary`.
2. Configura `BoneMap` y `SkeletonProfileHumanoid` para retargetearlo al `Skeleton3D` del personaje.
3. Asigna el recurso importado al campo `Visual > External Animation Library`.
4. Empieza con la variante sin root motion (`non-RM`) porque `CharacterBody3D` controla el desplazamiento.

El directorio de personajes solo debe contener la malla skinned del protagonista (`character.glb` o `character.fbx`).
