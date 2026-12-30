# Taller de personajes

Hace a toda la gente de Luthadel: el cuerpo, la cara, la ropa y la pintura de cada persona, y lo que lleva encima.

- **El cuerpo** sale de MakeHuman (datos CC0): se le da la edad, la talla y la cara que diga `gente.py`, y se le ponen los huesos de `character.glb`, colocados a su medida.
- **La ropa** se corta con patrones y se deja caer sobre él con la física de telas de Blender. Lo que una prenda tapa se recorta.
- **La pintura** son brochazos calculados sobre la forma, con sombras, desgaste, ceniza y suciedad. Una textura de 1024 por persona.

```
pip install bpy numpy scipy scikit-image pymeshlab fast-simplification xatlas pillow
MPFB=<carpeta> python -B gente.py                       # las veinte, a assets/characters/gente
MPFB=<carpeta> python -B gente.py skaa_h --salida /tmp/x   # solo una, para probar
python -B accesorios.py                                 # porras, faroles, cascos sueltos, cubos: assets/characters/accesorios
godot --headless --path . --import
```

Se lanza desde esta carpeta, con `OMP_NUM_THREADS=1`. `MPFB` es el código fuente de MPFB 2.0.18 (`https://extensions.blender.org/add-ons/mpfb/`), del que solo se leen los datos de `data/`. Lo ya cosido se guarda en `MEMO` (por defecto `/tmp/taller_personajes`) y no se repite.

| Fichero | Qué hace |
|---|---|
| `gente.py` | **Lo que se toca para cambiar a alguien:** cuerpo, cara, pelo y ropa de cada uno (`QUIEN`), a quién se hace (`TODOS`) y la misma ropa en otro color (`TINTES`) |
| `prendas.py` | Los patrones de cada prenda |
| `cabezas.py` | Cara pintada, ojos, pelo y barba |
| `piezas.py` | Cascos, gorras y accesorios |
| `accesorios.py` | Junta los accesorios en un solo fichero |
| `mh.py`, `cuerpo.py` | De MakeHuman a una persona con los huesos del juego |
| `tela.py` | Cortar, coser y dejar caer |
| `traje.py` | Junta las prendas, quita lo tapado, reparte la textura y escribe el GLB |
| `taller.py`, `pintura.py`, `glb.py` | Volúmenes, brochazos y ficheros |
| `ver.py`, `bl.py` | Fotos rápidas en Blender |

- **Alguien nuevo:** una función en `gente.py`, su nombre en `QUIEN` y en `TODOS`. El juego lo encuentra por el nombre del fichero (`MistbornLooks.wear(cuerpo, &"nombre")`).
- `nombre_0`, `nombre_1`: la misma ropa con otra cara. `nombre_sin`: sin casco. `nombre.vino`: la misma malla con otra pintura.
- **Color de vértice:** R, tela que se puede teñir; G, acero; B, cuánto cuelga la tela; A, sombra del forro.
- Si cambia el esqueleto de `character.glb`, hay que volver a generar. Mientras tanto el juego muestra el modelo con el filtro de color antiguo.
