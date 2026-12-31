# Plano de Luthadel

De aquí sale la ciudad entera. Inspirado en el mapa oficial de la Era 1, redibujado; el mapa original no está en el repositorio.

| Fichero | Qué hace | Tarda |
|---|---|---|
| `trazado.py` | La forma: muralla, río, puertas, barrios, avenidas, fortalezas, plazas y Kredik Shaw. Se cambia a mano. Lo importan los demás. | – |
| `plano.py` | Con esa forma reparte manzanas, casas, faroles, tapas, puestos de guardia y rondas. Escribe `assets/city/luthadel.json`. | 10 s |
| `calle.py` | Reparte las cosas de la calle (carros, leña, comedores, estatuas…) y las añade a `luthadel.json`. `plano.py` las borra, así que va siempre después. | 1 s |
| `suelos.py` | Pinta de quién es cada suelo, cuánta ceniza tiene y lo lejos que está de la casa y del centro de la calle (`ground.png`). | 17 s |
| `plazas.py` | Dibuja el suelo de las nueve plazas (`squares.png`). | 5 s |
| `bruma.py` | Pinta lo que hay fuera de la muralla en el mapa grande, la bruma y los caminos (`mapa_bruma.png`), y mide las distancias al muro y al agua (`mapa_campo.png`), en `assets/city/`. | 12 s |
| `cuerpos.gd` | Saca del juego la forma de lo que sobresale (Kredik Shaw, fortalezas, torres de barrio, plazas) a `cuerpos.f32`, que no va al repositorio. | 15 s |
| `tinta.py` | Dibuja la ciudad a tinta y en volumen, casa por casa, como un plano grabado visto desde el sur (`mapa_tinta.png`). Añade a `mapa_campo.png` lo que cualquiera sabe de la ciudad y las avenidas, así que va siempre después de `bruma.py`. | 35 s |

```
python3 tools/luthadel/plano.py     # tras tocar trazado.py o el reparto; solo reparte, no hace falta importar
python3 tools/luthadel/calle.py     # siempre después de plano.py
python3 tools/luthadel/suelos.py    # si cambian calles, casas o barrios
python3 tools/luthadel/bruma.py     # si cambia la muralla o el río
godot --headless --path . -s tools/luthadel/cuerpos.gd   # si cambia un edificio de los que sobresalen
python3 tools/luthadel/tinta.py     # siempre después de cualquiera de los anteriores
timeout 900 godot --headless --path . --import   # si han cambiado las imágenes
```

- Necesita `numpy`, `scipy`, `shapely` y `Pillow`; `tinta.py`, además, `pycairo`. La semilla es fija: el mismo trazado da siempre la misma ciudad.
- Medidas en metros, x hacia el este y z hacia el sur. La Fortaleza Venture está en (0, −370).
- `plano.py` se para si una avenida deja un barrio sin sitio o si el suelo sale con agujeros. Al final imprime un resumen: `pisadas` (casas que se pisan) tiene que ser 0.
- Lo que se levanta en cada sitio (qué es una torre de barrio, un cantón, una puerta) está en `scripts/city/city_landmarks.gd`.
- Después de cambiar el plano: `tools/t.sh luthadel_playtest`, `tools/t.sh city_small_jumps_playtest` y `tools/t.sh pass18_city_playtest`.
