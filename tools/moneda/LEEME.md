# La moneda

Un disco de cobre de 4,4 cm con una pupila hueca. Cara: un ojo tachado a cuchillo. Cruz: la ciudad desde arriba. Todo sale
de aquí, dibujado con fórmulas.

```
mkdir -p <carpeta> && cd <carpeta>                       # deja unos 40 MB de trabajo: fuera del repositorio
python3 <repo>/tools/moneda/acuna.py                     # relieve, color y brillo de las dos caras (1280 px)
python3 <repo>/tools/moneda/malla.py                     # juego.bin y juego_color/juego_normal.png (512 × 256)
cp juego_color.png  <repo>/assets/props/coin_color.png
cp juego_normal.png <repo>/assets/props/coin_normal.png
cd <repo> && godot --headless --path . -s tools/moneda/guardar.gd -- <carpeta>    # assets/props/coin.res
```

`malla.py alta` saca además la versión de primer plano que usa el tráiler (`tools/trailer/`). En la textura de color, el canal alfa dice lo mate
que es el cobre. Se pinta con `scripts/allomancy/coin.gdshader`.
