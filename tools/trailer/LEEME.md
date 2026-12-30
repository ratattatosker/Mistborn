# El tráiler «La caída»

Un minuto rodado dentro del juego: la ciudad, los guardias, los vuelos y los golpes son los de la partida. El vídeo no se guarda
aquí, porque el repositorio es público; con estos guiones se vuelve a hacer entero.

```
export TRAILER=<carpeta de trabajo, fuera del repositorio>       # unos 300 MB
pip install opencv-python-headless pillow scipy

mkdir -p $TRAILER/moneda && cd $TRAILER/moneda                   # la moneda de primer plano
python3 <repo>/tools/moneda/acuna.py && python3 <repo>/tools/moneda/malla.py alta
cd <repo>/tools/trailer
./todo.sh                                                        # todas las tomas
python3 titulo.py && python3 sonido.py 2.5 && python3 monta.py   # deja $TRAILER/final/Mistborn_trailer.mp4
```

| Fichero | Qué hace |
|---|---|
| `rodaje.gd` | Las cámaras y lo que pasa en cada toma (`t_s01`…`t_s11`). Primera mitad, herramientas de rodaje; segunda, las tomas. |
| `filma.sh` | Filma una toma, un trozo de una toma o una vista previa (`CADA=12 ./filma.sh s06`). |
| `tubo.py` | Junta las muestras de cada fotograma: de ahí salen el desenfoque de movimiento y los bordes limpios. |
| `plan.py` | El montaje: qué fotogramas de cada toma entran. Imagen y sonido leen de aquí. |
| `color.py` | El color de cada plano. |
| `titulo.py`, `letras.py` | El título, con letras propias. |
| `sonido.py` | Toda la banda sonora. No hay música: los sonidos del juego y otros hechos con fórmulas. `oye.py` la mide. |
| `monta.py` | Une, da color y grano, y exporta. `SOLO=s06,s07` monta solo esas tomas, sin exportar. |
| `hoja.py` | Hoja de fotogramas para revisar: `python3 hoja.py hoja.jpg 4 480 $TRAILER/final/s06.mkv:0,12,24`. |

Para cambiar un plano: retócalo en `rodaje.gd`, míralo con la vista previa, fílmalo y vuelve a montar. En los vuelos y en la pelea,
cambiar el número de pasos (`sub`) cambia lo que pasa, porque quien vuela y pelea es el juego.
