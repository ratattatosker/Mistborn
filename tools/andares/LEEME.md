# Taller de andares

Hace `assets/characters/andares.res`: cómo anda y cómo está quieta cada clase de persona (doce andares y doce maneras de estar). Parten de grabaciones de una persona real (100STYLE), llevadas al esqueleto de `character.glb` y cerradas en bucle.

```
pip install numpy scipy
ANDARES=/tmp/andares tools/andares/hacer.sh
```

Baja solo las grabaciones que hacen falta. Necesita el esqueleto del juego en números; si no está, lo saca con `tools/golpes`.

| Fichero | Qué hace |
|---|---|
| `lista.json` | **Lo que se toca:** qué grabación se usa para cada andar, con qué nombre y cuánto se exagera (`k`) |
| `baja.py` | Saca ficheros sueltos del archivo grande sin bajarlo entero |
| `andar.py` | De la persona grabada al esqueleto del juego, en bucle y con los pies en el suelo |
| `escribe.gd` | A la biblioteca de Godot |

Quién usa cada uno: `GARRISON_BEARING` en `scripts/ai/guard.gd` y `NOBLES` en `scripts/perception/test_person.gd`. `anda_limpright` es la cojera de quien lleva dos heridas en las piernas.

## Procedencia

100STYLE, de Ian Mason, Sebastian Starke y Taku Komura (https://zenodo.org/record/8127870), licencia CC BY 4.0. Los datos se han cambiado de esqueleto, recortado y cerrado en bucle.
