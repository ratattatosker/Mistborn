# Taller de personajes

Esculpe, pinta y exporta a toda la gente de Luthadel. No hay modelos descargados: cada prenda es una fórmula de volumen, y la pintura son brochazos calculados sobre ella. El cuerpo, el esqueleto y los pesos salen de `assets/characters/character.glb`, que solo se lee.

```
pip install numpy scipy scikit-image fast-simplification xatlas pillow
python tools/personajes/hacer.py                       # todo: assets/characters/personajes.glb y .png (medio minuto)
python tools/personajes/hacer.py --salida /tmp/x skaa_h1 noble_m   # solo esos trajes, para probar
godot --headless --path . --import
```

| Fichero | Qué hace |
|---|---|
| `trajes.py` | **Lo que se toca para cambiar algo:** colores, piezas, caras (`rostro`), qué piezas lleva cada traje (`TRAJES`) y la postura (`PORTE`). |
| `taller.py` | Volúmenes y uniones, malla, simplificado, telas y pesos. |
| `pintura.py` | Atlas de una sola textura, brochazos en tres capas, sombras de contacto, desgaste, ceniza y suciedad. |
| `glb.py` | Lee `character.glb` y escribe el GLB final. |
| `hacer.py` | Lo junta todo. |

- **Traje nuevo:** una lista de piezas en `TRAJES`. El juego lo encuentra por su nombre (`MistbornLooks.wear(cuerpo, &"nombre")`).
- **Color de vértice:** R, tela que se puede teñir; G, acero; B, cuánto cuelga la tela; A, sombra del forro.
- Los trajes acabados en `_sin` son los mismos sin casco. Los `ACCESORIOS` van sin esqueleto y el juego los cuelga de una mano o del cinto; el cubo, el barril, la tapa y los cascos sueltos son objetos de la calle (`scripts/metals/loose_metal.gd`).
- Lo que un traje tapa se recorta para no gastar textura ni triángulos.
- Si cambia el esqueleto de `character.glb`, hay que volver a generar. Mientras tanto el juego muestra el modelo con el filtro de color antiguo.
