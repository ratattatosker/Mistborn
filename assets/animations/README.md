# Animaciones externas

El modelo actual (UAL1 Standard) trae sus 43 clips integrados en `assets/characters/character.glb`; esta carpeta no es necesaria para él.
Úsala solo para bibliotecas de animación **separadas** (p. ej. UAL2): importar como `AnimationLibrary`, retargetear con `SkeletonProfileHumanoid` y asignar a `Visual > External Animation Library`. Prefiere variantes sin root motion.
Detalles: `docs/UAL1_STANDARD_ANIMATION_INTEGRATION.md`.
