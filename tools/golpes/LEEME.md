# Taller de golpes

Hace las animaciones de pelea del juego, `assets/characters/combate.res`: diez golpes, ocho reacciones y la guardia.

- Los golpes parten de grabaciones de personas (Carnegie Mellon). Las reacciones de los guardias están hechas a mano, pose a pose, sobre dos animaciones que el juego ya tenía.
- Cada golpe se ajusta hasta que el puño toca la cara, el costado o la tripa del guardia, con los pies clavados y la otra mano en guardia.

## Rehacerlas

```
pip install numpy scipy
DATOS=/tmp/golpes tools/golpes/hacer.sh
godot --headless --path . --import
```

Baja cuatro grabaciones (unos 2 MB), las pasa al esqueleto de `character.glb` y escribe la biblioteca. El resultado es siempre el mismo.

| Fichero | Qué hace |
|---|---|
| `lee_capturas.gd` | Grabaciones FBX a números |
| `lee_personaje.gd` | Esqueleto del juego y sus dos animaciones de base |
| `esqueleto.py` | De la persona grabada al esqueleto del juego |
| `poses.py` | Mezclar, sumar giros, pisar y alcanzar |
| `clips.py` | **Los golpes y las reacciones: lo que se retoca** |
| `escribe.gd` | A la biblioteca de Godot, con sus datos |
| `sonidos.py` | Los tres sonidos de impacto (`punch_hit`, `punch_heavy`, `heavy_hit`) |

Cada golpe lleva como metadatos cuándo toca (`contact`), a qué distancia (`far`), con qué mano (`hand`), en qué punto del guardia (`spot`), qué reacción le toca (`against`) y cuánto se queda clavado (`stays`). Los lee `scripts/player/blows.gd`.

## Procedencia

Los datos de los golpes salen de mocap.cs.cmu.edu, creada con fondos de la NSF EIA-0196217. Grabaciones 14_01, 14_02, 14_03 y 17_10, en la conversión a FBX de `gbionics/cmu-fbx` (Hugging Face).

Licencia de Carnegie Mellon: los datos pueden ir dentro de productos, también comerciales; no se pueden revender sueltos, ni convertidos a otro formato. Por eso los FBX no están en este repositorio.
